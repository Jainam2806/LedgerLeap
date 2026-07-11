import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Wraps a Firestore `.snapshots()`-based stream factory with automatic
/// retry on `permission-denied`.
///
/// **Why this exists:** Firestore's security-rules engine evaluates
/// cross-document `get()`/`exists()` calls (e.g. `isMember(firmId)` reading
/// a `members/{uid}` doc) with weaker consistency guarantees than normal
/// document reads. Firebase's own docs warn about this: "the results of
/// `get()`/`exists()` may not reflect the very latest writes... design your
/// app to retry the operation if it fails with a permission error shortly
/// after a related write." Concretely: right after a firm+membership doc is
/// created in one batch, opening a *brand-new* real-time listener on
/// firm-scoped data (parties/items/txns/...) can race that propagation and
/// get rejected with `permission-denied` — even though a plain `.get()` on
/// the same path would already succeed.
///
/// The Firestore client SDK treats a rules rejection on a `Listen` stream as
/// terminal: it will NOT silently retry that listener. Without this
/// wrapper, the affected screen stays broken for the rest of the app
/// session (only a full restart re-registers a fresh listener that
/// re-evaluates rules against by-then-settled data). This wrapper closes
/// that gap by discarding the failed listener and opening a brand-new one
/// after a short exponential backoff, which is exactly the "retry the
/// operation" remedy Firebase's docs describe — so the UI self-heals in
/// place instead of requiring the user to force-quit and relaunch.
Stream<T> withPermissionRetry<T>(
  Stream<T> Function() openStream, {
  int maxAttempts = 6,
  Duration initialDelay = const Duration(milliseconds: 250),
  Duration firstConnectTimeout = const Duration(seconds: 20),
}) {
  late StreamController<T> controller;
  StreamSubscription<T>? upstreamSub;
  Timer? retryTimer;
  Timer? connectTimeoutTimer;
  var attempt = 0;
  var cancelled = false;
  // Whether this stream has EVER produced a value or a terminal error.
  // Once true, the connect-timeout no longer applies — a long-lived
  // Firestore listener can legitimately go quiet for a while when nothing
  // changes, and that must not be mistaken for a stuck connection.
  var everSettled = false;

  void clearConnectTimeout() {
    connectTimeoutTimer?.cancel();
    connectTimeoutTimer = null;
  }

  void startListening() {
    attempt++;
    // Local to this attempt: a `Stream.error(...)`-style stream (and some
    // real Firestore error paths) fires `onDone` immediately after
    // `onError`. If a retry got scheduled, that `onDone` must NOT close the
    // outer controller — it needs to stay open for the retried listener.
    var retryScheduled = false;

    void handleError(Object error, StackTrace stackTrace) {
      if (cancelled) return;
      final isRetryablePermissionRace = error is FirebaseException &&
          error.code == 'permission-denied' &&
          attempt < maxAttempts;
      if (isRetryablePermissionRace) {
        retryScheduled = true;
        // attempt can be 0 here (a value reset it earlier in this same
        // subscription before this later error arrived) — clamp so the
        // shift exponent never goes negative.
        final exponent = attempt > 0 ? attempt - 1 : 0;
        final delay = initialDelay * (1 << exponent);
        retryTimer = Timer(delay, () {
          if (!cancelled) startListening();
        });
      } else {
        everSettled = true;
        clearConnectTimeout();
        controller.addError(error, stackTrace);
      }
    }

    // Guards against a listener that never emits a value AND never errors —
    // e.g. a genuinely offline device with no local cache for this query, or
    // any other stall this wrapper hasn't anticipated. Without this, such a
    // stall would leave the UI on a loading spinner forever. Only armed
    // until the stream settles for the first time; a stable, already-loaded
    // listener going quiet later is normal and must not trip this.
    if (!everSettled) {
      clearConnectTimeout();
      connectTimeoutTimer = Timer(firstConnectTimeout, () {
        if (cancelled || everSettled) return;
        retryTimer?.cancel();
        upstreamSub?.cancel();
        everSettled = true;
        controller.addError(
          TimeoutException(
            'Timed out waiting for Firestore '
            '(${firstConnectTimeout.inSeconds}s) — check your connection '
            'and try again.',
          ),
          StackTrace.current,
        );
      });
    }

    // openStream() itself (not just the stream it returns) can throw
    // synchronously — treat that identically to an async error instead of
    // leaving the controller permanently silent.
    try {
      upstreamSub = openStream().listen(
        (event) {
          everSettled = true;
          clearConnectTimeout();
          attempt = 0; // a successful event means the race has resolved.
          controller.add(event);
        },
        onError: handleError,
        onDone: () {
          if (!cancelled && !retryScheduled) {
            everSettled = true;
            clearConnectTimeout();
            controller.close();
          }
        },
      );
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
    }
  }

  controller = StreamController<T>(
    onListen: startListening,
    onCancel: () {
      cancelled = true;
      retryTimer?.cancel();
      clearConnectTimeout();
      return upstreamSub?.cancel();
    },
  );
  return controller.stream;
}

/// Polls [ref] with server-forced reads (bypassing the local cache, which
/// would trivially "succeed" on a doc this same client just wrote) until it
/// exists, backing off between attempts. Used right after batch-writing a
/// membership doc, so the caller's subsequent navigation into firm-scoped
/// screens doesn't race the security rules' view of that doc — see
/// [withPermissionRetry] above for the full explanation of the race this
/// guards against. Best-effort: gives up silently after [maxAttempts], since
/// [withPermissionRetry] is the backstop if this doesn't fully close the gap.
Future<void> awaitDocVisibleOnServer(
  DocumentReference<Object?> ref, {
  int maxAttempts = 5,
  Duration initialDelay = const Duration(milliseconds: 150),
}) async {
  var delay = initialDelay;
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    try {
      final snap = await ref.get(const GetOptions(source: Source.server));
      if (snap.exists) return;
    } catch (_) {
      // Keep retrying; withPermissionRetry is the backstop if we give up.
    }
    await Future.delayed(delay);
    delay *= 2;
  }
}

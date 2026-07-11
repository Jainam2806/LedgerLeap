import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/data/firestore_retry.dart';

FirebaseException _permissionDenied() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

FirebaseException _unavailable() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');

void main() {
  group('withPermissionRetry', () {
    test('retries permission-denied errors and eventually emits data',
        () async {
      var openCount = 0;
      final stream = withPermissionRetry<int>(
        () {
          openCount++;
          if (openCount < 3) return Stream<int>.error(_permissionDenied());
          return Stream.value(42);
        },
        initialDelay: const Duration(milliseconds: 5),
      );

      expect(await stream.first, 42);
      expect(openCount, 3);
    });

    test('propagates non-permission-denied errors immediately, no retry',
        () async {
      var openCount = 0;
      final stream = withPermissionRetry<int>(
        () {
          openCount++;
          return Stream<int>.error(_unavailable());
        },
        initialDelay: const Duration(milliseconds: 5),
      );

      await expectLater(
        stream,
        emitsError(isA<FirebaseException>()
            .having((e) => e.code, 'code', 'unavailable')),
      );
      expect(openCount, 1);
    });

    test('gives up and surfaces the error after maxAttempts', () async {
      var openCount = 0;
      final stream = withPermissionRetry<int>(
        () {
          openCount++;
          return Stream<int>.error(_permissionDenied());
        },
        maxAttempts: 3,
        initialDelay: const Duration(milliseconds: 5),
      );

      await expectLater(
        stream,
        emitsError(isA<FirebaseException>()
            .having((e) => e.code, 'code', 'permission-denied')),
      );
      expect(openCount, 3);
    });

    test('a mid-stream permission-denied error after prior success retries',
        () async {
      // Simulates a listener that works, then gets a later transient
      // permission-denied (e.g. a role change mid-session) and recovers.
      var openCount = 0;
      final stream = withPermissionRetry<int>(
        () {
          openCount++;
          if (openCount == 1) {
            return Stream<int>.fromIterable([1]).asyncExpand((v) async* {
              yield v;
              yield* Stream<int>.error(_permissionDenied());
            });
          }
          return Stream.value(2);
        },
        initialDelay: const Duration(milliseconds: 5),
      );

      final values = await stream.take(2).toList();
      expect(values, [1, 2]);
      expect(openCount, 2);
    });

    test('does not re-open the stream after the subscription is cancelled',
        () async {
      var openCount = 0;
      final stream = withPermissionRetry<int>(
        () {
          openCount++;
          return Stream<int>.error(_permissionDenied());
        },
        initialDelay: const Duration(milliseconds: 20),
      );

      final sub = stream.listen((_) {}, onError: (_, __) {});
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await sub.cancel();
      final countAtCancel = openCount;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(openCount, countAtCancel);
    });
  });
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/firm.dart';
import '../domain/models/user_profile.dart';
import 'repositories/account_repo.dart';
import 'repositories/auth_repo.dart';
import 'repositories/firm_repo.dart';
import 'repositories/invite_repo.dart';
import 'repositories/item_repo.dart';
import 'repositories/party_repo.dart';
import 'repositories/recurring_repo.dart';
import 'repositories/txn_repo.dart';
import 'txn_writer.dart';

/// Overridden in tests with FakeFirebaseFirestore / MockFirebaseAuth.
final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authRepoProvider = Provider<AuthRepo>(
    (ref) => AuthRepo(ref.watch(firebaseAuthProvider), ref.watch(firestoreProvider)));

final firmRepoProvider =
    Provider<FirmRepo>((ref) => FirmRepo(ref.watch(firestoreProvider)));

final inviteRepoProvider =
    Provider<InviteRepo>((ref) => InviteRepo(ref.watch(firestoreProvider)));

final partyRepoProvider =
    Provider<PartyRepo>((ref) => PartyRepo(ref.watch(firestoreProvider)));

final itemRepoProvider =
    Provider<ItemRepo>((ref) => ItemRepo(ref.watch(firestoreProvider)));

final accountRepoProvider =
    Provider<AccountRepo>((ref) => AccountRepo(ref.watch(firestoreProvider)));

final txnRepoProvider =
    Provider<TxnRepo>((ref) => TxnRepo(ref.watch(firestoreProvider)));

final txnWriterProvider =
    Provider<TxnWriter>((ref) => TxnWriter(ref.watch(firestoreProvider)));

final recurringRepoProvider = Provider<RecurringRepo>(
    (ref) => RecurringRepo(ref.watch(firestoreProvider)));

/// Signed-in Firebase user (null = signed out).
final authStateProvider = StreamProvider<User?>(
    (ref) => ref.watch(authRepoProvider).authStateChanges);

/// The `/users/{uid}` doc (firm memberships) for the signed-in user.
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value(null);
  return ref.watch(authRepoProvider).watchProfile(user.uid).map((data) {
    return UserProfile.fromMap(
      user.uid,
      fallbackEmail: user.email ?? '',
      fallbackDisplayName: user.displayName ?? '',
      map: data,
    );
  });
});

/// User-selected override for the active firm (null = use the default).
final activeFirmIdProvider = StateProvider<String?>((ref) => null);

/// The firm actually in effect: explicit selection, else the user's
/// default, else their first firm, else null (no firm yet → onboarding).
final effectiveFirmIdProvider = Provider<String?>((ref) {
  final manual = ref.watch(activeFirmIdProvider);
  if (manual != null) return manual;
  final profile = ref.watch(userProfileProvider).valueOrNull;
  if (profile == null || profile.firmIds.isEmpty) return null;
  if (profile.defaultFirmId != null &&
      profile.firmIds.contains(profile.defaultFirmId)) {
    return profile.defaultFirmId;
  }
  return profile.firmIds.first;
});

/// The signed-in user's [Member] record (incl. role) in the effective firm.
final currentMemberProvider = StreamProvider<Member?>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  final firmId = ref.watch(effectiveFirmIdProvider);
  if (uid == null || firmId == null) return Stream.value(null);
  return ref.watch(firmRepoProvider).watchMembers(firmId).map((members) {
    for (final m in members) {
      if (m.uid == uid) return m;
    }
    return null;
  });
});

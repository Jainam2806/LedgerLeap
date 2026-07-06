import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repositories/account_repo.dart';
import 'repositories/auth_repo.dart';
import 'repositories/firm_repo.dart';
import 'repositories/invite_repo.dart';
import 'repositories/item_repo.dart';
import 'repositories/party_repo.dart';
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

/// Signed-in Firebase user (null = signed out).
final authStateProvider = StreamProvider<User?>(
    (ref) => ref.watch(authRepoProvider).authStateChanges);

/// The active firm id for this session.
final activeFirmIdProvider = StateProvider<String?>((ref) => null);

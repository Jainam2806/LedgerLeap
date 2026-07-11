import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/firm.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

class FirmRepo {
  FirmRepo(this._db);

  final FirebaseFirestore _db;

  Stream<Firm?> watch(String firmId) => withPermissionRetry(() =>
      _db.doc(FsPaths.firm(firmId)).snapshots().map((snap) {
        if (!snap.exists) return null;
        return Firm.fromMap(snap.id, snap.data()!);
      }));

  Future<Firm?> get(String firmId) async {
    final snap = await _db.doc(FsPaths.firm(firmId)).get();
    if (!snap.exists) return null;
    return Firm.fromMap(snap.id, snap.data()!);
  }

  /// Creates a firm owned by [uid] and registers it on the user doc.
  Future<String> create({
    required String uid,
    required String email,
    required String displayName,
    required Firm firm,
  }) async {
    final firmRef = _db.collection(FsPaths.firms).doc();
    final batch = _db.batch();
    batch.set(firmRef, {
      ...firm.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdBy': uid,
    });
    batch.set(_db.doc(FsPaths.member(firmRef.id, uid)), {
      'role': MemberRole.owner.name,
      'email': email,
      'displayName': displayName,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db.doc(FsPaths.user(uid)),
      {
        'firmIds': FieldValue.arrayUnion([firmRef.id]),
        'defaultFirmId': firmRef.id,
      },
      SetOptions(merge: true),
    );
    await batch.commit();
    // The membership doc just written is what every firm-scoped security
    // rule's isMember() check reads via get()/exists() — that check can
    // briefly lag behind the write (see firestore_retry.dart). Block here,
    // with a server-forced read-retry loop, until the doc is confirmed
    // visible server-side, so the caller's very first navigation into
    // firm-scoped screens doesn't race it.
    await awaitDocVisibleOnServer(_db.doc(FsPaths.member(firmRef.id, uid)));
    return firmRef.id;
  }

  Future<void> update(Firm firm) =>
      _db.doc(FsPaths.firm(firm.id)).update({
        ...firm.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Stream<List<Member>> watchMembers(String firmId) => withPermissionRetry(() => _db
      .collection(FsPaths.members(firmId))
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Member.fromMap(d.id, d.data()))
          .toList()));

  Future<Member?> getMember(String firmId, String uid) async {
    final snap = await _db.doc(FsPaths.member(firmId, uid)).get();
    if (!snap.exists) return null;
    return Member.fromMap(snap.id, snap.data()!);
  }

  Future<void> setMemberRole(
          String firmId, String uid, MemberRole role) =>
      _db.doc(FsPaths.member(firmId, uid)).update({'role': role.name});

  Future<void> revokeMember(String firmId, String uid) =>
      _db.doc(FsPaths.member(firmId, uid)).update({'status': 'revoked'});
}

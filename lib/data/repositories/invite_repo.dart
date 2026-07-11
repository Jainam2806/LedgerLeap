import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/firm.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

class InviteRepo {
  InviteRepo(this._db);

  final FirebaseFirestore _db;

  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String generateCode([Random? random]) {
    final r = random ?? Random.secure();
    return List.generate(8, (_) => _alphabet[r.nextInt(_alphabet.length)])
        .join();
  }

  /// Creates an invite for [firmId] and returns the join code.
  Future<String> create({
    required String firmId,
    required String firmName,
    required MemberRole role,
    required String invitedBy,
  }) async {
    final code = generateCode();
    await _db.doc(FsPaths.invite(code)).set({
      'firmId': firmId,
      'firmName': firmName,
      'role': role.name,
      'invitedBy': invitedBy,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 7)),
      ),
    });
    return code;
  }

  /// Joins the current user to the firm referenced by [code].
  /// Returns the firmId, or throws with a readable message.
  Future<String> redeem({
    required String code,
    required String uid,
    required String email,
    required String displayName,
  }) async {
    final ref = _db.doc(FsPaths.invite(code.toUpperCase().trim()));
    final snap = await ref.get();
    if (!snap.exists) {
      throw Exception('Invite code not found');
    }
    final data = snap.data()!;
    if (data['status'] != 'open') {
      throw Exception('Invite already used or revoked');
    }
    final expiresAt = data['expiresAt'];
    if (expiresAt is Timestamp &&
        expiresAt.toDate().isBefore(DateTime.now())) {
      throw Exception('Invite has expired');
    }
    final firmId = data['firmId'] as String;
    final role = (data['role'] as String?) ?? MemberRole.salesman.name;

    final batch = _db.batch();
    batch.set(_db.doc(FsPaths.member(firmId, uid)), {
      'role': role,
      'email': email,
      'displayName': displayName,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db.doc(FsPaths.user(uid)),
      {
        'firmIds': FieldValue.arrayUnion([firmId]),
        'defaultFirmId': firmId,
      },
      SetOptions(merge: true),
    );
    batch.update(ref, {'status': 'used', 'usedBy': uid});
    await batch.commit();
    // Same race as FirmRepo.create(): block on a server-forced read of the
    // membership doc just written, so the caller's navigation into
    // firm-scoped screens doesn't get ahead of the isMember() rule check
    // seeing it. See firestore_retry.dart for the full explanation.
    await awaitDocVisibleOnServer(_db.doc(FsPaths.member(firmId, uid)));
    return firmId;
  }
}

/// Session-only projection of the `/users/{uid}` doc plus the signed-in
/// Firebase user's basic identity. Not a Firestore-persisted model class
/// (no toMap) — this only ever gets read, never written wholesale.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.firmIds,
    this.defaultFirmId,
  });

  final String uid;
  final String email;
  final String displayName;
  final List<String> firmIds;
  final String? defaultFirmId;

  bool get hasAnyFirm => firmIds.isNotEmpty;

  factory UserProfile.fromMap(
    String uid, {
    required String fallbackEmail,
    required String fallbackDisplayName,
    Map<String, dynamic>? map,
  }) {
    return UserProfile(
      uid: uid,
      email: (map?['email'] as String?) ?? fallbackEmail,
      displayName: (map?['displayName'] as String?) ?? fallbackDisplayName,
      firmIds: List<String>.from((map?['firmIds'] as List?) ?? const []),
      defaultFirmId: map?['defaultFirmId'] as String?,
    );
  }
}

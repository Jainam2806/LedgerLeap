import '../../domain/models/firm.dart';

/// Coarse-grained capability checks by [MemberRole]. UI gating only — the
/// authoritative enforcement lives in firestore.rules.
enum Permission {
  viewSettings,
  editSettings,
  manageMembers,
  viewPurchasePrices,
  viewProfitReports,
  manageAccounts,
  editOthersTxns,
  deleteTxns,
}

class Permissions {
  Permissions._();

  static const Set<Permission> _ownerAdminOnly = {
    Permission.viewSettings,
    Permission.editSettings,
    Permission.manageMembers,
    Permission.viewPurchasePrices,
    Permission.viewProfitReports,
    Permission.manageAccounts,
    Permission.editOthersTxns,
    Permission.deleteTxns,
  };

  static bool has(MemberRole? role, Permission permission) {
    if (role == null) return false;
    if (role == MemberRole.owner || role == MemberRole.admin) return true;
    // Salesman: everything else defaults to false (create sale/party/basic
    // billing is allowed by simply not being gated behind a permission).
    return !_ownerAdminOnly.contains(permission);
  }

  static bool isOwner(MemberRole? role) => role == MemberRole.owner;
}

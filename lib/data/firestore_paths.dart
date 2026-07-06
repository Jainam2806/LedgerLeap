/// Central definition of every Firestore path. No string literals for
/// collection names anywhere else in the codebase.
class FsPaths {
  FsPaths._();

  static const String users = 'users';
  static const String invites = 'invites';
  static const String firms = 'firms';

  static String user(String uid) => '$users/$uid';
  static String invite(String code) => '$invites/$code';
  static String firm(String firmId) => '$firms/$firmId';

  static String members(String firmId) => '${firm(firmId)}/members';
  static String member(String firmId, String uid) =>
      '${members(firmId)}/$uid';

  static String parties(String firmId) => '${firm(firmId)}/parties';
  static String party(String firmId, String id) => '${parties(firmId)}/$id';

  static String items(String firmId) => '${firm(firmId)}/items';
  static String item(String firmId, String id) => '${items(firmId)}/$id';
  static String batches(String firmId, String itemId) =>
      '${item(firmId, itemId)}/batches';

  static String itemCategories(String firmId) =>
      '${firm(firmId)}/itemCategories';
  static String expenseCategories(String firmId) =>
      '${firm(firmId)}/expenseCategories';

  static String accounts(String firmId) => '${firm(firmId)}/accounts';
  static String account(String firmId, String id) =>
      '${accounts(firmId)}/$id';

  static String txns(String firmId) => '${firm(firmId)}/txns';
  static String txn(String firmId, String id) => '${txns(firmId)}/$id';

  static String stockMoves(String firmId) => '${firm(firmId)}/stockMoves';
  static String stockMove(String firmId, String id) =>
      '${stockMoves(firmId)}/$id';

  static String counters(String firmId) => '${firm(firmId)}/counters';
  static String counter(String firmId, String key) =>
      '${counters(firmId)}/$key';

  static String recurring(String firmId) => '${firm(firmId)}/recurring';
  static String stats(String firmId) => '${firm(firmId)}/stats';
  static String statsMonth(String firmId, String yyyyMM) =>
      '${stats(firmId)}/$yyyyMM';
}

/// Document-number formatting and parsing.
///
/// A full number is `prefix + counter` (e.g. "INV-42"). Counters are
/// per document-type per financial year, stored in Firestore
/// `counters/{type}_{fy}`. Offline saves take a provisional number that is
/// reconciled after sync.
class InvoiceNumbering {
  InvoiceNumbering._();

  static String counterKey(String txnType, String fy) => '${txnType}_$fy';

  static String format({required String prefix, required int number}) =>
      '$prefix$number';

  /// Extracts the numeric tail of a document number, or null.
  /// "INV-42" → 42, "42" → 42, "INV-" → null.
  static int? numericTail(String documentNumber) {
    final match = RegExp(r'(\d+)\s*$').firstMatch(documentNumber.trim());
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  /// Given the highest number already used, the next one to assign.
  static int next(int highestUsed) => highestUsed + 1;
}

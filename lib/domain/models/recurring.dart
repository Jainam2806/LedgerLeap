import 'package:freezed_annotation/freezed_annotation.dart';

part 'recurring.freezed.dart';

enum RecurringFrequency { daily, weekly, monthly }

/// A saved invoice template that gets re-issued automatically. The
/// [templateTxn] map is a full `Txn.toMap()` snapshot (minus id/number/
/// date/status/settlement fields, which are freshly assigned at each run).
@freezed
class RecurringInvoice with _$RecurringInvoice {
  const factory RecurringInvoice({
    required String id,
    required Map<String, dynamic> templateTxn,
    @Default('') String partyName,
    @Default(RecurringFrequency.monthly) RecurringFrequency frequency,
    required DateTime nextRunDate,
    DateTime? endDate,
    @Default(true) bool active,
  }) = _RecurringInvoice;

  const RecurringInvoice._();

  factory RecurringInvoice.fromMap(String id, Map<String, dynamic> map) =>
      RecurringInvoice(
        id: id,
        templateTxn: Map<String, dynamic>.from(
            map['templateTxn'] as Map? ?? const {}),
        partyName: (map['partyName'] as String?) ?? '',
        frequency: RecurringFrequency.values
            .byName((map['frequency'] as String?) ?? 'monthly'),
        nextRunDate: DateTime.fromMillisecondsSinceEpoch(
            (map['nextRunDate'] as num?)?.toInt() ?? 0),
        endDate: map['endDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch((map['endDate'] as num).toInt())
            : null,
        active: (map['active'] as bool?) ?? true,
      );

  Map<String, dynamic> toMap() => {
        'templateTxn': templateTxn,
        'partyName': partyName,
        'frequency': frequency.name,
        'nextRunDate': nextRunDate.millisecondsSinceEpoch,
        'endDate': endDate?.millisecondsSinceEpoch,
        'active': active,
      };

  static DateTime advance(DateTime date, RecurringFrequency frequency) {
    switch (frequency) {
      case RecurringFrequency.daily:
        return date.add(const Duration(days: 1));
      case RecurringFrequency.weekly:
        return date.add(const Duration(days: 7));
      case RecurringFrequency.monthly:
        final month = date.month == 12 ? 1 : date.month + 1;
        final year = date.month == 12 ? date.year + 1 : date.year;
        return DateTime(year, month, date.day);
    }
  }
}

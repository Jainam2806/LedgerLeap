import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';

enum AccountType { cash, bank }

@freezed
class Account with _$Account {
  const factory Account({
    required String id,
    required String name,
    @Default(AccountType.cash) AccountType type,
    @Default(0) int openingBalancePaise,
    DateTime? openingBalanceAsOf,
    @Default('') String bankName,
    @Default('') String accountNumber,
    @Default('') String ifsc,
    @Default('') String upiId,
    @Default(0) int currentBalancePaise, // denormalized
    @Default(false) bool isDeleted,
  }) = _Account;

  const Account._();

  factory Account.fromMap(String id, Map<String, dynamic> map) => Account(
        id: id,
        name: (map['name'] as String?) ?? '',
        type: AccountType.values.byName((map['type'] as String?) ?? 'cash'),
        openingBalancePaise: (map['openingBalance'] as num?)?.toInt() ?? 0,
        openingBalanceAsOf: map['openingBalanceAsOf'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['openingBalanceAsOf'] as num).toInt())
            : null,
        bankName: (map['bankName'] as String?) ?? '',
        accountNumber: (map['accountNumber'] as String?) ?? '',
        ifsc: (map['ifsc'] as String?) ?? '',
        upiId: (map['upiId'] as String?) ?? '',
        currentBalancePaise: (map['currentBalance'] as num?)?.toInt() ?? 0,
        isDeleted: (map['isDeleted'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'openingBalance': openingBalancePaise,
        'openingBalanceAsOf': openingBalanceAsOf?.millisecondsSinceEpoch,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'ifsc': ifsc,
        'upiId': upiId,
        'currentBalance': currentBalancePaise,
        'isDeleted': isDeleted,
      };
}

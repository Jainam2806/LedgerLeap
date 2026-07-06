import 'package:freezed_annotation/freezed_annotation.dart';

part 'party.freezed.dart';

enum PartyType { customer, supplier, both }

enum GstRegistrationType { regular, composition, unregistered, consumer }

enum PriceLevel { retail, wholesale }

enum OpeningBalanceType { receivable, payable }

@freezed
class Address with _$Address {
  const factory Address({
    @Default('') String line1,
    @Default('') String line2,
    @Default('') String city,
    @Default('') String pincode,
    @Default('') String stateCode,
  }) = _Address;

  const Address._();

  factory Address.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const Address();
    return Address(
      line1: (map['line1'] as String?) ?? '',
      line2: (map['line2'] as String?) ?? '',
      city: (map['city'] as String?) ?? '',
      pincode: (map['pincode'] as String?) ?? '',
      stateCode: (map['stateCode'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'line1': line1,
        'line2': line2,
        'city': city,
        'pincode': pincode,
        'stateCode': stateCode,
      };

  String get display => [line1, line2, city, pincode]
      .where((s) => s.isNotEmpty)
      .join(', ');
}

@freezed
class Party with _$Party {
  const factory Party({
    required String id,
    required String name,
    @Default(PartyType.customer) PartyType type,
    @Default('') String gstin,
    @Default(GstRegistrationType.unregistered) GstRegistrationType gstType,
    @Default('') String stateCode,
    @Default(Address()) Address billingAddress,
    @Default(Address()) Address shippingAddress,
    @Default('') String phone,
    @Default('') String email,
    @Default(0) int openingBalancePaise,
    @Default(OpeningBalanceType.receivable) OpeningBalanceType openingBalanceType,
    DateTime? openingBalanceAsOf,
    @Default(false) bool creditLimitEnabled,
    @Default(0) int creditLimitPaise,
    @Default(PriceLevel.retail) PriceLevel priceLevel,
    @Default(0) int currentBalancePaise,
    @Default(0) num loyaltyPoints,
    @Default('') String groupName,
    @Default(false) bool isDeleted,
  }) = _Party;

  const Party._();

  /// Signed opening balance: positive = party owes the firm.
  int get signedOpeningBalancePaise =>
      openingBalanceType == OpeningBalanceType.receivable
          ? openingBalancePaise
          : -openingBalancePaise;

  factory Party.fromMap(String id, Map<String, dynamic> map) => Party(
        id: id,
        name: (map['name'] as String?) ?? '',
        type: PartyType.values.byName((map['type'] as String?) ?? 'customer'),
        gstin: (map['gstin'] as String?) ?? '',
        gstType: GstRegistrationType.values
            .byName((map['gstType'] as String?) ?? 'unregistered'),
        stateCode: (map['stateCode'] as String?) ?? '',
        billingAddress:
            Address.fromMap(map['billingAddress'] as Map<String, dynamic>?),
        shippingAddress:
            Address.fromMap(map['shippingAddress'] as Map<String, dynamic>?),
        phone: (map['phone'] as String?) ?? '',
        email: (map['email'] as String?) ?? '',
        openingBalancePaise: (map['openingBalance'] as num?)?.toInt() ?? 0,
        openingBalanceType: OpeningBalanceType.values
            .byName((map['openingBalanceType'] as String?) ?? 'receivable'),
        openingBalanceAsOf: map['openingBalanceAsOf'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['openingBalanceAsOf'] as num).toInt())
            : null,
        creditLimitEnabled: (map['creditLimitEnabled'] as bool?) ?? false,
        creditLimitPaise: (map['creditLimit'] as num?)?.toInt() ?? 0,
        priceLevel:
            PriceLevel.values.byName((map['priceLevel'] as String?) ?? 'retail'),
        currentBalancePaise: (map['currentBalance'] as num?)?.toInt() ?? 0,
        loyaltyPoints: (map['loyaltyPoints'] as num?) ?? 0,
        groupName: (map['groupName'] as String?) ?? '',
        isDeleted: (map['isDeleted'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'gstin': gstin,
        'gstType': gstType.name,
        'stateCode': stateCode,
        'billingAddress': billingAddress.toMap(),
        'shippingAddress': shippingAddress.toMap(),
        'phone': phone,
        'email': email,
        'openingBalance': openingBalancePaise,
        'openingBalanceType': openingBalanceType.name,
        'openingBalanceAsOf': openingBalanceAsOf?.millisecondsSinceEpoch,
        'creditLimitEnabled': creditLimitEnabled,
        'creditLimit': creditLimitPaise,
        'priceLevel': priceLevel.name,
        'currentBalance': currentBalancePaise,
        'loyaltyPoints': loyaltyPoints,
        'groupName': groupName,
        'isDeleted': isDeleted,
      };
}

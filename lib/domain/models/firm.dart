import 'package:freezed_annotation/freezed_annotation.dart';

import 'party.dart';

part 'firm.freezed.dart';

enum MemberRole { owner, admin, salesman }

@freezed
class FirmSettings with _$FirmSettings {
  const factory FirmSettings({
    @Default(4) int fyStartMonth,
    @Default({}) Map<String, String> invoicePrefixes,
    @Default(false) bool defaultTaxInclusive,
    @Default(true) bool roundOffEnabled,
    @Default(false) bool compositionScheme,
    @Default('classic') String pdfTemplateId,
    @Default('00695C') String pdfColorHex,
    @Default('') String logoBase64,
    @Default('') String signatureBase64,
    @Default('') String termsAndConditions,
    @Default('') String upiId,
    @Default(58) int thermalPaperWidthMm,
    @Default(0) num loyaltyRupeesPerPoint,
    @Default(true) bool showPreviousBalanceOnInvoice,
  }) = _FirmSettings;

  const FirmSettings._();

  factory FirmSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const FirmSettings();
    return FirmSettings(
      fyStartMonth: (map['fyStartMonth'] as num?)?.toInt() ?? 4,
      invoicePrefixes: ((map['invoicePrefixes'] as Map<String, dynamic>?) ?? {})
          .map((k, v) => MapEntry(k, v as String)),
      defaultTaxInclusive: (map['defaultTaxInclusive'] as bool?) ?? false,
      roundOffEnabled: (map['roundOffEnabled'] as bool?) ?? true,
      compositionScheme: (map['compositionScheme'] as bool?) ?? false,
      pdfTemplateId: (map['pdfTemplateId'] as String?) ?? 'classic',
      pdfColorHex: (map['pdfColorHex'] as String?) ?? '00695C',
      logoBase64: (map['logoBase64'] as String?) ?? '',
      signatureBase64: (map['signatureBase64'] as String?) ?? '',
      termsAndConditions: (map['termsAndConditions'] as String?) ?? '',
      upiId: (map['upiId'] as String?) ?? '',
      thermalPaperWidthMm: (map['thermalPaperWidth'] as num?)?.toInt() ?? 58,
      loyaltyRupeesPerPoint: (map['loyaltyRupeesPerPoint'] as num?) ?? 0,
      showPreviousBalanceOnInvoice:
          (map['showPreviousBalanceOnInvoice'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'fyStartMonth': fyStartMonth,
        'invoicePrefixes': invoicePrefixes,
        'defaultTaxInclusive': defaultTaxInclusive,
        'roundOffEnabled': roundOffEnabled,
        'compositionScheme': compositionScheme,
        'pdfTemplateId': pdfTemplateId,
        'pdfColorHex': pdfColorHex,
        'logoBase64': logoBase64,
        'signatureBase64': signatureBase64,
        'termsAndConditions': termsAndConditions,
        'upiId': upiId,
        'thermalPaperWidth': thermalPaperWidthMm,
        'loyaltyRupeesPerPoint': loyaltyRupeesPerPoint,
        'showPreviousBalanceOnInvoice': showPreviousBalanceOnInvoice,
      };
}

@freezed
class Firm with _$Firm {
  const factory Firm({
    required String id,
    required String name,
    @Default('') String legalName,
    @Default('') String gstin,
    @Default('') String pan,
    @Default('') String phone,
    @Default('') String email,
    @Default(Address()) Address address,
    @Default(FirmSettings()) FirmSettings settings,
    @Default(false) bool isDeleted,
  }) = _Firm;

  const Firm._();

  /// The firm's GST state code drives intra/inter-state tax splits.
  String get stateCode => address.stateCode;

  factory Firm.fromMap(String id, Map<String, dynamic> map) => Firm(
        id: id,
        name: (map['name'] as String?) ?? '',
        legalName: (map['legalName'] as String?) ?? '',
        gstin: (map['gstin'] as String?) ?? '',
        pan: (map['pan'] as String?) ?? '',
        phone: (map['phone'] as String?) ?? '',
        email: (map['email'] as String?) ?? '',
        address: Address.fromMap(map['address'] as Map<String, dynamic>?),
        settings:
            FirmSettings.fromMap(map['settings'] as Map<String, dynamic>?),
        isDeleted: (map['isDeleted'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'legalName': legalName,
        'gstin': gstin,
        'pan': pan,
        'phone': phone,
        'email': email,
        'address': address.toMap(),
        'settings': settings.toMap(),
        'isDeleted': isDeleted,
      };
}

@freezed
class Member with _$Member {
  const factory Member({
    required String uid,
    required MemberRole role,
    @Default('') String email,
    @Default('') String displayName,
    @Default('active') String status, // active | revoked
  }) = _Member;

  const Member._();

  bool get isActive => status == 'active';

  factory Member.fromMap(String uid, Map<String, dynamic> map) => Member(
        uid: uid,
        role: MemberRole.values.byName((map['role'] as String?) ?? 'salesman'),
        email: (map['email'] as String?) ?? '',
        displayName: (map['displayName'] as String?) ?? '',
        status: (map['status'] as String?) ?? 'active',
      );

  Map<String, dynamic> toMap() => {
        'role': role.name,
        'email': email,
        'displayName': displayName,
        'status': status,
      };
}

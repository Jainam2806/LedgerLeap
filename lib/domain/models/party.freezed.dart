// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'party.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Address {
  String get line1 => throw _privateConstructorUsedError;
  String get line2 => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String get pincode => throw _privateConstructorUsedError;
  String get stateCode => throw _privateConstructorUsedError;

  /// Create a copy of Address
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AddressCopyWith<Address> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AddressCopyWith<$Res> {
  factory $AddressCopyWith(Address value, $Res Function(Address) then) =
      _$AddressCopyWithImpl<$Res, Address>;
  @useResult
  $Res call(
      {String line1,
      String line2,
      String city,
      String pincode,
      String stateCode});
}

/// @nodoc
class _$AddressCopyWithImpl<$Res, $Val extends Address>
    implements $AddressCopyWith<$Res> {
  _$AddressCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Address
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? line1 = null,
    Object? line2 = null,
    Object? city = null,
    Object? pincode = null,
    Object? stateCode = null,
  }) {
    return _then(_value.copyWith(
      line1: null == line1
          ? _value.line1
          : line1 // ignore: cast_nullable_to_non_nullable
              as String,
      line2: null == line2
          ? _value.line2
          : line2 // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      pincode: null == pincode
          ? _value.pincode
          : pincode // ignore: cast_nullable_to_non_nullable
              as String,
      stateCode: null == stateCode
          ? _value.stateCode
          : stateCode // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AddressImplCopyWith<$Res> implements $AddressCopyWith<$Res> {
  factory _$$AddressImplCopyWith(
          _$AddressImpl value, $Res Function(_$AddressImpl) then) =
      __$$AddressImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String line1,
      String line2,
      String city,
      String pincode,
      String stateCode});
}

/// @nodoc
class __$$AddressImplCopyWithImpl<$Res>
    extends _$AddressCopyWithImpl<$Res, _$AddressImpl>
    implements _$$AddressImplCopyWith<$Res> {
  __$$AddressImplCopyWithImpl(
      _$AddressImpl _value, $Res Function(_$AddressImpl) _then)
      : super(_value, _then);

  /// Create a copy of Address
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? line1 = null,
    Object? line2 = null,
    Object? city = null,
    Object? pincode = null,
    Object? stateCode = null,
  }) {
    return _then(_$AddressImpl(
      line1: null == line1
          ? _value.line1
          : line1 // ignore: cast_nullable_to_non_nullable
              as String,
      line2: null == line2
          ? _value.line2
          : line2 // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      pincode: null == pincode
          ? _value.pincode
          : pincode // ignore: cast_nullable_to_non_nullable
              as String,
      stateCode: null == stateCode
          ? _value.stateCode
          : stateCode // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$AddressImpl extends _Address {
  const _$AddressImpl(
      {this.line1 = '',
      this.line2 = '',
      this.city = '',
      this.pincode = '',
      this.stateCode = ''})
      : super._();

  @override
  @JsonKey()
  final String line1;
  @override
  @JsonKey()
  final String line2;
  @override
  @JsonKey()
  final String city;
  @override
  @JsonKey()
  final String pincode;
  @override
  @JsonKey()
  final String stateCode;

  @override
  String toString() {
    return 'Address(line1: $line1, line2: $line2, city: $city, pincode: $pincode, stateCode: $stateCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AddressImpl &&
            (identical(other.line1, line1) || other.line1 == line1) &&
            (identical(other.line2, line2) || other.line2 == line2) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.pincode, pincode) || other.pincode == pincode) &&
            (identical(other.stateCode, stateCode) ||
                other.stateCode == stateCode));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, line1, line2, city, pincode, stateCode);

  /// Create a copy of Address
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AddressImplCopyWith<_$AddressImpl> get copyWith =>
      __$$AddressImplCopyWithImpl<_$AddressImpl>(this, _$identity);
}

abstract class _Address extends Address {
  const factory _Address(
      {final String line1,
      final String line2,
      final String city,
      final String pincode,
      final String stateCode}) = _$AddressImpl;
  const _Address._() : super._();

  @override
  String get line1;
  @override
  String get line2;
  @override
  String get city;
  @override
  String get pincode;
  @override
  String get stateCode;

  /// Create a copy of Address
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AddressImplCopyWith<_$AddressImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Party {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  PartyType get type => throw _privateConstructorUsedError;
  String get gstin => throw _privateConstructorUsedError;
  GstRegistrationType get gstType => throw _privateConstructorUsedError;
  String get stateCode => throw _privateConstructorUsedError;
  Address get billingAddress => throw _privateConstructorUsedError;
  Address get shippingAddress => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  int get openingBalancePaise => throw _privateConstructorUsedError;
  OpeningBalanceType get openingBalanceType =>
      throw _privateConstructorUsedError;
  DateTime? get openingBalanceAsOf => throw _privateConstructorUsedError;
  bool get creditLimitEnabled => throw _privateConstructorUsedError;
  int get creditLimitPaise => throw _privateConstructorUsedError;
  PriceLevel get priceLevel => throw _privateConstructorUsedError;
  int get currentBalancePaise => throw _privateConstructorUsedError;
  num get loyaltyPoints => throw _privateConstructorUsedError;
  String get groupName => throw _privateConstructorUsedError;
  bool get isDeleted => throw _privateConstructorUsedError;

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PartyCopyWith<Party> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PartyCopyWith<$Res> {
  factory $PartyCopyWith(Party value, $Res Function(Party) then) =
      _$PartyCopyWithImpl<$Res, Party>;
  @useResult
  $Res call(
      {String id,
      String name,
      PartyType type,
      String gstin,
      GstRegistrationType gstType,
      String stateCode,
      Address billingAddress,
      Address shippingAddress,
      String phone,
      String email,
      int openingBalancePaise,
      OpeningBalanceType openingBalanceType,
      DateTime? openingBalanceAsOf,
      bool creditLimitEnabled,
      int creditLimitPaise,
      PriceLevel priceLevel,
      int currentBalancePaise,
      num loyaltyPoints,
      String groupName,
      bool isDeleted});

  $AddressCopyWith<$Res> get billingAddress;
  $AddressCopyWith<$Res> get shippingAddress;
}

/// @nodoc
class _$PartyCopyWithImpl<$Res, $Val extends Party>
    implements $PartyCopyWith<$Res> {
  _$PartyCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? gstin = null,
    Object? gstType = null,
    Object? stateCode = null,
    Object? billingAddress = null,
    Object? shippingAddress = null,
    Object? phone = null,
    Object? email = null,
    Object? openingBalancePaise = null,
    Object? openingBalanceType = null,
    Object? openingBalanceAsOf = freezed,
    Object? creditLimitEnabled = null,
    Object? creditLimitPaise = null,
    Object? priceLevel = null,
    Object? currentBalancePaise = null,
    Object? loyaltyPoints = null,
    Object? groupName = null,
    Object? isDeleted = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as PartyType,
      gstin: null == gstin
          ? _value.gstin
          : gstin // ignore: cast_nullable_to_non_nullable
              as String,
      gstType: null == gstType
          ? _value.gstType
          : gstType // ignore: cast_nullable_to_non_nullable
              as GstRegistrationType,
      stateCode: null == stateCode
          ? _value.stateCode
          : stateCode // ignore: cast_nullable_to_non_nullable
              as String,
      billingAddress: null == billingAddress
          ? _value.billingAddress
          : billingAddress // ignore: cast_nullable_to_non_nullable
              as Address,
      shippingAddress: null == shippingAddress
          ? _value.shippingAddress
          : shippingAddress // ignore: cast_nullable_to_non_nullable
              as Address,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      openingBalancePaise: null == openingBalancePaise
          ? _value.openingBalancePaise
          : openingBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      openingBalanceType: null == openingBalanceType
          ? _value.openingBalanceType
          : openingBalanceType // ignore: cast_nullable_to_non_nullable
              as OpeningBalanceType,
      openingBalanceAsOf: freezed == openingBalanceAsOf
          ? _value.openingBalanceAsOf
          : openingBalanceAsOf // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      creditLimitEnabled: null == creditLimitEnabled
          ? _value.creditLimitEnabled
          : creditLimitEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      creditLimitPaise: null == creditLimitPaise
          ? _value.creditLimitPaise
          : creditLimitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      priceLevel: null == priceLevel
          ? _value.priceLevel
          : priceLevel // ignore: cast_nullable_to_non_nullable
              as PriceLevel,
      currentBalancePaise: null == currentBalancePaise
          ? _value.currentBalancePaise
          : currentBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      loyaltyPoints: null == loyaltyPoints
          ? _value.loyaltyPoints
          : loyaltyPoints // ignore: cast_nullable_to_non_nullable
              as num,
      groupName: null == groupName
          ? _value.groupName
          : groupName // ignore: cast_nullable_to_non_nullable
              as String,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AddressCopyWith<$Res> get billingAddress {
    return $AddressCopyWith<$Res>(_value.billingAddress, (value) {
      return _then(_value.copyWith(billingAddress: value) as $Val);
    });
  }

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AddressCopyWith<$Res> get shippingAddress {
    return $AddressCopyWith<$Res>(_value.shippingAddress, (value) {
      return _then(_value.copyWith(shippingAddress: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PartyImplCopyWith<$Res> implements $PartyCopyWith<$Res> {
  factory _$$PartyImplCopyWith(
          _$PartyImpl value, $Res Function(_$PartyImpl) then) =
      __$$PartyImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      PartyType type,
      String gstin,
      GstRegistrationType gstType,
      String stateCode,
      Address billingAddress,
      Address shippingAddress,
      String phone,
      String email,
      int openingBalancePaise,
      OpeningBalanceType openingBalanceType,
      DateTime? openingBalanceAsOf,
      bool creditLimitEnabled,
      int creditLimitPaise,
      PriceLevel priceLevel,
      int currentBalancePaise,
      num loyaltyPoints,
      String groupName,
      bool isDeleted});

  @override
  $AddressCopyWith<$Res> get billingAddress;
  @override
  $AddressCopyWith<$Res> get shippingAddress;
}

/// @nodoc
class __$$PartyImplCopyWithImpl<$Res>
    extends _$PartyCopyWithImpl<$Res, _$PartyImpl>
    implements _$$PartyImplCopyWith<$Res> {
  __$$PartyImplCopyWithImpl(
      _$PartyImpl _value, $Res Function(_$PartyImpl) _then)
      : super(_value, _then);

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? gstin = null,
    Object? gstType = null,
    Object? stateCode = null,
    Object? billingAddress = null,
    Object? shippingAddress = null,
    Object? phone = null,
    Object? email = null,
    Object? openingBalancePaise = null,
    Object? openingBalanceType = null,
    Object? openingBalanceAsOf = freezed,
    Object? creditLimitEnabled = null,
    Object? creditLimitPaise = null,
    Object? priceLevel = null,
    Object? currentBalancePaise = null,
    Object? loyaltyPoints = null,
    Object? groupName = null,
    Object? isDeleted = null,
  }) {
    return _then(_$PartyImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as PartyType,
      gstin: null == gstin
          ? _value.gstin
          : gstin // ignore: cast_nullable_to_non_nullable
              as String,
      gstType: null == gstType
          ? _value.gstType
          : gstType // ignore: cast_nullable_to_non_nullable
              as GstRegistrationType,
      stateCode: null == stateCode
          ? _value.stateCode
          : stateCode // ignore: cast_nullable_to_non_nullable
              as String,
      billingAddress: null == billingAddress
          ? _value.billingAddress
          : billingAddress // ignore: cast_nullable_to_non_nullable
              as Address,
      shippingAddress: null == shippingAddress
          ? _value.shippingAddress
          : shippingAddress // ignore: cast_nullable_to_non_nullable
              as Address,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      openingBalancePaise: null == openingBalancePaise
          ? _value.openingBalancePaise
          : openingBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      openingBalanceType: null == openingBalanceType
          ? _value.openingBalanceType
          : openingBalanceType // ignore: cast_nullable_to_non_nullable
              as OpeningBalanceType,
      openingBalanceAsOf: freezed == openingBalanceAsOf
          ? _value.openingBalanceAsOf
          : openingBalanceAsOf // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      creditLimitEnabled: null == creditLimitEnabled
          ? _value.creditLimitEnabled
          : creditLimitEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      creditLimitPaise: null == creditLimitPaise
          ? _value.creditLimitPaise
          : creditLimitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      priceLevel: null == priceLevel
          ? _value.priceLevel
          : priceLevel // ignore: cast_nullable_to_non_nullable
              as PriceLevel,
      currentBalancePaise: null == currentBalancePaise
          ? _value.currentBalancePaise
          : currentBalancePaise // ignore: cast_nullable_to_non_nullable
              as int,
      loyaltyPoints: null == loyaltyPoints
          ? _value.loyaltyPoints
          : loyaltyPoints // ignore: cast_nullable_to_non_nullable
              as num,
      groupName: null == groupName
          ? _value.groupName
          : groupName // ignore: cast_nullable_to_non_nullable
              as String,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$PartyImpl extends _Party {
  const _$PartyImpl(
      {required this.id,
      required this.name,
      this.type = PartyType.customer,
      this.gstin = '',
      this.gstType = GstRegistrationType.unregistered,
      this.stateCode = '',
      this.billingAddress = const Address(),
      this.shippingAddress = const Address(),
      this.phone = '',
      this.email = '',
      this.openingBalancePaise = 0,
      this.openingBalanceType = OpeningBalanceType.receivable,
      this.openingBalanceAsOf,
      this.creditLimitEnabled = false,
      this.creditLimitPaise = 0,
      this.priceLevel = PriceLevel.retail,
      this.currentBalancePaise = 0,
      this.loyaltyPoints = 0,
      this.groupName = '',
      this.isDeleted = false})
      : super._();

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey()
  final PartyType type;
  @override
  @JsonKey()
  final String gstin;
  @override
  @JsonKey()
  final GstRegistrationType gstType;
  @override
  @JsonKey()
  final String stateCode;
  @override
  @JsonKey()
  final Address billingAddress;
  @override
  @JsonKey()
  final Address shippingAddress;
  @override
  @JsonKey()
  final String phone;
  @override
  @JsonKey()
  final String email;
  @override
  @JsonKey()
  final int openingBalancePaise;
  @override
  @JsonKey()
  final OpeningBalanceType openingBalanceType;
  @override
  final DateTime? openingBalanceAsOf;
  @override
  @JsonKey()
  final bool creditLimitEnabled;
  @override
  @JsonKey()
  final int creditLimitPaise;
  @override
  @JsonKey()
  final PriceLevel priceLevel;
  @override
  @JsonKey()
  final int currentBalancePaise;
  @override
  @JsonKey()
  final num loyaltyPoints;
  @override
  @JsonKey()
  final String groupName;
  @override
  @JsonKey()
  final bool isDeleted;

  @override
  String toString() {
    return 'Party(id: $id, name: $name, type: $type, gstin: $gstin, gstType: $gstType, stateCode: $stateCode, billingAddress: $billingAddress, shippingAddress: $shippingAddress, phone: $phone, email: $email, openingBalancePaise: $openingBalancePaise, openingBalanceType: $openingBalanceType, openingBalanceAsOf: $openingBalanceAsOf, creditLimitEnabled: $creditLimitEnabled, creditLimitPaise: $creditLimitPaise, priceLevel: $priceLevel, currentBalancePaise: $currentBalancePaise, loyaltyPoints: $loyaltyPoints, groupName: $groupName, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PartyImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.gstin, gstin) || other.gstin == gstin) &&
            (identical(other.gstType, gstType) || other.gstType == gstType) &&
            (identical(other.stateCode, stateCode) ||
                other.stateCode == stateCode) &&
            (identical(other.billingAddress, billingAddress) ||
                other.billingAddress == billingAddress) &&
            (identical(other.shippingAddress, shippingAddress) ||
                other.shippingAddress == shippingAddress) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.openingBalancePaise, openingBalancePaise) ||
                other.openingBalancePaise == openingBalancePaise) &&
            (identical(other.openingBalanceType, openingBalanceType) ||
                other.openingBalanceType == openingBalanceType) &&
            (identical(other.openingBalanceAsOf, openingBalanceAsOf) ||
                other.openingBalanceAsOf == openingBalanceAsOf) &&
            (identical(other.creditLimitEnabled, creditLimitEnabled) ||
                other.creditLimitEnabled == creditLimitEnabled) &&
            (identical(other.creditLimitPaise, creditLimitPaise) ||
                other.creditLimitPaise == creditLimitPaise) &&
            (identical(other.priceLevel, priceLevel) ||
                other.priceLevel == priceLevel) &&
            (identical(other.currentBalancePaise, currentBalancePaise) ||
                other.currentBalancePaise == currentBalancePaise) &&
            (identical(other.loyaltyPoints, loyaltyPoints) ||
                other.loyaltyPoints == loyaltyPoints) &&
            (identical(other.groupName, groupName) ||
                other.groupName == groupName) &&
            (identical(other.isDeleted, isDeleted) ||
                other.isDeleted == isDeleted));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        name,
        type,
        gstin,
        gstType,
        stateCode,
        billingAddress,
        shippingAddress,
        phone,
        email,
        openingBalancePaise,
        openingBalanceType,
        openingBalanceAsOf,
        creditLimitEnabled,
        creditLimitPaise,
        priceLevel,
        currentBalancePaise,
        loyaltyPoints,
        groupName,
        isDeleted
      ]);

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PartyImplCopyWith<_$PartyImpl> get copyWith =>
      __$$PartyImplCopyWithImpl<_$PartyImpl>(this, _$identity);
}

abstract class _Party extends Party {
  const factory _Party(
      {required final String id,
      required final String name,
      final PartyType type,
      final String gstin,
      final GstRegistrationType gstType,
      final String stateCode,
      final Address billingAddress,
      final Address shippingAddress,
      final String phone,
      final String email,
      final int openingBalancePaise,
      final OpeningBalanceType openingBalanceType,
      final DateTime? openingBalanceAsOf,
      final bool creditLimitEnabled,
      final int creditLimitPaise,
      final PriceLevel priceLevel,
      final int currentBalancePaise,
      final num loyaltyPoints,
      final String groupName,
      final bool isDeleted}) = _$PartyImpl;
  const _Party._() : super._();

  @override
  String get id;
  @override
  String get name;
  @override
  PartyType get type;
  @override
  String get gstin;
  @override
  GstRegistrationType get gstType;
  @override
  String get stateCode;
  @override
  Address get billingAddress;
  @override
  Address get shippingAddress;
  @override
  String get phone;
  @override
  String get email;
  @override
  int get openingBalancePaise;
  @override
  OpeningBalanceType get openingBalanceType;
  @override
  DateTime? get openingBalanceAsOf;
  @override
  bool get creditLimitEnabled;
  @override
  int get creditLimitPaise;
  @override
  PriceLevel get priceLevel;
  @override
  int get currentBalancePaise;
  @override
  num get loyaltyPoints;
  @override
  String get groupName;
  @override
  bool get isDeleted;

  /// Create a copy of Party
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PartyImplCopyWith<_$PartyImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

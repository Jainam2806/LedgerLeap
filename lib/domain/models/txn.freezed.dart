// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'txn.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$PartySnapshot {
  String get name => throw _privateConstructorUsedError;
  String get gstin => throw _privateConstructorUsedError;
  String get gstType => throw _privateConstructorUsedError;
  String get stateCode => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get billingAddress => throw _privateConstructorUsedError;
  String get shippingAddress => throw _privateConstructorUsedError;

  /// Create a copy of PartySnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PartySnapshotCopyWith<PartySnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PartySnapshotCopyWith<$Res> {
  factory $PartySnapshotCopyWith(
          PartySnapshot value, $Res Function(PartySnapshot) then) =
      _$PartySnapshotCopyWithImpl<$Res, PartySnapshot>;
  @useResult
  $Res call(
      {String name,
      String gstin,
      String gstType,
      String stateCode,
      String phone,
      String billingAddress,
      String shippingAddress});
}

/// @nodoc
class _$PartySnapshotCopyWithImpl<$Res, $Val extends PartySnapshot>
    implements $PartySnapshotCopyWith<$Res> {
  _$PartySnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PartySnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? gstin = null,
    Object? gstType = null,
    Object? stateCode = null,
    Object? phone = null,
    Object? billingAddress = null,
    Object? shippingAddress = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      gstin: null == gstin
          ? _value.gstin
          : gstin // ignore: cast_nullable_to_non_nullable
              as String,
      gstType: null == gstType
          ? _value.gstType
          : gstType // ignore: cast_nullable_to_non_nullable
              as String,
      stateCode: null == stateCode
          ? _value.stateCode
          : stateCode // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      billingAddress: null == billingAddress
          ? _value.billingAddress
          : billingAddress // ignore: cast_nullable_to_non_nullable
              as String,
      shippingAddress: null == shippingAddress
          ? _value.shippingAddress
          : shippingAddress // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PartySnapshotImplCopyWith<$Res>
    implements $PartySnapshotCopyWith<$Res> {
  factory _$$PartySnapshotImplCopyWith(
          _$PartySnapshotImpl value, $Res Function(_$PartySnapshotImpl) then) =
      __$$PartySnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String gstin,
      String gstType,
      String stateCode,
      String phone,
      String billingAddress,
      String shippingAddress});
}

/// @nodoc
class __$$PartySnapshotImplCopyWithImpl<$Res>
    extends _$PartySnapshotCopyWithImpl<$Res, _$PartySnapshotImpl>
    implements _$$PartySnapshotImplCopyWith<$Res> {
  __$$PartySnapshotImplCopyWithImpl(
      _$PartySnapshotImpl _value, $Res Function(_$PartySnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of PartySnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? gstin = null,
    Object? gstType = null,
    Object? stateCode = null,
    Object? phone = null,
    Object? billingAddress = null,
    Object? shippingAddress = null,
  }) {
    return _then(_$PartySnapshotImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      gstin: null == gstin
          ? _value.gstin
          : gstin // ignore: cast_nullable_to_non_nullable
              as String,
      gstType: null == gstType
          ? _value.gstType
          : gstType // ignore: cast_nullable_to_non_nullable
              as String,
      stateCode: null == stateCode
          ? _value.stateCode
          : stateCode // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      billingAddress: null == billingAddress
          ? _value.billingAddress
          : billingAddress // ignore: cast_nullable_to_non_nullable
              as String,
      shippingAddress: null == shippingAddress
          ? _value.shippingAddress
          : shippingAddress // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$PartySnapshotImpl extends _PartySnapshot {
  const _$PartySnapshotImpl(
      {this.name = '',
      this.gstin = '',
      this.gstType = '',
      this.stateCode = '',
      this.phone = '',
      this.billingAddress = '',
      this.shippingAddress = ''})
      : super._();

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String gstin;
  @override
  @JsonKey()
  final String gstType;
  @override
  @JsonKey()
  final String stateCode;
  @override
  @JsonKey()
  final String phone;
  @override
  @JsonKey()
  final String billingAddress;
  @override
  @JsonKey()
  final String shippingAddress;

  @override
  String toString() {
    return 'PartySnapshot(name: $name, gstin: $gstin, gstType: $gstType, stateCode: $stateCode, phone: $phone, billingAddress: $billingAddress, shippingAddress: $shippingAddress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PartySnapshotImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.gstin, gstin) || other.gstin == gstin) &&
            (identical(other.gstType, gstType) || other.gstType == gstType) &&
            (identical(other.stateCode, stateCode) ||
                other.stateCode == stateCode) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.billingAddress, billingAddress) ||
                other.billingAddress == billingAddress) &&
            (identical(other.shippingAddress, shippingAddress) ||
                other.shippingAddress == shippingAddress));
  }

  @override
  int get hashCode => Object.hash(runtimeType, name, gstin, gstType, stateCode,
      phone, billingAddress, shippingAddress);

  /// Create a copy of PartySnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PartySnapshotImplCopyWith<_$PartySnapshotImpl> get copyWith =>
      __$$PartySnapshotImplCopyWithImpl<_$PartySnapshotImpl>(this, _$identity);
}

abstract class _PartySnapshot extends PartySnapshot {
  const factory _PartySnapshot(
      {final String name,
      final String gstin,
      final String gstType,
      final String stateCode,
      final String phone,
      final String billingAddress,
      final String shippingAddress}) = _$PartySnapshotImpl;
  const _PartySnapshot._() : super._();

  @override
  String get name;
  @override
  String get gstin;
  @override
  String get gstType;
  @override
  String get stateCode;
  @override
  String get phone;
  @override
  String get billingAddress;
  @override
  String get shippingAddress;

  /// Create a copy of PartySnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PartySnapshotImplCopyWith<_$PartySnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TxnLine {
  String get itemId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get hsn => throw _privateConstructorUsedError;
  num get qty => throw _privateConstructorUsedError;
  String get unit => throw _privateConstructorUsedError;
  num get unitsPerBase => throw _privateConstructorUsedError;
  int get pricePerUnitPaise => throw _privateConstructorUsedError;
  bool get priceIncludesTax => throw _privateConstructorUsedError;
  num? get discountPct => throw _privateConstructorUsedError;
  int get discountPaise => throw _privateConstructorUsedError;
  int get gstRateBp => throw _privateConstructorUsedError;
  int get cessRateBp => throw _privateConstructorUsedError;
  int get cessPerUnitPaise => throw _privateConstructorUsedError;
  int get taxableValuePaise => throw _privateConstructorUsedError;
  int get cgstPaise => throw _privateConstructorUsedError;
  int get sgstPaise => throw _privateConstructorUsedError;
  int get igstPaise => throw _privateConstructorUsedError;
  int get cessPaise => throw _privateConstructorUsedError;
  String get batchNo => throw _privateConstructorUsedError;
  DateTime? get expiryDate => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;

  /// Create a copy of TxnLine
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TxnLineCopyWith<TxnLine> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TxnLineCopyWith<$Res> {
  factory $TxnLineCopyWith(TxnLine value, $Res Function(TxnLine) then) =
      _$TxnLineCopyWithImpl<$Res, TxnLine>;
  @useResult
  $Res call(
      {String itemId,
      String name,
      String hsn,
      num qty,
      String unit,
      num unitsPerBase,
      int pricePerUnitPaise,
      bool priceIncludesTax,
      num? discountPct,
      int discountPaise,
      int gstRateBp,
      int cessRateBp,
      int cessPerUnitPaise,
      int taxableValuePaise,
      int cgstPaise,
      int sgstPaise,
      int igstPaise,
      int cessPaise,
      String batchNo,
      DateTime? expiryDate,
      String description});
}

/// @nodoc
class _$TxnLineCopyWithImpl<$Res, $Val extends TxnLine>
    implements $TxnLineCopyWith<$Res> {
  _$TxnLineCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TxnLine
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? itemId = null,
    Object? name = null,
    Object? hsn = null,
    Object? qty = null,
    Object? unit = null,
    Object? unitsPerBase = null,
    Object? pricePerUnitPaise = null,
    Object? priceIncludesTax = null,
    Object? discountPct = freezed,
    Object? discountPaise = null,
    Object? gstRateBp = null,
    Object? cessRateBp = null,
    Object? cessPerUnitPaise = null,
    Object? taxableValuePaise = null,
    Object? cgstPaise = null,
    Object? sgstPaise = null,
    Object? igstPaise = null,
    Object? cessPaise = null,
    Object? batchNo = null,
    Object? expiryDate = freezed,
    Object? description = null,
  }) {
    return _then(_value.copyWith(
      itemId: null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      hsn: null == hsn
          ? _value.hsn
          : hsn // ignore: cast_nullable_to_non_nullable
              as String,
      qty: null == qty
          ? _value.qty
          : qty // ignore: cast_nullable_to_non_nullable
              as num,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
      unitsPerBase: null == unitsPerBase
          ? _value.unitsPerBase
          : unitsPerBase // ignore: cast_nullable_to_non_nullable
              as num,
      pricePerUnitPaise: null == pricePerUnitPaise
          ? _value.pricePerUnitPaise
          : pricePerUnitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      priceIncludesTax: null == priceIncludesTax
          ? _value.priceIncludesTax
          : priceIncludesTax // ignore: cast_nullable_to_non_nullable
              as bool,
      discountPct: freezed == discountPct
          ? _value.discountPct
          : discountPct // ignore: cast_nullable_to_non_nullable
              as num?,
      discountPaise: null == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      gstRateBp: null == gstRateBp
          ? _value.gstRateBp
          : gstRateBp // ignore: cast_nullable_to_non_nullable
              as int,
      cessRateBp: null == cessRateBp
          ? _value.cessRateBp
          : cessRateBp // ignore: cast_nullable_to_non_nullable
              as int,
      cessPerUnitPaise: null == cessPerUnitPaise
          ? _value.cessPerUnitPaise
          : cessPerUnitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      taxableValuePaise: null == taxableValuePaise
          ? _value.taxableValuePaise
          : taxableValuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      cgstPaise: null == cgstPaise
          ? _value.cgstPaise
          : cgstPaise // ignore: cast_nullable_to_non_nullable
              as int,
      sgstPaise: null == sgstPaise
          ? _value.sgstPaise
          : sgstPaise // ignore: cast_nullable_to_non_nullable
              as int,
      igstPaise: null == igstPaise
          ? _value.igstPaise
          : igstPaise // ignore: cast_nullable_to_non_nullable
              as int,
      cessPaise: null == cessPaise
          ? _value.cessPaise
          : cessPaise // ignore: cast_nullable_to_non_nullable
              as int,
      batchNo: null == batchNo
          ? _value.batchNo
          : batchNo // ignore: cast_nullable_to_non_nullable
              as String,
      expiryDate: freezed == expiryDate
          ? _value.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TxnLineImplCopyWith<$Res> implements $TxnLineCopyWith<$Res> {
  factory _$$TxnLineImplCopyWith(
          _$TxnLineImpl value, $Res Function(_$TxnLineImpl) then) =
      __$$TxnLineImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String itemId,
      String name,
      String hsn,
      num qty,
      String unit,
      num unitsPerBase,
      int pricePerUnitPaise,
      bool priceIncludesTax,
      num? discountPct,
      int discountPaise,
      int gstRateBp,
      int cessRateBp,
      int cessPerUnitPaise,
      int taxableValuePaise,
      int cgstPaise,
      int sgstPaise,
      int igstPaise,
      int cessPaise,
      String batchNo,
      DateTime? expiryDate,
      String description});
}

/// @nodoc
class __$$TxnLineImplCopyWithImpl<$Res>
    extends _$TxnLineCopyWithImpl<$Res, _$TxnLineImpl>
    implements _$$TxnLineImplCopyWith<$Res> {
  __$$TxnLineImplCopyWithImpl(
      _$TxnLineImpl _value, $Res Function(_$TxnLineImpl) _then)
      : super(_value, _then);

  /// Create a copy of TxnLine
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? itemId = null,
    Object? name = null,
    Object? hsn = null,
    Object? qty = null,
    Object? unit = null,
    Object? unitsPerBase = null,
    Object? pricePerUnitPaise = null,
    Object? priceIncludesTax = null,
    Object? discountPct = freezed,
    Object? discountPaise = null,
    Object? gstRateBp = null,
    Object? cessRateBp = null,
    Object? cessPerUnitPaise = null,
    Object? taxableValuePaise = null,
    Object? cgstPaise = null,
    Object? sgstPaise = null,
    Object? igstPaise = null,
    Object? cessPaise = null,
    Object? batchNo = null,
    Object? expiryDate = freezed,
    Object? description = null,
  }) {
    return _then(_$TxnLineImpl(
      itemId: null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      hsn: null == hsn
          ? _value.hsn
          : hsn // ignore: cast_nullable_to_non_nullable
              as String,
      qty: null == qty
          ? _value.qty
          : qty // ignore: cast_nullable_to_non_nullable
              as num,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
      unitsPerBase: null == unitsPerBase
          ? _value.unitsPerBase
          : unitsPerBase // ignore: cast_nullable_to_non_nullable
              as num,
      pricePerUnitPaise: null == pricePerUnitPaise
          ? _value.pricePerUnitPaise
          : pricePerUnitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      priceIncludesTax: null == priceIncludesTax
          ? _value.priceIncludesTax
          : priceIncludesTax // ignore: cast_nullable_to_non_nullable
              as bool,
      discountPct: freezed == discountPct
          ? _value.discountPct
          : discountPct // ignore: cast_nullable_to_non_nullable
              as num?,
      discountPaise: null == discountPaise
          ? _value.discountPaise
          : discountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      gstRateBp: null == gstRateBp
          ? _value.gstRateBp
          : gstRateBp // ignore: cast_nullable_to_non_nullable
              as int,
      cessRateBp: null == cessRateBp
          ? _value.cessRateBp
          : cessRateBp // ignore: cast_nullable_to_non_nullable
              as int,
      cessPerUnitPaise: null == cessPerUnitPaise
          ? _value.cessPerUnitPaise
          : cessPerUnitPaise // ignore: cast_nullable_to_non_nullable
              as int,
      taxableValuePaise: null == taxableValuePaise
          ? _value.taxableValuePaise
          : taxableValuePaise // ignore: cast_nullable_to_non_nullable
              as int,
      cgstPaise: null == cgstPaise
          ? _value.cgstPaise
          : cgstPaise // ignore: cast_nullable_to_non_nullable
              as int,
      sgstPaise: null == sgstPaise
          ? _value.sgstPaise
          : sgstPaise // ignore: cast_nullable_to_non_nullable
              as int,
      igstPaise: null == igstPaise
          ? _value.igstPaise
          : igstPaise // ignore: cast_nullable_to_non_nullable
              as int,
      cessPaise: null == cessPaise
          ? _value.cessPaise
          : cessPaise // ignore: cast_nullable_to_non_nullable
              as int,
      batchNo: null == batchNo
          ? _value.batchNo
          : batchNo // ignore: cast_nullable_to_non_nullable
              as String,
      expiryDate: freezed == expiryDate
          ? _value.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$TxnLineImpl extends _TxnLine {
  const _$TxnLineImpl(
      {this.itemId = '',
      this.name = '',
      this.hsn = '',
      this.qty = 1,
      this.unit = 'PCS',
      this.unitsPerBase = 1,
      this.pricePerUnitPaise = 0,
      this.priceIncludesTax = false,
      this.discountPct,
      this.discountPaise = 0,
      this.gstRateBp = 0,
      this.cessRateBp = 0,
      this.cessPerUnitPaise = 0,
      this.taxableValuePaise = 0,
      this.cgstPaise = 0,
      this.sgstPaise = 0,
      this.igstPaise = 0,
      this.cessPaise = 0,
      this.batchNo = '',
      this.expiryDate,
      this.description = ''})
      : super._();

  @override
  @JsonKey()
  final String itemId;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String hsn;
  @override
  @JsonKey()
  final num qty;
  @override
  @JsonKey()
  final String unit;
  @override
  @JsonKey()
  final num unitsPerBase;
  @override
  @JsonKey()
  final int pricePerUnitPaise;
  @override
  @JsonKey()
  final bool priceIncludesTax;
  @override
  final num? discountPct;
  @override
  @JsonKey()
  final int discountPaise;
  @override
  @JsonKey()
  final int gstRateBp;
  @override
  @JsonKey()
  final int cessRateBp;
  @override
  @JsonKey()
  final int cessPerUnitPaise;
  @override
  @JsonKey()
  final int taxableValuePaise;
  @override
  @JsonKey()
  final int cgstPaise;
  @override
  @JsonKey()
  final int sgstPaise;
  @override
  @JsonKey()
  final int igstPaise;
  @override
  @JsonKey()
  final int cessPaise;
  @override
  @JsonKey()
  final String batchNo;
  @override
  final DateTime? expiryDate;
  @override
  @JsonKey()
  final String description;

  @override
  String toString() {
    return 'TxnLine(itemId: $itemId, name: $name, hsn: $hsn, qty: $qty, unit: $unit, unitsPerBase: $unitsPerBase, pricePerUnitPaise: $pricePerUnitPaise, priceIncludesTax: $priceIncludesTax, discountPct: $discountPct, discountPaise: $discountPaise, gstRateBp: $gstRateBp, cessRateBp: $cessRateBp, cessPerUnitPaise: $cessPerUnitPaise, taxableValuePaise: $taxableValuePaise, cgstPaise: $cgstPaise, sgstPaise: $sgstPaise, igstPaise: $igstPaise, cessPaise: $cessPaise, batchNo: $batchNo, expiryDate: $expiryDate, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TxnLineImpl &&
            (identical(other.itemId, itemId) || other.itemId == itemId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.hsn, hsn) || other.hsn == hsn) &&
            (identical(other.qty, qty) || other.qty == qty) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.unitsPerBase, unitsPerBase) ||
                other.unitsPerBase == unitsPerBase) &&
            (identical(other.pricePerUnitPaise, pricePerUnitPaise) ||
                other.pricePerUnitPaise == pricePerUnitPaise) &&
            (identical(other.priceIncludesTax, priceIncludesTax) ||
                other.priceIncludesTax == priceIncludesTax) &&
            (identical(other.discountPct, discountPct) ||
                other.discountPct == discountPct) &&
            (identical(other.discountPaise, discountPaise) ||
                other.discountPaise == discountPaise) &&
            (identical(other.gstRateBp, gstRateBp) ||
                other.gstRateBp == gstRateBp) &&
            (identical(other.cessRateBp, cessRateBp) ||
                other.cessRateBp == cessRateBp) &&
            (identical(other.cessPerUnitPaise, cessPerUnitPaise) ||
                other.cessPerUnitPaise == cessPerUnitPaise) &&
            (identical(other.taxableValuePaise, taxableValuePaise) ||
                other.taxableValuePaise == taxableValuePaise) &&
            (identical(other.cgstPaise, cgstPaise) ||
                other.cgstPaise == cgstPaise) &&
            (identical(other.sgstPaise, sgstPaise) ||
                other.sgstPaise == sgstPaise) &&
            (identical(other.igstPaise, igstPaise) ||
                other.igstPaise == igstPaise) &&
            (identical(other.cessPaise, cessPaise) ||
                other.cessPaise == cessPaise) &&
            (identical(other.batchNo, batchNo) || other.batchNo == batchNo) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        itemId,
        name,
        hsn,
        qty,
        unit,
        unitsPerBase,
        pricePerUnitPaise,
        priceIncludesTax,
        discountPct,
        discountPaise,
        gstRateBp,
        cessRateBp,
        cessPerUnitPaise,
        taxableValuePaise,
        cgstPaise,
        sgstPaise,
        igstPaise,
        cessPaise,
        batchNo,
        expiryDate,
        description
      ]);

  /// Create a copy of TxnLine
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TxnLineImplCopyWith<_$TxnLineImpl> get copyWith =>
      __$$TxnLineImplCopyWithImpl<_$TxnLineImpl>(this, _$identity);
}

abstract class _TxnLine extends TxnLine {
  const factory _TxnLine(
      {final String itemId,
      final String name,
      final String hsn,
      final num qty,
      final String unit,
      final num unitsPerBase,
      final int pricePerUnitPaise,
      final bool priceIncludesTax,
      final num? discountPct,
      final int discountPaise,
      final int gstRateBp,
      final int cessRateBp,
      final int cessPerUnitPaise,
      final int taxableValuePaise,
      final int cgstPaise,
      final int sgstPaise,
      final int igstPaise,
      final int cessPaise,
      final String batchNo,
      final DateTime? expiryDate,
      final String description}) = _$TxnLineImpl;
  const _TxnLine._() : super._();

  @override
  String get itemId;
  @override
  String get name;
  @override
  String get hsn;
  @override
  num get qty;
  @override
  String get unit;
  @override
  num get unitsPerBase;
  @override
  int get pricePerUnitPaise;
  @override
  bool get priceIncludesTax;
  @override
  num? get discountPct;
  @override
  int get discountPaise;
  @override
  int get gstRateBp;
  @override
  int get cessRateBp;
  @override
  int get cessPerUnitPaise;
  @override
  int get taxableValuePaise;
  @override
  int get cgstPaise;
  @override
  int get sgstPaise;
  @override
  int get igstPaise;
  @override
  int get cessPaise;
  @override
  String get batchNo;
  @override
  DateTime? get expiryDate;
  @override
  String get description;

  /// Create a copy of TxnLine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TxnLineImplCopyWith<_$TxnLineImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TxnAllocation {
  String get txnId => throw _privateConstructorUsedError;
  String get txnNumber => throw _privateConstructorUsedError;
  int get amountPaise => throw _privateConstructorUsedError;

  /// Create a copy of TxnAllocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TxnAllocationCopyWith<TxnAllocation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TxnAllocationCopyWith<$Res> {
  factory $TxnAllocationCopyWith(
          TxnAllocation value, $Res Function(TxnAllocation) then) =
      _$TxnAllocationCopyWithImpl<$Res, TxnAllocation>;
  @useResult
  $Res call({String txnId, String txnNumber, int amountPaise});
}

/// @nodoc
class _$TxnAllocationCopyWithImpl<$Res, $Val extends TxnAllocation>
    implements $TxnAllocationCopyWith<$Res> {
  _$TxnAllocationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TxnAllocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? txnId = null,
    Object? txnNumber = null,
    Object? amountPaise = null,
  }) {
    return _then(_value.copyWith(
      txnId: null == txnId
          ? _value.txnId
          : txnId // ignore: cast_nullable_to_non_nullable
              as String,
      txnNumber: null == txnNumber
          ? _value.txnNumber
          : txnNumber // ignore: cast_nullable_to_non_nullable
              as String,
      amountPaise: null == amountPaise
          ? _value.amountPaise
          : amountPaise // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TxnAllocationImplCopyWith<$Res>
    implements $TxnAllocationCopyWith<$Res> {
  factory _$$TxnAllocationImplCopyWith(
          _$TxnAllocationImpl value, $Res Function(_$TxnAllocationImpl) then) =
      __$$TxnAllocationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String txnId, String txnNumber, int amountPaise});
}

/// @nodoc
class __$$TxnAllocationImplCopyWithImpl<$Res>
    extends _$TxnAllocationCopyWithImpl<$Res, _$TxnAllocationImpl>
    implements _$$TxnAllocationImplCopyWith<$Res> {
  __$$TxnAllocationImplCopyWithImpl(
      _$TxnAllocationImpl _value, $Res Function(_$TxnAllocationImpl) _then)
      : super(_value, _then);

  /// Create a copy of TxnAllocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? txnId = null,
    Object? txnNumber = null,
    Object? amountPaise = null,
  }) {
    return _then(_$TxnAllocationImpl(
      txnId: null == txnId
          ? _value.txnId
          : txnId // ignore: cast_nullable_to_non_nullable
              as String,
      txnNumber: null == txnNumber
          ? _value.txnNumber
          : txnNumber // ignore: cast_nullable_to_non_nullable
              as String,
      amountPaise: null == amountPaise
          ? _value.amountPaise
          : amountPaise // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$TxnAllocationImpl extends _TxnAllocation {
  const _$TxnAllocationImpl(
      {required this.txnId, this.txnNumber = '', this.amountPaise = 0})
      : super._();

  @override
  final String txnId;
  @override
  @JsonKey()
  final String txnNumber;
  @override
  @JsonKey()
  final int amountPaise;

  @override
  String toString() {
    return 'TxnAllocation(txnId: $txnId, txnNumber: $txnNumber, amountPaise: $amountPaise)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TxnAllocationImpl &&
            (identical(other.txnId, txnId) || other.txnId == txnId) &&
            (identical(other.txnNumber, txnNumber) ||
                other.txnNumber == txnNumber) &&
            (identical(other.amountPaise, amountPaise) ||
                other.amountPaise == amountPaise));
  }

  @override
  int get hashCode => Object.hash(runtimeType, txnId, txnNumber, amountPaise);

  /// Create a copy of TxnAllocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TxnAllocationImplCopyWith<_$TxnAllocationImpl> get copyWith =>
      __$$TxnAllocationImplCopyWithImpl<_$TxnAllocationImpl>(this, _$identity);
}

abstract class _TxnAllocation extends TxnAllocation {
  const factory _TxnAllocation(
      {required final String txnId,
      final String txnNumber,
      final int amountPaise}) = _$TxnAllocationImpl;
  const _TxnAllocation._() : super._();

  @override
  String get txnId;
  @override
  String get txnNumber;
  @override
  int get amountPaise;

  /// Create a copy of TxnAllocation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TxnAllocationImplCopyWith<_$TxnAllocationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Txn {
  String get id => throw _privateConstructorUsedError;
  TxnType get type => throw _privateConstructorUsedError;
  String get number => throw _privateConstructorUsedError;
  String get numberPrefix => throw _privateConstructorUsedError;
  String get fy => throw _privateConstructorUsedError;
  bool get numberProvisional => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  String get partyId => throw _privateConstructorUsedError;
  PartySnapshot get partySnapshot => throw _privateConstructorUsedError;
  String get placeOfSupply => throw _privateConstructorUsedError;
  bool get isInterState => throw _privateConstructorUsedError;
  bool get reverseCharge => throw _privateConstructorUsedError;
  List<TxnLine> get lines => throw _privateConstructorUsedError;
  List<TaxSummaryRow> get taxSummary => throw _privateConstructorUsedError;
  int get subtotalPaise => throw _privateConstructorUsedError;
  int get itemDiscountPaise => throw _privateConstructorUsedError;
  num? get billDiscountPct => throw _privateConstructorUsedError;
  int get billDiscountPaise => throw _privateConstructorUsedError;
  int get taxableTotalPaise => throw _privateConstructorUsedError;
  int get taxTotalPaise => throw _privateConstructorUsedError;
  int get roundOffPaise => throw _privateConstructorUsedError;
  int get grandTotalPaise =>
      throw _privateConstructorUsedError; // settlement (sale/purchase/CN/DN)
  int get amountSettledPaise =>
      throw _privateConstructorUsedError; // Portion of amountSettled collected at creation time (cash sale);
// the rest arrives via payment allocations.
  int get receivedNowPaise => throw _privateConstructorUsedError;
  String get status =>
      throw _privateConstructorUsedError; // unpaid|partial|paid|open|closed
// payment fields
  String get accountId => throw _privateConstructorUsedError;
  PaymentMode? get mode => throw _privateConstructorUsedError;
  String get refNumber => throw _privateConstructorUsedError;
  String get chequeNo => throw _privateConstructorUsedError;
  DateTime? get chequeDate => throw _privateConstructorUsedError;
  ChequeStatus? get chequeStatus => throw _privateConstructorUsedError;
  DateTime? get chequeDepositDate => throw _privateConstructorUsedError;
  List<TxnAllocation> get allocations => throw _privateConstructorUsedError;
  int get discountGivenPaise =>
      throw _privateConstructorUsedError; // expense fields
  String get expenseCategoryId => throw _privateConstructorUsedError;
  String get expenseCategoryName =>
      throw _privateConstructorUsedError; // transfer fields
  String get fromAccountId => throw _privateConstructorUsedError;
  String get toAccountId => throw _privateConstructorUsedError; // linkage
  String get sourceTxnId => throw _privateConstructorUsedError;
  String get sourceTxnType => throw _privateConstructorUsedError;
  String get convertedToTxnId =>
      throw _privateConstructorUsedError; // e-way / transport
  String get ewayBillNo => throw _privateConstructorUsedError;
  String get vehicleNo => throw _privateConstructorUsedError;
  String get transporterName => throw _privateConstructorUsedError; // misc
  String get description => throw _privateConstructorUsedError;
  String get poNumber => throw _privateConstructorUsedError;
  DateTime? get poDate => throw _privateConstructorUsedError;
  num get loyaltyPointsEarned => throw _privateConstructorUsedError;
  num get loyaltyPointsRedeemed => throw _privateConstructorUsedError;
  String get createdBy => throw _privateConstructorUsedError;
  bool get isDeleted => throw _privateConstructorUsedError;

  /// Create a copy of Txn
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TxnCopyWith<Txn> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TxnCopyWith<$Res> {
  factory $TxnCopyWith(Txn value, $Res Function(Txn) then) =
      _$TxnCopyWithImpl<$Res, Txn>;
  @useResult
  $Res call(
      {String id,
      TxnType type,
      String number,
      String numberPrefix,
      String fy,
      bool numberProvisional,
      DateTime date,
      DateTime? dueDate,
      String partyId,
      PartySnapshot partySnapshot,
      String placeOfSupply,
      bool isInterState,
      bool reverseCharge,
      List<TxnLine> lines,
      List<TaxSummaryRow> taxSummary,
      int subtotalPaise,
      int itemDiscountPaise,
      num? billDiscountPct,
      int billDiscountPaise,
      int taxableTotalPaise,
      int taxTotalPaise,
      int roundOffPaise,
      int grandTotalPaise,
      int amountSettledPaise,
      int receivedNowPaise,
      String status,
      String accountId,
      PaymentMode? mode,
      String refNumber,
      String chequeNo,
      DateTime? chequeDate,
      ChequeStatus? chequeStatus,
      DateTime? chequeDepositDate,
      List<TxnAllocation> allocations,
      int discountGivenPaise,
      String expenseCategoryId,
      String expenseCategoryName,
      String fromAccountId,
      String toAccountId,
      String sourceTxnId,
      String sourceTxnType,
      String convertedToTxnId,
      String ewayBillNo,
      String vehicleNo,
      String transporterName,
      String description,
      String poNumber,
      DateTime? poDate,
      num loyaltyPointsEarned,
      num loyaltyPointsRedeemed,
      String createdBy,
      bool isDeleted});

  $PartySnapshotCopyWith<$Res> get partySnapshot;
}

/// @nodoc
class _$TxnCopyWithImpl<$Res, $Val extends Txn> implements $TxnCopyWith<$Res> {
  _$TxnCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Txn
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? number = null,
    Object? numberPrefix = null,
    Object? fy = null,
    Object? numberProvisional = null,
    Object? date = null,
    Object? dueDate = freezed,
    Object? partyId = null,
    Object? partySnapshot = null,
    Object? placeOfSupply = null,
    Object? isInterState = null,
    Object? reverseCharge = null,
    Object? lines = null,
    Object? taxSummary = null,
    Object? subtotalPaise = null,
    Object? itemDiscountPaise = null,
    Object? billDiscountPct = freezed,
    Object? billDiscountPaise = null,
    Object? taxableTotalPaise = null,
    Object? taxTotalPaise = null,
    Object? roundOffPaise = null,
    Object? grandTotalPaise = null,
    Object? amountSettledPaise = null,
    Object? receivedNowPaise = null,
    Object? status = null,
    Object? accountId = null,
    Object? mode = freezed,
    Object? refNumber = null,
    Object? chequeNo = null,
    Object? chequeDate = freezed,
    Object? chequeStatus = freezed,
    Object? chequeDepositDate = freezed,
    Object? allocations = null,
    Object? discountGivenPaise = null,
    Object? expenseCategoryId = null,
    Object? expenseCategoryName = null,
    Object? fromAccountId = null,
    Object? toAccountId = null,
    Object? sourceTxnId = null,
    Object? sourceTxnType = null,
    Object? convertedToTxnId = null,
    Object? ewayBillNo = null,
    Object? vehicleNo = null,
    Object? transporterName = null,
    Object? description = null,
    Object? poNumber = null,
    Object? poDate = freezed,
    Object? loyaltyPointsEarned = null,
    Object? loyaltyPointsRedeemed = null,
    Object? createdBy = null,
    Object? isDeleted = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as TxnType,
      number: null == number
          ? _value.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      numberPrefix: null == numberPrefix
          ? _value.numberPrefix
          : numberPrefix // ignore: cast_nullable_to_non_nullable
              as String,
      fy: null == fy
          ? _value.fy
          : fy // ignore: cast_nullable_to_non_nullable
              as String,
      numberProvisional: null == numberProvisional
          ? _value.numberProvisional
          : numberProvisional // ignore: cast_nullable_to_non_nullable
              as bool,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dueDate: freezed == dueDate
          ? _value.dueDate
          : dueDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      partyId: null == partyId
          ? _value.partyId
          : partyId // ignore: cast_nullable_to_non_nullable
              as String,
      partySnapshot: null == partySnapshot
          ? _value.partySnapshot
          : partySnapshot // ignore: cast_nullable_to_non_nullable
              as PartySnapshot,
      placeOfSupply: null == placeOfSupply
          ? _value.placeOfSupply
          : placeOfSupply // ignore: cast_nullable_to_non_nullable
              as String,
      isInterState: null == isInterState
          ? _value.isInterState
          : isInterState // ignore: cast_nullable_to_non_nullable
              as bool,
      reverseCharge: null == reverseCharge
          ? _value.reverseCharge
          : reverseCharge // ignore: cast_nullable_to_non_nullable
              as bool,
      lines: null == lines
          ? _value.lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<TxnLine>,
      taxSummary: null == taxSummary
          ? _value.taxSummary
          : taxSummary // ignore: cast_nullable_to_non_nullable
              as List<TaxSummaryRow>,
      subtotalPaise: null == subtotalPaise
          ? _value.subtotalPaise
          : subtotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      itemDiscountPaise: null == itemDiscountPaise
          ? _value.itemDiscountPaise
          : itemDiscountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      billDiscountPct: freezed == billDiscountPct
          ? _value.billDiscountPct
          : billDiscountPct // ignore: cast_nullable_to_non_nullable
              as num?,
      billDiscountPaise: null == billDiscountPaise
          ? _value.billDiscountPaise
          : billDiscountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      taxableTotalPaise: null == taxableTotalPaise
          ? _value.taxableTotalPaise
          : taxableTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      taxTotalPaise: null == taxTotalPaise
          ? _value.taxTotalPaise
          : taxTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      roundOffPaise: null == roundOffPaise
          ? _value.roundOffPaise
          : roundOffPaise // ignore: cast_nullable_to_non_nullable
              as int,
      grandTotalPaise: null == grandTotalPaise
          ? _value.grandTotalPaise
          : grandTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      amountSettledPaise: null == amountSettledPaise
          ? _value.amountSettledPaise
          : amountSettledPaise // ignore: cast_nullable_to_non_nullable
              as int,
      receivedNowPaise: null == receivedNowPaise
          ? _value.receivedNowPaise
          : receivedNowPaise // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      mode: freezed == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as PaymentMode?,
      refNumber: null == refNumber
          ? _value.refNumber
          : refNumber // ignore: cast_nullable_to_non_nullable
              as String,
      chequeNo: null == chequeNo
          ? _value.chequeNo
          : chequeNo // ignore: cast_nullable_to_non_nullable
              as String,
      chequeDate: freezed == chequeDate
          ? _value.chequeDate
          : chequeDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      chequeStatus: freezed == chequeStatus
          ? _value.chequeStatus
          : chequeStatus // ignore: cast_nullable_to_non_nullable
              as ChequeStatus?,
      chequeDepositDate: freezed == chequeDepositDate
          ? _value.chequeDepositDate
          : chequeDepositDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      allocations: null == allocations
          ? _value.allocations
          : allocations // ignore: cast_nullable_to_non_nullable
              as List<TxnAllocation>,
      discountGivenPaise: null == discountGivenPaise
          ? _value.discountGivenPaise
          : discountGivenPaise // ignore: cast_nullable_to_non_nullable
              as int,
      expenseCategoryId: null == expenseCategoryId
          ? _value.expenseCategoryId
          : expenseCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      expenseCategoryName: null == expenseCategoryName
          ? _value.expenseCategoryName
          : expenseCategoryName // ignore: cast_nullable_to_non_nullable
              as String,
      fromAccountId: null == fromAccountId
          ? _value.fromAccountId
          : fromAccountId // ignore: cast_nullable_to_non_nullable
              as String,
      toAccountId: null == toAccountId
          ? _value.toAccountId
          : toAccountId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceTxnId: null == sourceTxnId
          ? _value.sourceTxnId
          : sourceTxnId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceTxnType: null == sourceTxnType
          ? _value.sourceTxnType
          : sourceTxnType // ignore: cast_nullable_to_non_nullable
              as String,
      convertedToTxnId: null == convertedToTxnId
          ? _value.convertedToTxnId
          : convertedToTxnId // ignore: cast_nullable_to_non_nullable
              as String,
      ewayBillNo: null == ewayBillNo
          ? _value.ewayBillNo
          : ewayBillNo // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleNo: null == vehicleNo
          ? _value.vehicleNo
          : vehicleNo // ignore: cast_nullable_to_non_nullable
              as String,
      transporterName: null == transporterName
          ? _value.transporterName
          : transporterName // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      poNumber: null == poNumber
          ? _value.poNumber
          : poNumber // ignore: cast_nullable_to_non_nullable
              as String,
      poDate: freezed == poDate
          ? _value.poDate
          : poDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      loyaltyPointsEarned: null == loyaltyPointsEarned
          ? _value.loyaltyPointsEarned
          : loyaltyPointsEarned // ignore: cast_nullable_to_non_nullable
              as num,
      loyaltyPointsRedeemed: null == loyaltyPointsRedeemed
          ? _value.loyaltyPointsRedeemed
          : loyaltyPointsRedeemed // ignore: cast_nullable_to_non_nullable
              as num,
      createdBy: null == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }

  /// Create a copy of Txn
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PartySnapshotCopyWith<$Res> get partySnapshot {
    return $PartySnapshotCopyWith<$Res>(_value.partySnapshot, (value) {
      return _then(_value.copyWith(partySnapshot: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TxnImplCopyWith<$Res> implements $TxnCopyWith<$Res> {
  factory _$$TxnImplCopyWith(_$TxnImpl value, $Res Function(_$TxnImpl) then) =
      __$$TxnImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      TxnType type,
      String number,
      String numberPrefix,
      String fy,
      bool numberProvisional,
      DateTime date,
      DateTime? dueDate,
      String partyId,
      PartySnapshot partySnapshot,
      String placeOfSupply,
      bool isInterState,
      bool reverseCharge,
      List<TxnLine> lines,
      List<TaxSummaryRow> taxSummary,
      int subtotalPaise,
      int itemDiscountPaise,
      num? billDiscountPct,
      int billDiscountPaise,
      int taxableTotalPaise,
      int taxTotalPaise,
      int roundOffPaise,
      int grandTotalPaise,
      int amountSettledPaise,
      int receivedNowPaise,
      String status,
      String accountId,
      PaymentMode? mode,
      String refNumber,
      String chequeNo,
      DateTime? chequeDate,
      ChequeStatus? chequeStatus,
      DateTime? chequeDepositDate,
      List<TxnAllocation> allocations,
      int discountGivenPaise,
      String expenseCategoryId,
      String expenseCategoryName,
      String fromAccountId,
      String toAccountId,
      String sourceTxnId,
      String sourceTxnType,
      String convertedToTxnId,
      String ewayBillNo,
      String vehicleNo,
      String transporterName,
      String description,
      String poNumber,
      DateTime? poDate,
      num loyaltyPointsEarned,
      num loyaltyPointsRedeemed,
      String createdBy,
      bool isDeleted});

  @override
  $PartySnapshotCopyWith<$Res> get partySnapshot;
}

/// @nodoc
class __$$TxnImplCopyWithImpl<$Res> extends _$TxnCopyWithImpl<$Res, _$TxnImpl>
    implements _$$TxnImplCopyWith<$Res> {
  __$$TxnImplCopyWithImpl(_$TxnImpl _value, $Res Function(_$TxnImpl) _then)
      : super(_value, _then);

  /// Create a copy of Txn
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? number = null,
    Object? numberPrefix = null,
    Object? fy = null,
    Object? numberProvisional = null,
    Object? date = null,
    Object? dueDate = freezed,
    Object? partyId = null,
    Object? partySnapshot = null,
    Object? placeOfSupply = null,
    Object? isInterState = null,
    Object? reverseCharge = null,
    Object? lines = null,
    Object? taxSummary = null,
    Object? subtotalPaise = null,
    Object? itemDiscountPaise = null,
    Object? billDiscountPct = freezed,
    Object? billDiscountPaise = null,
    Object? taxableTotalPaise = null,
    Object? taxTotalPaise = null,
    Object? roundOffPaise = null,
    Object? grandTotalPaise = null,
    Object? amountSettledPaise = null,
    Object? receivedNowPaise = null,
    Object? status = null,
    Object? accountId = null,
    Object? mode = freezed,
    Object? refNumber = null,
    Object? chequeNo = null,
    Object? chequeDate = freezed,
    Object? chequeStatus = freezed,
    Object? chequeDepositDate = freezed,
    Object? allocations = null,
    Object? discountGivenPaise = null,
    Object? expenseCategoryId = null,
    Object? expenseCategoryName = null,
    Object? fromAccountId = null,
    Object? toAccountId = null,
    Object? sourceTxnId = null,
    Object? sourceTxnType = null,
    Object? convertedToTxnId = null,
    Object? ewayBillNo = null,
    Object? vehicleNo = null,
    Object? transporterName = null,
    Object? description = null,
    Object? poNumber = null,
    Object? poDate = freezed,
    Object? loyaltyPointsEarned = null,
    Object? loyaltyPointsRedeemed = null,
    Object? createdBy = null,
    Object? isDeleted = null,
  }) {
    return _then(_$TxnImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as TxnType,
      number: null == number
          ? _value.number
          : number // ignore: cast_nullable_to_non_nullable
              as String,
      numberPrefix: null == numberPrefix
          ? _value.numberPrefix
          : numberPrefix // ignore: cast_nullable_to_non_nullable
              as String,
      fy: null == fy
          ? _value.fy
          : fy // ignore: cast_nullable_to_non_nullable
              as String,
      numberProvisional: null == numberProvisional
          ? _value.numberProvisional
          : numberProvisional // ignore: cast_nullable_to_non_nullable
              as bool,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dueDate: freezed == dueDate
          ? _value.dueDate
          : dueDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      partyId: null == partyId
          ? _value.partyId
          : partyId // ignore: cast_nullable_to_non_nullable
              as String,
      partySnapshot: null == partySnapshot
          ? _value.partySnapshot
          : partySnapshot // ignore: cast_nullable_to_non_nullable
              as PartySnapshot,
      placeOfSupply: null == placeOfSupply
          ? _value.placeOfSupply
          : placeOfSupply // ignore: cast_nullable_to_non_nullable
              as String,
      isInterState: null == isInterState
          ? _value.isInterState
          : isInterState // ignore: cast_nullable_to_non_nullable
              as bool,
      reverseCharge: null == reverseCharge
          ? _value.reverseCharge
          : reverseCharge // ignore: cast_nullable_to_non_nullable
              as bool,
      lines: null == lines
          ? _value._lines
          : lines // ignore: cast_nullable_to_non_nullable
              as List<TxnLine>,
      taxSummary: null == taxSummary
          ? _value._taxSummary
          : taxSummary // ignore: cast_nullable_to_non_nullable
              as List<TaxSummaryRow>,
      subtotalPaise: null == subtotalPaise
          ? _value.subtotalPaise
          : subtotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      itemDiscountPaise: null == itemDiscountPaise
          ? _value.itemDiscountPaise
          : itemDiscountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      billDiscountPct: freezed == billDiscountPct
          ? _value.billDiscountPct
          : billDiscountPct // ignore: cast_nullable_to_non_nullable
              as num?,
      billDiscountPaise: null == billDiscountPaise
          ? _value.billDiscountPaise
          : billDiscountPaise // ignore: cast_nullable_to_non_nullable
              as int,
      taxableTotalPaise: null == taxableTotalPaise
          ? _value.taxableTotalPaise
          : taxableTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      taxTotalPaise: null == taxTotalPaise
          ? _value.taxTotalPaise
          : taxTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      roundOffPaise: null == roundOffPaise
          ? _value.roundOffPaise
          : roundOffPaise // ignore: cast_nullable_to_non_nullable
              as int,
      grandTotalPaise: null == grandTotalPaise
          ? _value.grandTotalPaise
          : grandTotalPaise // ignore: cast_nullable_to_non_nullable
              as int,
      amountSettledPaise: null == amountSettledPaise
          ? _value.amountSettledPaise
          : amountSettledPaise // ignore: cast_nullable_to_non_nullable
              as int,
      receivedNowPaise: null == receivedNowPaise
          ? _value.receivedNowPaise
          : receivedNowPaise // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      mode: freezed == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as PaymentMode?,
      refNumber: null == refNumber
          ? _value.refNumber
          : refNumber // ignore: cast_nullable_to_non_nullable
              as String,
      chequeNo: null == chequeNo
          ? _value.chequeNo
          : chequeNo // ignore: cast_nullable_to_non_nullable
              as String,
      chequeDate: freezed == chequeDate
          ? _value.chequeDate
          : chequeDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      chequeStatus: freezed == chequeStatus
          ? _value.chequeStatus
          : chequeStatus // ignore: cast_nullable_to_non_nullable
              as ChequeStatus?,
      chequeDepositDate: freezed == chequeDepositDate
          ? _value.chequeDepositDate
          : chequeDepositDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      allocations: null == allocations
          ? _value._allocations
          : allocations // ignore: cast_nullable_to_non_nullable
              as List<TxnAllocation>,
      discountGivenPaise: null == discountGivenPaise
          ? _value.discountGivenPaise
          : discountGivenPaise // ignore: cast_nullable_to_non_nullable
              as int,
      expenseCategoryId: null == expenseCategoryId
          ? _value.expenseCategoryId
          : expenseCategoryId // ignore: cast_nullable_to_non_nullable
              as String,
      expenseCategoryName: null == expenseCategoryName
          ? _value.expenseCategoryName
          : expenseCategoryName // ignore: cast_nullable_to_non_nullable
              as String,
      fromAccountId: null == fromAccountId
          ? _value.fromAccountId
          : fromAccountId // ignore: cast_nullable_to_non_nullable
              as String,
      toAccountId: null == toAccountId
          ? _value.toAccountId
          : toAccountId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceTxnId: null == sourceTxnId
          ? _value.sourceTxnId
          : sourceTxnId // ignore: cast_nullable_to_non_nullable
              as String,
      sourceTxnType: null == sourceTxnType
          ? _value.sourceTxnType
          : sourceTxnType // ignore: cast_nullable_to_non_nullable
              as String,
      convertedToTxnId: null == convertedToTxnId
          ? _value.convertedToTxnId
          : convertedToTxnId // ignore: cast_nullable_to_non_nullable
              as String,
      ewayBillNo: null == ewayBillNo
          ? _value.ewayBillNo
          : ewayBillNo // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleNo: null == vehicleNo
          ? _value.vehicleNo
          : vehicleNo // ignore: cast_nullable_to_non_nullable
              as String,
      transporterName: null == transporterName
          ? _value.transporterName
          : transporterName // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      poNumber: null == poNumber
          ? _value.poNumber
          : poNumber // ignore: cast_nullable_to_non_nullable
              as String,
      poDate: freezed == poDate
          ? _value.poDate
          : poDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      loyaltyPointsEarned: null == loyaltyPointsEarned
          ? _value.loyaltyPointsEarned
          : loyaltyPointsEarned // ignore: cast_nullable_to_non_nullable
              as num,
      loyaltyPointsRedeemed: null == loyaltyPointsRedeemed
          ? _value.loyaltyPointsRedeemed
          : loyaltyPointsRedeemed // ignore: cast_nullable_to_non_nullable
              as num,
      createdBy: null == createdBy
          ? _value.createdBy
          : createdBy // ignore: cast_nullable_to_non_nullable
              as String,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$TxnImpl extends _Txn {
  const _$TxnImpl(
      {required this.id,
      required this.type,
      this.number = '',
      this.numberPrefix = '',
      this.fy = '',
      this.numberProvisional = false,
      required this.date,
      this.dueDate,
      this.partyId = '',
      this.partySnapshot = const PartySnapshot(),
      this.placeOfSupply = '',
      this.isInterState = false,
      this.reverseCharge = false,
      final List<TxnLine> lines = const [],
      final List<TaxSummaryRow> taxSummary = const [],
      this.subtotalPaise = 0,
      this.itemDiscountPaise = 0,
      this.billDiscountPct,
      this.billDiscountPaise = 0,
      this.taxableTotalPaise = 0,
      this.taxTotalPaise = 0,
      this.roundOffPaise = 0,
      this.grandTotalPaise = 0,
      this.amountSettledPaise = 0,
      this.receivedNowPaise = 0,
      this.status = 'unpaid',
      this.accountId = '',
      this.mode,
      this.refNumber = '',
      this.chequeNo = '',
      this.chequeDate,
      this.chequeStatus,
      this.chequeDepositDate,
      final List<TxnAllocation> allocations = const [],
      this.discountGivenPaise = 0,
      this.expenseCategoryId = '',
      this.expenseCategoryName = '',
      this.fromAccountId = '',
      this.toAccountId = '',
      this.sourceTxnId = '',
      this.sourceTxnType = '',
      this.convertedToTxnId = '',
      this.ewayBillNo = '',
      this.vehicleNo = '',
      this.transporterName = '',
      this.description = '',
      this.poNumber = '',
      this.poDate,
      this.loyaltyPointsEarned = 0,
      this.loyaltyPointsRedeemed = 0,
      this.createdBy = '',
      this.isDeleted = false})
      : _lines = lines,
        _taxSummary = taxSummary,
        _allocations = allocations,
        super._();

  @override
  final String id;
  @override
  final TxnType type;
  @override
  @JsonKey()
  final String number;
  @override
  @JsonKey()
  final String numberPrefix;
  @override
  @JsonKey()
  final String fy;
  @override
  @JsonKey()
  final bool numberProvisional;
  @override
  final DateTime date;
  @override
  final DateTime? dueDate;
  @override
  @JsonKey()
  final String partyId;
  @override
  @JsonKey()
  final PartySnapshot partySnapshot;
  @override
  @JsonKey()
  final String placeOfSupply;
  @override
  @JsonKey()
  final bool isInterState;
  @override
  @JsonKey()
  final bool reverseCharge;
  final List<TxnLine> _lines;
  @override
  @JsonKey()
  List<TxnLine> get lines {
    if (_lines is EqualUnmodifiableListView) return _lines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lines);
  }

  final List<TaxSummaryRow> _taxSummary;
  @override
  @JsonKey()
  List<TaxSummaryRow> get taxSummary {
    if (_taxSummary is EqualUnmodifiableListView) return _taxSummary;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_taxSummary);
  }

  @override
  @JsonKey()
  final int subtotalPaise;
  @override
  @JsonKey()
  final int itemDiscountPaise;
  @override
  final num? billDiscountPct;
  @override
  @JsonKey()
  final int billDiscountPaise;
  @override
  @JsonKey()
  final int taxableTotalPaise;
  @override
  @JsonKey()
  final int taxTotalPaise;
  @override
  @JsonKey()
  final int roundOffPaise;
  @override
  @JsonKey()
  final int grandTotalPaise;
// settlement (sale/purchase/CN/DN)
  @override
  @JsonKey()
  final int amountSettledPaise;
// Portion of amountSettled collected at creation time (cash sale);
// the rest arrives via payment allocations.
  @override
  @JsonKey()
  final int receivedNowPaise;
  @override
  @JsonKey()
  final String status;
// unpaid|partial|paid|open|closed
// payment fields
  @override
  @JsonKey()
  final String accountId;
  @override
  final PaymentMode? mode;
  @override
  @JsonKey()
  final String refNumber;
  @override
  @JsonKey()
  final String chequeNo;
  @override
  final DateTime? chequeDate;
  @override
  final ChequeStatus? chequeStatus;
  @override
  final DateTime? chequeDepositDate;
  final List<TxnAllocation> _allocations;
  @override
  @JsonKey()
  List<TxnAllocation> get allocations {
    if (_allocations is EqualUnmodifiableListView) return _allocations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allocations);
  }

  @override
  @JsonKey()
  final int discountGivenPaise;
// expense fields
  @override
  @JsonKey()
  final String expenseCategoryId;
  @override
  @JsonKey()
  final String expenseCategoryName;
// transfer fields
  @override
  @JsonKey()
  final String fromAccountId;
  @override
  @JsonKey()
  final String toAccountId;
// linkage
  @override
  @JsonKey()
  final String sourceTxnId;
  @override
  @JsonKey()
  final String sourceTxnType;
  @override
  @JsonKey()
  final String convertedToTxnId;
// e-way / transport
  @override
  @JsonKey()
  final String ewayBillNo;
  @override
  @JsonKey()
  final String vehicleNo;
  @override
  @JsonKey()
  final String transporterName;
// misc
  @override
  @JsonKey()
  final String description;
  @override
  @JsonKey()
  final String poNumber;
  @override
  final DateTime? poDate;
  @override
  @JsonKey()
  final num loyaltyPointsEarned;
  @override
  @JsonKey()
  final num loyaltyPointsRedeemed;
  @override
  @JsonKey()
  final String createdBy;
  @override
  @JsonKey()
  final bool isDeleted;

  @override
  String toString() {
    return 'Txn(id: $id, type: $type, number: $number, numberPrefix: $numberPrefix, fy: $fy, numberProvisional: $numberProvisional, date: $date, dueDate: $dueDate, partyId: $partyId, partySnapshot: $partySnapshot, placeOfSupply: $placeOfSupply, isInterState: $isInterState, reverseCharge: $reverseCharge, lines: $lines, taxSummary: $taxSummary, subtotalPaise: $subtotalPaise, itemDiscountPaise: $itemDiscountPaise, billDiscountPct: $billDiscountPct, billDiscountPaise: $billDiscountPaise, taxableTotalPaise: $taxableTotalPaise, taxTotalPaise: $taxTotalPaise, roundOffPaise: $roundOffPaise, grandTotalPaise: $grandTotalPaise, amountSettledPaise: $amountSettledPaise, receivedNowPaise: $receivedNowPaise, status: $status, accountId: $accountId, mode: $mode, refNumber: $refNumber, chequeNo: $chequeNo, chequeDate: $chequeDate, chequeStatus: $chequeStatus, chequeDepositDate: $chequeDepositDate, allocations: $allocations, discountGivenPaise: $discountGivenPaise, expenseCategoryId: $expenseCategoryId, expenseCategoryName: $expenseCategoryName, fromAccountId: $fromAccountId, toAccountId: $toAccountId, sourceTxnId: $sourceTxnId, sourceTxnType: $sourceTxnType, convertedToTxnId: $convertedToTxnId, ewayBillNo: $ewayBillNo, vehicleNo: $vehicleNo, transporterName: $transporterName, description: $description, poNumber: $poNumber, poDate: $poDate, loyaltyPointsEarned: $loyaltyPointsEarned, loyaltyPointsRedeemed: $loyaltyPointsRedeemed, createdBy: $createdBy, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TxnImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.numberPrefix, numberPrefix) ||
                other.numberPrefix == numberPrefix) &&
            (identical(other.fy, fy) || other.fy == fy) &&
            (identical(other.numberProvisional, numberProvisional) ||
                other.numberProvisional == numberProvisional) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.partyId, partyId) || other.partyId == partyId) &&
            (identical(other.partySnapshot, partySnapshot) ||
                other.partySnapshot == partySnapshot) &&
            (identical(other.placeOfSupply, placeOfSupply) ||
                other.placeOfSupply == placeOfSupply) &&
            (identical(other.isInterState, isInterState) ||
                other.isInterState == isInterState) &&
            (identical(other.reverseCharge, reverseCharge) ||
                other.reverseCharge == reverseCharge) &&
            const DeepCollectionEquality().equals(other._lines, _lines) &&
            const DeepCollectionEquality()
                .equals(other._taxSummary, _taxSummary) &&
            (identical(other.subtotalPaise, subtotalPaise) ||
                other.subtotalPaise == subtotalPaise) &&
            (identical(other.itemDiscountPaise, itemDiscountPaise) ||
                other.itemDiscountPaise == itemDiscountPaise) &&
            (identical(other.billDiscountPct, billDiscountPct) ||
                other.billDiscountPct == billDiscountPct) &&
            (identical(other.billDiscountPaise, billDiscountPaise) ||
                other.billDiscountPaise == billDiscountPaise) &&
            (identical(other.taxableTotalPaise, taxableTotalPaise) ||
                other.taxableTotalPaise == taxableTotalPaise) &&
            (identical(other.taxTotalPaise, taxTotalPaise) ||
                other.taxTotalPaise == taxTotalPaise) &&
            (identical(other.roundOffPaise, roundOffPaise) ||
                other.roundOffPaise == roundOffPaise) &&
            (identical(other.grandTotalPaise, grandTotalPaise) ||
                other.grandTotalPaise == grandTotalPaise) &&
            (identical(other.amountSettledPaise, amountSettledPaise) ||
                other.amountSettledPaise == amountSettledPaise) &&
            (identical(other.receivedNowPaise, receivedNowPaise) ||
                other.receivedNowPaise == receivedNowPaise) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.mode, mode) || other.mode == mode) &&
            (identical(other.refNumber, refNumber) ||
                other.refNumber == refNumber) &&
            (identical(other.chequeNo, chequeNo) ||
                other.chequeNo == chequeNo) &&
            (identical(other.chequeDate, chequeDate) ||
                other.chequeDate == chequeDate) &&
            (identical(other.chequeStatus, chequeStatus) ||
                other.chequeStatus == chequeStatus) &&
            (identical(other.chequeDepositDate, chequeDepositDate) ||
                other.chequeDepositDate == chequeDepositDate) &&
            const DeepCollectionEquality()
                .equals(other._allocations, _allocations) &&
            (identical(other.discountGivenPaise, discountGivenPaise) ||
                other.discountGivenPaise == discountGivenPaise) &&
            (identical(other.expenseCategoryId, expenseCategoryId) ||
                other.expenseCategoryId == expenseCategoryId) &&
            (identical(other.expenseCategoryName, expenseCategoryName) ||
                other.expenseCategoryName == expenseCategoryName) &&
            (identical(other.fromAccountId, fromAccountId) ||
                other.fromAccountId == fromAccountId) &&
            (identical(other.toAccountId, toAccountId) ||
                other.toAccountId == toAccountId) &&
            (identical(other.sourceTxnId, sourceTxnId) ||
                other.sourceTxnId == sourceTxnId) &&
            (identical(other.sourceTxnType, sourceTxnType) ||
                other.sourceTxnType == sourceTxnType) &&
            (identical(other.convertedToTxnId, convertedToTxnId) ||
                other.convertedToTxnId == convertedToTxnId) &&
            (identical(other.ewayBillNo, ewayBillNo) ||
                other.ewayBillNo == ewayBillNo) &&
            (identical(other.vehicleNo, vehicleNo) ||
                other.vehicleNo == vehicleNo) &&
            (identical(other.transporterName, transporterName) ||
                other.transporterName == transporterName) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.poNumber, poNumber) ||
                other.poNumber == poNumber) &&
            (identical(other.poDate, poDate) || other.poDate == poDate) &&
            (identical(other.loyaltyPointsEarned, loyaltyPointsEarned) ||
                other.loyaltyPointsEarned == loyaltyPointsEarned) &&
            (identical(other.loyaltyPointsRedeemed, loyaltyPointsRedeemed) ||
                other.loyaltyPointsRedeemed == loyaltyPointsRedeemed) &&
            (identical(other.createdBy, createdBy) ||
                other.createdBy == createdBy) &&
            (identical(other.isDeleted, isDeleted) ||
                other.isDeleted == isDeleted));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        type,
        number,
        numberPrefix,
        fy,
        numberProvisional,
        date,
        dueDate,
        partyId,
        partySnapshot,
        placeOfSupply,
        isInterState,
        reverseCharge,
        const DeepCollectionEquality().hash(_lines),
        const DeepCollectionEquality().hash(_taxSummary),
        subtotalPaise,
        itemDiscountPaise,
        billDiscountPct,
        billDiscountPaise,
        taxableTotalPaise,
        taxTotalPaise,
        roundOffPaise,
        grandTotalPaise,
        amountSettledPaise,
        receivedNowPaise,
        status,
        accountId,
        mode,
        refNumber,
        chequeNo,
        chequeDate,
        chequeStatus,
        chequeDepositDate,
        const DeepCollectionEquality().hash(_allocations),
        discountGivenPaise,
        expenseCategoryId,
        expenseCategoryName,
        fromAccountId,
        toAccountId,
        sourceTxnId,
        sourceTxnType,
        convertedToTxnId,
        ewayBillNo,
        vehicleNo,
        transporterName,
        description,
        poNumber,
        poDate,
        loyaltyPointsEarned,
        loyaltyPointsRedeemed,
        createdBy,
        isDeleted
      ]);

  /// Create a copy of Txn
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TxnImplCopyWith<_$TxnImpl> get copyWith =>
      __$$TxnImplCopyWithImpl<_$TxnImpl>(this, _$identity);
}

abstract class _Txn extends Txn {
  const factory _Txn(
      {required final String id,
      required final TxnType type,
      final String number,
      final String numberPrefix,
      final String fy,
      final bool numberProvisional,
      required final DateTime date,
      final DateTime? dueDate,
      final String partyId,
      final PartySnapshot partySnapshot,
      final String placeOfSupply,
      final bool isInterState,
      final bool reverseCharge,
      final List<TxnLine> lines,
      final List<TaxSummaryRow> taxSummary,
      final int subtotalPaise,
      final int itemDiscountPaise,
      final num? billDiscountPct,
      final int billDiscountPaise,
      final int taxableTotalPaise,
      final int taxTotalPaise,
      final int roundOffPaise,
      final int grandTotalPaise,
      final int amountSettledPaise,
      final int receivedNowPaise,
      final String status,
      final String accountId,
      final PaymentMode? mode,
      final String refNumber,
      final String chequeNo,
      final DateTime? chequeDate,
      final ChequeStatus? chequeStatus,
      final DateTime? chequeDepositDate,
      final List<TxnAllocation> allocations,
      final int discountGivenPaise,
      final String expenseCategoryId,
      final String expenseCategoryName,
      final String fromAccountId,
      final String toAccountId,
      final String sourceTxnId,
      final String sourceTxnType,
      final String convertedToTxnId,
      final String ewayBillNo,
      final String vehicleNo,
      final String transporterName,
      final String description,
      final String poNumber,
      final DateTime? poDate,
      final num loyaltyPointsEarned,
      final num loyaltyPointsRedeemed,
      final String createdBy,
      final bool isDeleted}) = _$TxnImpl;
  const _Txn._() : super._();

  @override
  String get id;
  @override
  TxnType get type;
  @override
  String get number;
  @override
  String get numberPrefix;
  @override
  String get fy;
  @override
  bool get numberProvisional;
  @override
  DateTime get date;
  @override
  DateTime? get dueDate;
  @override
  String get partyId;
  @override
  PartySnapshot get partySnapshot;
  @override
  String get placeOfSupply;
  @override
  bool get isInterState;
  @override
  bool get reverseCharge;
  @override
  List<TxnLine> get lines;
  @override
  List<TaxSummaryRow> get taxSummary;
  @override
  int get subtotalPaise;
  @override
  int get itemDiscountPaise;
  @override
  num? get billDiscountPct;
  @override
  int get billDiscountPaise;
  @override
  int get taxableTotalPaise;
  @override
  int get taxTotalPaise;
  @override
  int get roundOffPaise;
  @override
  int get grandTotalPaise; // settlement (sale/purchase/CN/DN)
  @override
  int get amountSettledPaise; // Portion of amountSettled collected at creation time (cash sale);
// the rest arrives via payment allocations.
  @override
  int get receivedNowPaise;
  @override
  String get status; // unpaid|partial|paid|open|closed
// payment fields
  @override
  String get accountId;
  @override
  PaymentMode? get mode;
  @override
  String get refNumber;
  @override
  String get chequeNo;
  @override
  DateTime? get chequeDate;
  @override
  ChequeStatus? get chequeStatus;
  @override
  DateTime? get chequeDepositDate;
  @override
  List<TxnAllocation> get allocations;
  @override
  int get discountGivenPaise; // expense fields
  @override
  String get expenseCategoryId;
  @override
  String get expenseCategoryName; // transfer fields
  @override
  String get fromAccountId;
  @override
  String get toAccountId; // linkage
  @override
  String get sourceTxnId;
  @override
  String get sourceTxnType;
  @override
  String get convertedToTxnId; // e-way / transport
  @override
  String get ewayBillNo;
  @override
  String get vehicleNo;
  @override
  String get transporterName; // misc
  @override
  String get description;
  @override
  String get poNumber;
  @override
  DateTime? get poDate;
  @override
  num get loyaltyPointsEarned;
  @override
  num get loyaltyPointsRedeemed;
  @override
  String get createdBy;
  @override
  bool get isDeleted;

  /// Create a copy of Txn
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TxnImplCopyWith<_$TxnImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

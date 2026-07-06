// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Item {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  ItemType get type => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError; // barcode / SKU
  String get hsn => throw _privateConstructorUsedError;
  String get categoryId => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  String get baseUnit => throw _privateConstructorUsedError;
  String get secondaryUnit => throw _privateConstructorUsedError;
  num get conversionRate =>
      throw _privateConstructorUsedError; // 1 secondary = N base
  int get salePricePaise => throw _privateConstructorUsedError;
  bool get salePriceIncludesTax => throw _privateConstructorUsedError;
  int get wholesalePricePaise => throw _privateConstructorUsedError;
  num get wholesaleMinQty => throw _privateConstructorUsedError;
  int get purchasePricePaise => throw _privateConstructorUsedError;
  bool get purchasePriceIncludesTax => throw _privateConstructorUsedError;
  int get gstRateBp => throw _privateConstructorUsedError;
  int get cessRateBp => throw _privateConstructorUsedError;
  int get cessPerUnitPaise => throw _privateConstructorUsedError;
  num get openingStock => throw _privateConstructorUsedError;
  int get openingStockRatePaise => throw _privateConstructorUsedError;
  DateTime? get openingStockAsOf => throw _privateConstructorUsedError;
  num get minStock => throw _privateConstructorUsedError;
  String get location => throw _privateConstructorUsedError;
  num get stockQty =>
      throw _privateConstructorUsedError; // denormalized, in baseUnit
  bool get batchTrackingEnabled => throw _privateConstructorUsedError;
  String get imageBase64 => throw _privateConstructorUsedError;
  bool get isDeleted => throw _privateConstructorUsedError;

  /// Create a copy of Item
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ItemCopyWith<Item> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ItemCopyWith<$Res> {
  factory $ItemCopyWith(Item value, $Res Function(Item) then) =
      _$ItemCopyWithImpl<$Res, Item>;
  @useResult
  $Res call(
      {String id,
      String name,
      ItemType type,
      String code,
      String hsn,
      String categoryId,
      String categoryName,
      String baseUnit,
      String secondaryUnit,
      num conversionRate,
      int salePricePaise,
      bool salePriceIncludesTax,
      int wholesalePricePaise,
      num wholesaleMinQty,
      int purchasePricePaise,
      bool purchasePriceIncludesTax,
      int gstRateBp,
      int cessRateBp,
      int cessPerUnitPaise,
      num openingStock,
      int openingStockRatePaise,
      DateTime? openingStockAsOf,
      num minStock,
      String location,
      num stockQty,
      bool batchTrackingEnabled,
      String imageBase64,
      bool isDeleted});
}

/// @nodoc
class _$ItemCopyWithImpl<$Res, $Val extends Item>
    implements $ItemCopyWith<$Res> {
  _$ItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Item
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? code = null,
    Object? hsn = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? baseUnit = null,
    Object? secondaryUnit = null,
    Object? conversionRate = null,
    Object? salePricePaise = null,
    Object? salePriceIncludesTax = null,
    Object? wholesalePricePaise = null,
    Object? wholesaleMinQty = null,
    Object? purchasePricePaise = null,
    Object? purchasePriceIncludesTax = null,
    Object? gstRateBp = null,
    Object? cessRateBp = null,
    Object? cessPerUnitPaise = null,
    Object? openingStock = null,
    Object? openingStockRatePaise = null,
    Object? openingStockAsOf = freezed,
    Object? minStock = null,
    Object? location = null,
    Object? stockQty = null,
    Object? batchTrackingEnabled = null,
    Object? imageBase64 = null,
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
              as ItemType,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      hsn: null == hsn
          ? _value.hsn
          : hsn // ignore: cast_nullable_to_non_nullable
              as String,
      categoryId: null == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _value.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      baseUnit: null == baseUnit
          ? _value.baseUnit
          : baseUnit // ignore: cast_nullable_to_non_nullable
              as String,
      secondaryUnit: null == secondaryUnit
          ? _value.secondaryUnit
          : secondaryUnit // ignore: cast_nullable_to_non_nullable
              as String,
      conversionRate: null == conversionRate
          ? _value.conversionRate
          : conversionRate // ignore: cast_nullable_to_non_nullable
              as num,
      salePricePaise: null == salePricePaise
          ? _value.salePricePaise
          : salePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      salePriceIncludesTax: null == salePriceIncludesTax
          ? _value.salePriceIncludesTax
          : salePriceIncludesTax // ignore: cast_nullable_to_non_nullable
              as bool,
      wholesalePricePaise: null == wholesalePricePaise
          ? _value.wholesalePricePaise
          : wholesalePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      wholesaleMinQty: null == wholesaleMinQty
          ? _value.wholesaleMinQty
          : wholesaleMinQty // ignore: cast_nullable_to_non_nullable
              as num,
      purchasePricePaise: null == purchasePricePaise
          ? _value.purchasePricePaise
          : purchasePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      purchasePriceIncludesTax: null == purchasePriceIncludesTax
          ? _value.purchasePriceIncludesTax
          : purchasePriceIncludesTax // ignore: cast_nullable_to_non_nullable
              as bool,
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
      openingStock: null == openingStock
          ? _value.openingStock
          : openingStock // ignore: cast_nullable_to_non_nullable
              as num,
      openingStockRatePaise: null == openingStockRatePaise
          ? _value.openingStockRatePaise
          : openingStockRatePaise // ignore: cast_nullable_to_non_nullable
              as int,
      openingStockAsOf: freezed == openingStockAsOf
          ? _value.openingStockAsOf
          : openingStockAsOf // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      minStock: null == minStock
          ? _value.minStock
          : minStock // ignore: cast_nullable_to_non_nullable
              as num,
      location: null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      stockQty: null == stockQty
          ? _value.stockQty
          : stockQty // ignore: cast_nullable_to_non_nullable
              as num,
      batchTrackingEnabled: null == batchTrackingEnabled
          ? _value.batchTrackingEnabled
          : batchTrackingEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      imageBase64: null == imageBase64
          ? _value.imageBase64
          : imageBase64 // ignore: cast_nullable_to_non_nullable
              as String,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ItemImplCopyWith<$Res> implements $ItemCopyWith<$Res> {
  factory _$$ItemImplCopyWith(
          _$ItemImpl value, $Res Function(_$ItemImpl) then) =
      __$$ItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      ItemType type,
      String code,
      String hsn,
      String categoryId,
      String categoryName,
      String baseUnit,
      String secondaryUnit,
      num conversionRate,
      int salePricePaise,
      bool salePriceIncludesTax,
      int wholesalePricePaise,
      num wholesaleMinQty,
      int purchasePricePaise,
      bool purchasePriceIncludesTax,
      int gstRateBp,
      int cessRateBp,
      int cessPerUnitPaise,
      num openingStock,
      int openingStockRatePaise,
      DateTime? openingStockAsOf,
      num minStock,
      String location,
      num stockQty,
      bool batchTrackingEnabled,
      String imageBase64,
      bool isDeleted});
}

/// @nodoc
class __$$ItemImplCopyWithImpl<$Res>
    extends _$ItemCopyWithImpl<$Res, _$ItemImpl>
    implements _$$ItemImplCopyWith<$Res> {
  __$$ItemImplCopyWithImpl(_$ItemImpl _value, $Res Function(_$ItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of Item
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? type = null,
    Object? code = null,
    Object? hsn = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? baseUnit = null,
    Object? secondaryUnit = null,
    Object? conversionRate = null,
    Object? salePricePaise = null,
    Object? salePriceIncludesTax = null,
    Object? wholesalePricePaise = null,
    Object? wholesaleMinQty = null,
    Object? purchasePricePaise = null,
    Object? purchasePriceIncludesTax = null,
    Object? gstRateBp = null,
    Object? cessRateBp = null,
    Object? cessPerUnitPaise = null,
    Object? openingStock = null,
    Object? openingStockRatePaise = null,
    Object? openingStockAsOf = freezed,
    Object? minStock = null,
    Object? location = null,
    Object? stockQty = null,
    Object? batchTrackingEnabled = null,
    Object? imageBase64 = null,
    Object? isDeleted = null,
  }) {
    return _then(_$ItemImpl(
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
              as ItemType,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      hsn: null == hsn
          ? _value.hsn
          : hsn // ignore: cast_nullable_to_non_nullable
              as String,
      categoryId: null == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _value.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      baseUnit: null == baseUnit
          ? _value.baseUnit
          : baseUnit // ignore: cast_nullable_to_non_nullable
              as String,
      secondaryUnit: null == secondaryUnit
          ? _value.secondaryUnit
          : secondaryUnit // ignore: cast_nullable_to_non_nullable
              as String,
      conversionRate: null == conversionRate
          ? _value.conversionRate
          : conversionRate // ignore: cast_nullable_to_non_nullable
              as num,
      salePricePaise: null == salePricePaise
          ? _value.salePricePaise
          : salePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      salePriceIncludesTax: null == salePriceIncludesTax
          ? _value.salePriceIncludesTax
          : salePriceIncludesTax // ignore: cast_nullable_to_non_nullable
              as bool,
      wholesalePricePaise: null == wholesalePricePaise
          ? _value.wholesalePricePaise
          : wholesalePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      wholesaleMinQty: null == wholesaleMinQty
          ? _value.wholesaleMinQty
          : wholesaleMinQty // ignore: cast_nullable_to_non_nullable
              as num,
      purchasePricePaise: null == purchasePricePaise
          ? _value.purchasePricePaise
          : purchasePricePaise // ignore: cast_nullable_to_non_nullable
              as int,
      purchasePriceIncludesTax: null == purchasePriceIncludesTax
          ? _value.purchasePriceIncludesTax
          : purchasePriceIncludesTax // ignore: cast_nullable_to_non_nullable
              as bool,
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
      openingStock: null == openingStock
          ? _value.openingStock
          : openingStock // ignore: cast_nullable_to_non_nullable
              as num,
      openingStockRatePaise: null == openingStockRatePaise
          ? _value.openingStockRatePaise
          : openingStockRatePaise // ignore: cast_nullable_to_non_nullable
              as int,
      openingStockAsOf: freezed == openingStockAsOf
          ? _value.openingStockAsOf
          : openingStockAsOf // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      minStock: null == minStock
          ? _value.minStock
          : minStock // ignore: cast_nullable_to_non_nullable
              as num,
      location: null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      stockQty: null == stockQty
          ? _value.stockQty
          : stockQty // ignore: cast_nullable_to_non_nullable
              as num,
      batchTrackingEnabled: null == batchTrackingEnabled
          ? _value.batchTrackingEnabled
          : batchTrackingEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      imageBase64: null == imageBase64
          ? _value.imageBase64
          : imageBase64 // ignore: cast_nullable_to_non_nullable
              as String,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$ItemImpl extends _Item {
  const _$ItemImpl(
      {required this.id,
      required this.name,
      this.type = ItemType.product,
      this.code = '',
      this.hsn = '',
      this.categoryId = '',
      this.categoryName = '',
      this.baseUnit = 'PCS',
      this.secondaryUnit = '',
      this.conversionRate = 1,
      this.salePricePaise = 0,
      this.salePriceIncludesTax = false,
      this.wholesalePricePaise = 0,
      this.wholesaleMinQty = 0,
      this.purchasePricePaise = 0,
      this.purchasePriceIncludesTax = false,
      this.gstRateBp = 0,
      this.cessRateBp = 0,
      this.cessPerUnitPaise = 0,
      this.openingStock = 0,
      this.openingStockRatePaise = 0,
      this.openingStockAsOf,
      this.minStock = 0,
      this.location = '',
      this.stockQty = 0,
      this.batchTrackingEnabled = false,
      this.imageBase64 = '',
      this.isDeleted = false})
      : super._();

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey()
  final ItemType type;
  @override
  @JsonKey()
  final String code;
// barcode / SKU
  @override
  @JsonKey()
  final String hsn;
  @override
  @JsonKey()
  final String categoryId;
  @override
  @JsonKey()
  final String categoryName;
  @override
  @JsonKey()
  final String baseUnit;
  @override
  @JsonKey()
  final String secondaryUnit;
  @override
  @JsonKey()
  final num conversionRate;
// 1 secondary = N base
  @override
  @JsonKey()
  final int salePricePaise;
  @override
  @JsonKey()
  final bool salePriceIncludesTax;
  @override
  @JsonKey()
  final int wholesalePricePaise;
  @override
  @JsonKey()
  final num wholesaleMinQty;
  @override
  @JsonKey()
  final int purchasePricePaise;
  @override
  @JsonKey()
  final bool purchasePriceIncludesTax;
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
  final num openingStock;
  @override
  @JsonKey()
  final int openingStockRatePaise;
  @override
  final DateTime? openingStockAsOf;
  @override
  @JsonKey()
  final num minStock;
  @override
  @JsonKey()
  final String location;
  @override
  @JsonKey()
  final num stockQty;
// denormalized, in baseUnit
  @override
  @JsonKey()
  final bool batchTrackingEnabled;
  @override
  @JsonKey()
  final String imageBase64;
  @override
  @JsonKey()
  final bool isDeleted;

  @override
  String toString() {
    return 'Item(id: $id, name: $name, type: $type, code: $code, hsn: $hsn, categoryId: $categoryId, categoryName: $categoryName, baseUnit: $baseUnit, secondaryUnit: $secondaryUnit, conversionRate: $conversionRate, salePricePaise: $salePricePaise, salePriceIncludesTax: $salePriceIncludesTax, wholesalePricePaise: $wholesalePricePaise, wholesaleMinQty: $wholesaleMinQty, purchasePricePaise: $purchasePricePaise, purchasePriceIncludesTax: $purchasePriceIncludesTax, gstRateBp: $gstRateBp, cessRateBp: $cessRateBp, cessPerUnitPaise: $cessPerUnitPaise, openingStock: $openingStock, openingStockRatePaise: $openingStockRatePaise, openingStockAsOf: $openingStockAsOf, minStock: $minStock, location: $location, stockQty: $stockQty, batchTrackingEnabled: $batchTrackingEnabled, imageBase64: $imageBase64, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.hsn, hsn) || other.hsn == hsn) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.baseUnit, baseUnit) ||
                other.baseUnit == baseUnit) &&
            (identical(other.secondaryUnit, secondaryUnit) ||
                other.secondaryUnit == secondaryUnit) &&
            (identical(other.conversionRate, conversionRate) ||
                other.conversionRate == conversionRate) &&
            (identical(other.salePricePaise, salePricePaise) ||
                other.salePricePaise == salePricePaise) &&
            (identical(other.salePriceIncludesTax, salePriceIncludesTax) ||
                other.salePriceIncludesTax == salePriceIncludesTax) &&
            (identical(other.wholesalePricePaise, wholesalePricePaise) ||
                other.wholesalePricePaise == wholesalePricePaise) &&
            (identical(other.wholesaleMinQty, wholesaleMinQty) ||
                other.wholesaleMinQty == wholesaleMinQty) &&
            (identical(other.purchasePricePaise, purchasePricePaise) ||
                other.purchasePricePaise == purchasePricePaise) &&
            (identical(
                    other.purchasePriceIncludesTax, purchasePriceIncludesTax) ||
                other.purchasePriceIncludesTax == purchasePriceIncludesTax) &&
            (identical(other.gstRateBp, gstRateBp) ||
                other.gstRateBp == gstRateBp) &&
            (identical(other.cessRateBp, cessRateBp) ||
                other.cessRateBp == cessRateBp) &&
            (identical(other.cessPerUnitPaise, cessPerUnitPaise) ||
                other.cessPerUnitPaise == cessPerUnitPaise) &&
            (identical(other.openingStock, openingStock) ||
                other.openingStock == openingStock) &&
            (identical(other.openingStockRatePaise, openingStockRatePaise) ||
                other.openingStockRatePaise == openingStockRatePaise) &&
            (identical(other.openingStockAsOf, openingStockAsOf) ||
                other.openingStockAsOf == openingStockAsOf) &&
            (identical(other.minStock, minStock) ||
                other.minStock == minStock) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.stockQty, stockQty) ||
                other.stockQty == stockQty) &&
            (identical(other.batchTrackingEnabled, batchTrackingEnabled) ||
                other.batchTrackingEnabled == batchTrackingEnabled) &&
            (identical(other.imageBase64, imageBase64) ||
                other.imageBase64 == imageBase64) &&
            (identical(other.isDeleted, isDeleted) ||
                other.isDeleted == isDeleted));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        name,
        type,
        code,
        hsn,
        categoryId,
        categoryName,
        baseUnit,
        secondaryUnit,
        conversionRate,
        salePricePaise,
        salePriceIncludesTax,
        wholesalePricePaise,
        wholesaleMinQty,
        purchasePricePaise,
        purchasePriceIncludesTax,
        gstRateBp,
        cessRateBp,
        cessPerUnitPaise,
        openingStock,
        openingStockRatePaise,
        openingStockAsOf,
        minStock,
        location,
        stockQty,
        batchTrackingEnabled,
        imageBase64,
        isDeleted
      ]);

  /// Create a copy of Item
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ItemImplCopyWith<_$ItemImpl> get copyWith =>
      __$$ItemImplCopyWithImpl<_$ItemImpl>(this, _$identity);
}

abstract class _Item extends Item {
  const factory _Item(
      {required final String id,
      required final String name,
      final ItemType type,
      final String code,
      final String hsn,
      final String categoryId,
      final String categoryName,
      final String baseUnit,
      final String secondaryUnit,
      final num conversionRate,
      final int salePricePaise,
      final bool salePriceIncludesTax,
      final int wholesalePricePaise,
      final num wholesaleMinQty,
      final int purchasePricePaise,
      final bool purchasePriceIncludesTax,
      final int gstRateBp,
      final int cessRateBp,
      final int cessPerUnitPaise,
      final num openingStock,
      final int openingStockRatePaise,
      final DateTime? openingStockAsOf,
      final num minStock,
      final String location,
      final num stockQty,
      final bool batchTrackingEnabled,
      final String imageBase64,
      final bool isDeleted}) = _$ItemImpl;
  const _Item._() : super._();

  @override
  String get id;
  @override
  String get name;
  @override
  ItemType get type;
  @override
  String get code; // barcode / SKU
  @override
  String get hsn;
  @override
  String get categoryId;
  @override
  String get categoryName;
  @override
  String get baseUnit;
  @override
  String get secondaryUnit;
  @override
  num get conversionRate; // 1 secondary = N base
  @override
  int get salePricePaise;
  @override
  bool get salePriceIncludesTax;
  @override
  int get wholesalePricePaise;
  @override
  num get wholesaleMinQty;
  @override
  int get purchasePricePaise;
  @override
  bool get purchasePriceIncludesTax;
  @override
  int get gstRateBp;
  @override
  int get cessRateBp;
  @override
  int get cessPerUnitPaise;
  @override
  num get openingStock;
  @override
  int get openingStockRatePaise;
  @override
  DateTime? get openingStockAsOf;
  @override
  num get minStock;
  @override
  String get location;
  @override
  num get stockQty; // denormalized, in baseUnit
  @override
  bool get batchTrackingEnabled;
  @override
  String get imageBase64;
  @override
  bool get isDeleted;

  /// Create a copy of Item
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ItemImplCopyWith<_$ItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'item.freezed.dart';

enum ItemType { product, service }

@freezed
class Item with _$Item {
  const factory Item({
    required String id,
    required String name,
    @Default(ItemType.product) ItemType type,
    @Default('') String code, // barcode / SKU
    @Default('') String hsn,
    @Default('') String categoryId,
    @Default('') String categoryName,
    @Default('PCS') String baseUnit,
    @Default('') String secondaryUnit,
    @Default(1) num conversionRate, // 1 secondary = N base
    @Default(0) int salePricePaise,
    @Default(false) bool salePriceIncludesTax,
    @Default(0) int wholesalePricePaise,
    @Default(0) num wholesaleMinQty,
    @Default(0) int purchasePricePaise,
    @Default(false) bool purchasePriceIncludesTax,
    @Default(0) int gstRateBp,
    @Default(0) int cessRateBp,
    @Default(0) int cessPerUnitPaise,
    @Default(0) num openingStock,
    @Default(0) int openingStockRatePaise,
    DateTime? openingStockAsOf,
    @Default(0) num minStock,
    @Default('') String location,
    @Default(0) num stockQty, // denormalized, in baseUnit
    @Default(false) bool batchTrackingEnabled,
    @Default('') String imageBase64,
    @Default(false) bool isDeleted,
  }) = _Item;

  const Item._();

  bool get isLowStock =>
      type == ItemType.product && minStock > 0 && stockQty <= minStock;

  factory Item.fromMap(String id, Map<String, dynamic> map) => Item(
        id: id,
        name: (map['name'] as String?) ?? '',
        type: ItemType.values.byName((map['type'] as String?) ?? 'product'),
        code: (map['code'] as String?) ?? '',
        hsn: (map['hsn'] as String?) ?? '',
        categoryId: (map['categoryId'] as String?) ?? '',
        categoryName: (map['categoryName'] as String?) ?? '',
        baseUnit: (map['baseUnit'] as String?) ?? 'PCS',
        secondaryUnit: (map['secondaryUnit'] as String?) ?? '',
        conversionRate: (map['conversionRate'] as num?) ?? 1,
        salePricePaise: (map['salePrice'] as num?)?.toInt() ?? 0,
        salePriceIncludesTax:
            (map['salePriceIncludesTax'] as bool?) ?? false,
        wholesalePricePaise: (map['wholesalePrice'] as num?)?.toInt() ?? 0,
        wholesaleMinQty: (map['wholesaleMinQty'] as num?) ?? 0,
        purchasePricePaise: (map['purchasePrice'] as num?)?.toInt() ?? 0,
        purchasePriceIncludesTax:
            (map['purchasePriceIncludesTax'] as bool?) ?? false,
        gstRateBp: (map['gstRateBp'] as num?)?.toInt() ?? 0,
        cessRateBp: (map['cessRateBp'] as num?)?.toInt() ?? 0,
        cessPerUnitPaise: (map['cessPerUnit'] as num?)?.toInt() ?? 0,
        openingStock: (map['openingStock'] as num?) ?? 0,
        openingStockRatePaise:
            (map['openingStockRate'] as num?)?.toInt() ?? 0,
        openingStockAsOf: map['openingStockAsOf'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['openingStockAsOf'] as num).toInt())
            : null,
        minStock: (map['minStock'] as num?) ?? 0,
        location: (map['location'] as String?) ?? '',
        stockQty: (map['stockQty'] as num?) ?? 0,
        batchTrackingEnabled:
            (map['batchTrackingEnabled'] as bool?) ?? false,
        imageBase64: (map['imageBase64'] as String?) ?? '',
        isDeleted: (map['isDeleted'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'code': code,
        'hsn': hsn,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'baseUnit': baseUnit,
        'secondaryUnit': secondaryUnit,
        'conversionRate': conversionRate,
        'salePrice': salePricePaise,
        'salePriceIncludesTax': salePriceIncludesTax,
        'wholesalePrice': wholesalePricePaise,
        'wholesaleMinQty': wholesaleMinQty,
        'purchasePrice': purchasePricePaise,
        'purchasePriceIncludesTax': purchasePriceIncludesTax,
        'gstRateBp': gstRateBp,
        'cessRateBp': cessRateBp,
        'cessPerUnit': cessPerUnitPaise,
        'openingStock': openingStock,
        'openingStockRate': openingStockRatePaise,
        'openingStockAsOf': openingStockAsOf?.millisecondsSinceEpoch,
        'minStock': minStock,
        'location': location,
        'stockQty': stockQty,
        'batchTrackingEnabled': batchTrackingEnabled,
        'imageBase64': imageBase64,
        'isDeleted': isDeleted,
      };
}

import 'package:freezed_annotation/freezed_annotation.dart';

import '../engine/gst/gst_engine.dart' show TaxSummaryRow;
import 'txn_type.dart';

part 'txn.freezed.dart';

enum PaymentMode { cash, upi, card, bank, cheque }

enum ChequeStatus { open, deposited, bounced }

/// A snapshot of the party at transaction time, embedded on the doc so
/// historical documents stay correct when the master record changes.
@freezed
class PartySnapshot with _$PartySnapshot {
  const factory PartySnapshot({
    @Default('') String name,
    @Default('') String gstin,
    @Default('') String gstType,
    @Default('') String stateCode,
    @Default('') String phone,
    @Default('') String billingAddress,
    @Default('') String shippingAddress,
  }) = _PartySnapshot;

  const PartySnapshot._();

  factory PartySnapshot.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const PartySnapshot();
    return PartySnapshot(
      name: (map['name'] as String?) ?? '',
      gstin: (map['gstin'] as String?) ?? '',
      gstType: (map['gstType'] as String?) ?? '',
      stateCode: (map['stateCode'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      billingAddress: (map['billingAddress'] as String?) ?? '',
      shippingAddress: (map['shippingAddress'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'gstin': gstin,
        'gstType': gstType,
        'stateCode': stateCode,
        'phone': phone,
        'billingAddress': billingAddress,
        'shippingAddress': shippingAddress,
      };
}

/// One line of a document, with its computed tax amounts baked in.
@freezed
class TxnLine with _$TxnLine {
  const factory TxnLine({
    @Default('') String itemId,
    @Default('') String name,
    @Default('') String hsn,
    @Default(1) num qty,
    @Default('PCS') String unit,
    @Default(1) num unitsPerBase,
    @Default(0) int pricePerUnitPaise,
    @Default(false) bool priceIncludesTax,
    num? discountPct,
    @Default(0) int discountPaise,
    @Default(0) int gstRateBp,
    @Default(0) int cessRateBp,
    @Default(0) int cessPerUnitPaise,
    @Default(0) int taxableValuePaise,
    @Default(0) int cgstPaise,
    @Default(0) int sgstPaise,
    @Default(0) int igstPaise,
    @Default(0) int cessPaise,
    @Default('') String batchNo,
    DateTime? expiryDate,
    @Default('') String description,
  }) = _TxnLine;

  const TxnLine._();

  /// Quantity expressed in the item's base unit.
  num get baseQty => qty * unitsPerBase;

  int get lineTotalPaise =>
      taxableValuePaise + cgstPaise + sgstPaise + igstPaise + cessPaise;

  factory TxnLine.fromMap(Map<String, dynamic> map) => TxnLine(
        itemId: (map['itemId'] as String?) ?? '',
        name: (map['name'] as String?) ?? '',
        hsn: (map['hsn'] as String?) ?? '',
        qty: (map['qty'] as num?) ?? 1,
        unit: (map['unit'] as String?) ?? 'PCS',
        unitsPerBase: (map['unitsPerBase'] as num?) ?? 1,
        pricePerUnitPaise: (map['pricePerUnit'] as num?)?.toInt() ?? 0,
        priceIncludesTax: (map['priceIncludesTax'] as bool?) ?? false,
        discountPct: map['discountPct'] as num?,
        discountPaise: (map['discountAmt'] as num?)?.toInt() ?? 0,
        gstRateBp: (map['gstRateBp'] as num?)?.toInt() ?? 0,
        cessRateBp: (map['cessRateBp'] as num?)?.toInt() ?? 0,
        cessPerUnitPaise: (map['cessPerUnit'] as num?)?.toInt() ?? 0,
        taxableValuePaise: (map['taxableValue'] as num?)?.toInt() ?? 0,
        cgstPaise: (map['cgst'] as num?)?.toInt() ?? 0,
        sgstPaise: (map['sgst'] as num?)?.toInt() ?? 0,
        igstPaise: (map['igst'] as num?)?.toInt() ?? 0,
        cessPaise: (map['cess'] as num?)?.toInt() ?? 0,
        batchNo: (map['batchNo'] as String?) ?? '',
        expiryDate: map['expiryDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['expiryDate'] as num).toInt())
            : null,
        description: (map['description'] as String?) ?? '',
      );

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'name': name,
        'hsn': hsn,
        'qty': qty,
        'unit': unit,
        'unitsPerBase': unitsPerBase,
        'pricePerUnit': pricePerUnitPaise,
        'priceIncludesTax': priceIncludesTax,
        'discountPct': discountPct,
        'discountAmt': discountPaise,
        'gstRateBp': gstRateBp,
        'cessRateBp': cessRateBp,
        'cessPerUnit': cessPerUnitPaise,
        'taxableValue': taxableValuePaise,
        'cgst': cgstPaise,
        'sgst': sgstPaise,
        'igst': igstPaise,
        'cess': cessPaise,
        'batchNo': batchNo,
        'expiryDate': expiryDate?.millisecondsSinceEpoch,
        'description': description,
      };
}

/// Payment → invoice allocation entry stored on payment docs.
@freezed
class TxnAllocation with _$TxnAllocation {
  const factory TxnAllocation({
    required String txnId,
    @Default('') String txnNumber,
    @Default(0) int amountPaise,
  }) = _TxnAllocation;

  const TxnAllocation._();

  factory TxnAllocation.fromMap(Map<String, dynamic> map) => TxnAllocation(
        txnId: (map['txnId'] as String?) ?? '',
        txnNumber: (map['txnNumber'] as String?) ?? '',
        amountPaise: (map['amount'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'txnId': txnId,
        'txnNumber': txnNumber,
        'amount': amountPaise,
      };
}

/// The unified transaction document. Fields not relevant to a given
/// [type] stay at their defaults and are simply absent semantics.
@freezed
class Txn with _$Txn {
  const factory Txn({
    required String id,
    required TxnType type,
    @Default('') String number,
    @Default('') String numberPrefix,
    @Default('') String fy,
    @Default(false) bool numberProvisional,
    required DateTime date,
    DateTime? dueDate,
    @Default('') String partyId,
    @Default(PartySnapshot()) PartySnapshot partySnapshot,
    @Default('') String placeOfSupply,
    @Default(false) bool isInterState,
    @Default(false) bool reverseCharge,
    @Default([]) List<TxnLine> lines,
    @Default([]) List<TaxSummaryRow> taxSummary,
    @Default(0) int subtotalPaise,
    @Default(0) int itemDiscountPaise,
    num? billDiscountPct,
    @Default(0) int billDiscountPaise,
    @Default(0) int taxableTotalPaise,
    @Default(0) int taxTotalPaise,
    @Default(0) int roundOffPaise,
    @Default(0) int grandTotalPaise,
    // settlement (sale/purchase/CN/DN)
    @Default(0) int amountSettledPaise,
    // Portion of amountSettled collected at creation time (cash sale);
    // the rest arrives via payment allocations.
    @Default(0) int receivedNowPaise,
    @Default('unpaid') String status, // unpaid|partial|paid|open|closed
    // payment fields
    @Default('') String accountId,
    PaymentMode? mode,
    @Default('') String refNumber,
    @Default('') String chequeNo,
    DateTime? chequeDate,
    ChequeStatus? chequeStatus,
    DateTime? chequeDepositDate,
    @Default([]) List<TxnAllocation> allocations,
    @Default(0) int discountGivenPaise,
    // expense fields
    @Default('') String expenseCategoryId,
    @Default('') String expenseCategoryName,
    // transfer fields
    @Default('') String fromAccountId,
    @Default('') String toAccountId,
    // linkage
    @Default('') String sourceTxnId,
    @Default('') String sourceTxnType,
    @Default('') String convertedToTxnId,
    // e-way / transport
    @Default('') String ewayBillNo,
    @Default('') String vehicleNo,
    @Default('') String transporterName,
    // misc
    @Default('') String description,
    @Default('') String poNumber,
    DateTime? poDate,
    @Default(0) num loyaltyPointsEarned,
    @Default(0) num loyaltyPointsRedeemed,
    @Default('') String createdBy,
    @Default(false) bool isDeleted,
  }) = _Txn;

  const Txn._();

  int get balancePaise => grandTotalPaise - amountSettledPaise;

  factory Txn.fromMap(String id, Map<String, dynamic> map) => Txn(
        id: id,
        type: TxnType.fromId((map['type'] as String?) ?? 'sale'),
        number: (map['number'] as String?) ?? '',
        numberPrefix: (map['numberPrefix'] as String?) ?? '',
        fy: (map['fy'] as String?) ?? '',
        numberProvisional: (map['numberProvisional'] as bool?) ?? false,
        date: DateTime.fromMillisecondsSinceEpoch(
            (map['date'] as num?)?.toInt() ?? 0),
        dueDate: map['dueDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['dueDate'] as num).toInt())
            : null,
        partyId: (map['partyId'] as String?) ?? '',
        partySnapshot:
            PartySnapshot.fromMap(map['partySnapshot'] as Map<String, dynamic>?),
        placeOfSupply: (map['placeOfSupply'] as String?) ?? '',
        isInterState: (map['isInterState'] as bool?) ?? false,
        reverseCharge: (map['reverseCharge'] as bool?) ?? false,
        lines: ((map['lines'] as List?) ?? [])
            .map((e) => TxnLine.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        taxSummary: ((map['taxSummary'] as List?) ?? [])
            .map((e) => _taxSummaryFromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotalPaise: (map['subtotal'] as num?)?.toInt() ?? 0,
        itemDiscountPaise: (map['itemDiscountTotal'] as num?)?.toInt() ?? 0,
        billDiscountPct: map['billDiscountPct'] as num?,
        billDiscountPaise: (map['billDiscountAmt'] as num?)?.toInt() ?? 0,
        taxableTotalPaise: (map['taxableTotal'] as num?)?.toInt() ?? 0,
        taxTotalPaise: (map['taxTotal'] as num?)?.toInt() ?? 0,
        roundOffPaise: (map['roundOff'] as num?)?.toInt() ?? 0,
        grandTotalPaise: (map['grandTotal'] as num?)?.toInt() ?? 0,
        amountSettledPaise: (map['amountSettled'] as num?)?.toInt() ?? 0,
        receivedNowPaise: (map['receivedNow'] as num?)?.toInt() ?? 0,
        status: (map['status'] as String?) ?? 'unpaid',
        accountId: (map['accountId'] as String?) ?? '',
        mode: map['mode'] != null
            ? PaymentMode.values.byName(map['mode'] as String)
            : null,
        refNumber: (map['refNumber'] as String?) ?? '',
        chequeNo: (map['chequeNo'] as String?) ?? '',
        chequeDate: map['chequeDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['chequeDate'] as num).toInt())
            : null,
        chequeStatus: map['chequeStatus'] != null
            ? ChequeStatus.values.byName(map['chequeStatus'] as String)
            : null,
        chequeDepositDate: map['chequeDepositDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                (map['chequeDepositDate'] as num).toInt())
            : null,
        allocations: ((map['allocations'] as List?) ?? [])
            .map((e) =>
                TxnAllocation.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        discountGivenPaise: (map['discountGiven'] as num?)?.toInt() ?? 0,
        expenseCategoryId: (map['expenseCategoryId'] as String?) ?? '',
        expenseCategoryName: (map['expenseCategoryName'] as String?) ?? '',
        fromAccountId: (map['fromAccountId'] as String?) ?? '',
        toAccountId: (map['toAccountId'] as String?) ?? '',
        sourceTxnId: (map['sourceTxnId'] as String?) ?? '',
        sourceTxnType: (map['sourceTxnType'] as String?) ?? '',
        convertedToTxnId: (map['convertedToTxnId'] as String?) ?? '',
        ewayBillNo: (map['ewayBillNo'] as String?) ?? '',
        vehicleNo: (map['vehicleNo'] as String?) ?? '',
        transporterName: (map['transporterName'] as String?) ?? '',
        description: (map['description'] as String?) ?? '',
        poNumber: (map['poNumber'] as String?) ?? '',
        poDate: map['poDate'] != null
            ? DateTime.fromMillisecondsSinceEpoch((map['poDate'] as num).toInt())
            : null,
        loyaltyPointsEarned: (map['loyaltyPointsEarned'] as num?) ?? 0,
        loyaltyPointsRedeemed: (map['loyaltyPointsRedeemed'] as num?) ?? 0,
        createdBy: (map['createdBy'] as String?) ?? '',
        isDeleted: (map['isDeleted'] as bool?) ?? false,
      );

  Map<String, dynamic> toMap() => {
        'type': type.id,
        'number': number,
        'numberPrefix': numberPrefix,
        'fy': fy,
        'numberProvisional': numberProvisional,
        'date': date.millisecondsSinceEpoch,
        'dueDate': dueDate?.millisecondsSinceEpoch,
        'partyId': partyId,
        'partySnapshot': partySnapshot.toMap(),
        'placeOfSupply': placeOfSupply,
        'isInterState': isInterState,
        'reverseCharge': reverseCharge,
        'lines': lines.map((l) => l.toMap()).toList(),
        'taxSummary': taxSummary.map((t) => t.toMap()).toList(),
        'subtotal': subtotalPaise,
        'itemDiscountTotal': itemDiscountPaise,
        'billDiscountPct': billDiscountPct,
        'billDiscountAmt': billDiscountPaise,
        'taxableTotal': taxableTotalPaise,
        'taxTotal': taxTotalPaise,
        'roundOff': roundOffPaise,
        'grandTotal': grandTotalPaise,
        'amountSettled': amountSettledPaise,
        'receivedNow': receivedNowPaise,
        'status': status,
        'accountId': accountId,
        'mode': mode?.name,
        'refNumber': refNumber,
        'chequeNo': chequeNo,
        'chequeDate': chequeDate?.millisecondsSinceEpoch,
        'chequeStatus': chequeStatus?.name,
        'chequeDepositDate': chequeDepositDate?.millisecondsSinceEpoch,
        'allocations': allocations.map((a) => a.toMap()).toList(),
        'discountGiven': discountGivenPaise,
        'expenseCategoryId': expenseCategoryId,
        'expenseCategoryName': expenseCategoryName,
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'sourceTxnId': sourceTxnId,
        'sourceTxnType': sourceTxnType,
        'convertedToTxnId': convertedToTxnId,
        'ewayBillNo': ewayBillNo,
        'vehicleNo': vehicleNo,
        'transporterName': transporterName,
        'description': description,
        'poNumber': poNumber,
        'poDate': poDate?.millisecondsSinceEpoch,
        'loyaltyPointsEarned': loyaltyPointsEarned,
        'loyaltyPointsRedeemed': loyaltyPointsRedeemed,
        'createdBy': createdBy,
        'isDeleted': isDeleted,
      };

  static TaxSummaryRow _taxSummaryFromMap(Map<String, dynamic> map) =>
      TaxSummaryRow(
        gstRateBp: (map['gstRateBp'] as num?)?.toInt() ?? 0,
        taxableValuePaise: (map['taxableValue'] as num?)?.toInt() ?? 0,
        cgstPaise: (map['cgst'] as num?)?.toInt() ?? 0,
        sgstPaise: (map['sgst'] as num?)?.toInt() ?? 0,
        igstPaise: (map['igst'] as num?)?.toInt() ?? 0,
        cessPaise: (map['cess'] as num?)?.toInt() ?? 0,
      );
}

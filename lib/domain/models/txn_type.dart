/// All voucher types, unified in one `txns` collection.
enum TxnType {
  sale,
  purchase,
  creditNote, // sale return
  debitNote, // purchase return
  quotation,
  proforma,
  deliveryChallan,
  saleOrder,
  purchaseOrder,
  paymentIn,
  paymentOut,
  expense,
  transfer, // bank/cash to bank/cash
  stockAdjust;

  String get id => name;

  static TxnType fromId(String id) =>
      TxnType.values.firstWhere((t) => t.name == id);
}

/// The voucher type a given non-posting document naturally converts into
/// (quote/order/challan → invoice). Null when [type] has no conversion.
TxnType? conversionTargetOf(TxnType type) => switch (type) {
      TxnType.quotation => TxnType.sale,
      TxnType.proforma => TxnType.sale,
      TxnType.saleOrder => TxnType.sale,
      TxnType.deliveryChallan => TxnType.sale,
      TxnType.purchaseOrder => TxnType.purchase,
      _ => null,
    };

/// Direction of an effect: +1 increases, -1 decreases, 0 none.
class TxnTypeConfig {
  const TxnTypeConfig({
    required this.type,
    required this.title,
    required this.numberPrefix,
    required this.stockEffect,
    required this.partyBalanceEffect,
    required this.hasLines,
    required this.hasParty,
    required this.settleable,
    this.documentTitle,
  });

  final TxnType type;
  final String title;
  final String numberPrefix;

  /// Multiplier applied to line quantities → stock movement.
  /// sale −1, purchase +1, creditNote +1 (goods come back), etc.
  final int stockEffect;

  /// Multiplier applied to grand total → party.currentBalance
  /// (positive balance = party owes the firm).
  /// sale +1, paymentIn −1, purchase −1, paymentOut +1 ...
  final int partyBalanceEffect;

  final bool hasLines;
  final bool hasParty;

  /// Whether the doc carries amountSettled/balance/status fields.
  final bool settleable;

  /// PDF heading override ("TAX INVOICE", "ESTIMATE", ...).
  final String? documentTitle;
}

const Map<TxnType, TxnTypeConfig> txnTypeConfigs = {
  TxnType.sale: TxnTypeConfig(
    type: TxnType.sale,
    title: 'Sale Invoice',
    numberPrefix: 'INV-',
    stockEffect: -1,
    partyBalanceEffect: 1,
    hasLines: true,
    hasParty: true,
    settleable: true,
    documentTitle: 'TAX INVOICE',
  ),
  TxnType.purchase: TxnTypeConfig(
    type: TxnType.purchase,
    title: 'Purchase Bill',
    numberPrefix: 'PUR-',
    stockEffect: 1,
    partyBalanceEffect: -1,
    hasLines: true,
    hasParty: true,
    settleable: true,
    documentTitle: 'PURCHASE BILL',
  ),
  TxnType.creditNote: TxnTypeConfig(
    type: TxnType.creditNote,
    title: 'Credit Note',
    numberPrefix: 'CN-',
    stockEffect: 1,
    partyBalanceEffect: -1,
    hasLines: true,
    hasParty: true,
    settleable: true,
    documentTitle: 'CREDIT NOTE',
  ),
  TxnType.debitNote: TxnTypeConfig(
    type: TxnType.debitNote,
    title: 'Debit Note',
    numberPrefix: 'DN-',
    stockEffect: -1,
    partyBalanceEffect: 1,
    hasLines: true,
    hasParty: true,
    settleable: true,
    documentTitle: 'DEBIT NOTE',
  ),
  TxnType.quotation: TxnTypeConfig(
    type: TxnType.quotation,
    title: 'Quotation',
    numberPrefix: 'EST-',
    stockEffect: 0,
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: true,
    settleable: false,
    documentTitle: 'ESTIMATE',
  ),
  TxnType.proforma: TxnTypeConfig(
    type: TxnType.proforma,
    title: 'Proforma Invoice',
    numberPrefix: 'PI-',
    stockEffect: 0,
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: true,
    settleable: false,
    documentTitle: 'PROFORMA INVOICE',
  ),
  TxnType.deliveryChallan: TxnTypeConfig(
    type: TxnType.deliveryChallan,
    title: 'Delivery Challan',
    numberPrefix: 'DC-',
    stockEffect: 0, // stock reserved, not moved, until converted
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: true,
    settleable: false,
    documentTitle: 'DELIVERY CHALLAN',
  ),
  TxnType.saleOrder: TxnTypeConfig(
    type: TxnType.saleOrder,
    title: 'Sale Order',
    numberPrefix: 'SO-',
    stockEffect: 0,
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: true,
    settleable: false,
    documentTitle: 'SALE ORDER',
  ),
  TxnType.purchaseOrder: TxnTypeConfig(
    type: TxnType.purchaseOrder,
    title: 'Purchase Order',
    numberPrefix: 'PO-',
    stockEffect: 0,
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: true,
    settleable: false,
    documentTitle: 'PURCHASE ORDER',
  ),
  TxnType.paymentIn: TxnTypeConfig(
    type: TxnType.paymentIn,
    title: 'Payment In',
    numberPrefix: 'RCPT-',
    stockEffect: 0,
    partyBalanceEffect: -1,
    hasLines: false,
    hasParty: true,
    settleable: false,
    documentTitle: 'PAYMENT RECEIPT',
  ),
  TxnType.paymentOut: TxnTypeConfig(
    type: TxnType.paymentOut,
    title: 'Payment Out',
    numberPrefix: 'PAY-',
    stockEffect: 0,
    partyBalanceEffect: 1,
    hasLines: false,
    hasParty: true,
    settleable: false,
    documentTitle: 'PAYMENT VOUCHER',
  ),
  TxnType.expense: TxnTypeConfig(
    type: TxnType.expense,
    title: 'Expense',
    numberPrefix: 'EXP-',
    stockEffect: 0,
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: false,
    settleable: false,
  ),
  TxnType.transfer: TxnTypeConfig(
    type: TxnType.transfer,
    title: 'Transfer',
    numberPrefix: 'TRF-',
    stockEffect: 0,
    partyBalanceEffect: 0,
    hasLines: false,
    hasParty: false,
    settleable: false,
  ),
  TxnType.stockAdjust: TxnTypeConfig(
    type: TxnType.stockAdjust,
    title: 'Stock Adjustment',
    numberPrefix: 'ADJ-',
    stockEffect: 1, // sign carried by the quantity itself (+/-)
    partyBalanceEffect: 0,
    hasLines: true,
    hasParty: false,
    settleable: false,
  ),
};

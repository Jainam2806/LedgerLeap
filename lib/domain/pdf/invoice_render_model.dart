import '../../core/money/money.dart';
import '../../core/money/number_to_words.dart';
import '../models/firm.dart';
import '../models/txn.dart';
import '../models/txn_type.dart';

/// One pre-formatted line, ready to drop into any template with no further
/// business logic.
class InvoiceRenderLine {
  const InvoiceRenderLine({
    required this.name,
    required this.hsn,
    required this.qtyDisplay,
    required this.priceDisplay,
    required this.taxRateDisplay,
    required this.taxableDisplay,
    required this.totalDisplay,
  });

  final String name;
  final String hsn;
  final String qtyDisplay;
  final String priceDisplay;
  final String taxRateDisplay;
  final String taxableDisplay;
  final String totalDisplay;
}

/// One rate-wise tax summary row, pre-formatted.
class InvoiceRenderTaxRow {
  const InvoiceRenderTaxRow({
    required this.rateDisplay,
    required this.taxableDisplay,
    required this.cgstDisplay,
    required this.sgstDisplay,
    required this.igstDisplay,
    required this.cessDisplay,
  });

  final String rateDisplay;
  final String taxableDisplay;
  final String cgstDisplay;
  final String sgstDisplay;
  final String igstDisplay;
  final String cessDisplay;
}

/// A plain-Dart projection of a [Txn] + [Firm] ready for PDF/thermal
/// rendering. Templates read only this — never the domain models directly —
/// so template code never needs business logic (money formatting, GST
/// summarization, amount-in-words).
class InvoiceRenderModel {
  const InvoiceRenderModel({
    required this.documentTitle,
    required this.number,
    required this.dateDisplay,
    required this.dueDateDisplay,
    required this.firmName,
    required this.firmAddress,
    required this.firmGstin,
    required this.firmPhone,
    required this.firmEmail,
    required this.logoBase64,
    required this.signatureBase64,
    required this.partyName,
    required this.partyAddress,
    required this.partyGstin,
    required this.partyPhone,
    required this.lines,
    required this.taxRows,
    required this.subtotalDisplay,
    required this.discountDisplay,
    required this.taxableTotalDisplay,
    required this.taxTotalDisplay,
    required this.roundOffDisplay,
    required this.grandTotalDisplay,
    required this.amountInWords,
    required this.upiQrPayload,
    required this.termsAndConditions,
    required this.showTaxColumns,
    required this.notes,
  });

  final String documentTitle;
  final String number;
  final String dateDisplay;
  final String? dueDateDisplay;

  final String firmName;
  final String firmAddress;
  final String firmGstin;
  final String firmPhone;
  final String firmEmail;
  final String logoBase64;
  final String signatureBase64;

  final String partyName;
  final String partyAddress;
  final String partyGstin;
  final String partyPhone;

  final List<InvoiceRenderLine> lines;
  final List<InvoiceRenderTaxRow> taxRows;

  final String subtotalDisplay;
  final String discountDisplay;
  final String taxableTotalDisplay;
  final String taxTotalDisplay;
  final String roundOffDisplay;
  final String grandTotalDisplay;
  final String amountInWords;

  /// Non-null only when the firm has a UPI ID configured.
  final String? upiQrPayload;

  final String termsAndConditions;
  final bool showTaxColumns;
  final String notes;

  /// Builds the render model from the raw domain objects. All money
  /// formatting and amount-in-words conversion happens exactly once, here.
  factory InvoiceRenderModel.from({required Txn txn, required Firm firm}) {
    final config = txnTypeConfigs[txn.type]!;
    final composition = firm.settings.compositionScheme;

    String fmtDate(DateTime? d) =>
        d == null ? '' : '${d.day.toString().padLeft(2, '0')}/'
            '${d.month.toString().padLeft(2, '0')}/${d.year}';

    String money(int paise) => 'Rs. ${Money(paise).plain}';

    final upiId = firm.settings.upiId.trim();
    final upiPayload = upiId.isEmpty
        ? null
        : 'upi://pay?pa=$upiId&pn=${Uri.encodeComponent(firm.name)}'
            '&am=${Money(txn.grandTotalPaise).rupees.toStringAsFixed(2)}'
            '&cu=INR&tn=${Uri.encodeComponent(txn.number)}';

    return InvoiceRenderModel(
      documentTitle: config.documentTitle ?? config.title,
      number: txn.number,
      dateDisplay: fmtDate(txn.date),
      dueDateDisplay: txn.dueDate == null ? null : fmtDate(txn.dueDate),
      firmName: firm.name,
      firmAddress: firm.address.display,
      firmGstin: firm.gstin,
      firmPhone: firm.phone,
      firmEmail: firm.email,
      logoBase64: firm.settings.logoBase64,
      signatureBase64: firm.settings.signatureBase64,
      partyName: txn.partySnapshot.name,
      partyAddress: txn.partySnapshot.billingAddress,
      partyGstin: txn.partySnapshot.gstin,
      partyPhone: txn.partySnapshot.phone,
      lines: [
        for (final l in txn.lines)
          InvoiceRenderLine(
            name: l.name,
            hsn: l.hsn,
            qtyDisplay: '${_trimNum(l.qty)} ${l.unit}',
            priceDisplay: money(l.pricePerUnitPaise),
            taxRateDisplay:
                composition ? '—' : '${(l.gstRateBp / 100).toStringAsFixed(2)}%',
            taxableDisplay: money(l.taxableValuePaise),
            totalDisplay: money(l.lineTotalPaise),
          ),
      ],
      taxRows: composition
          ? const []
          : [
              for (final t in txn.taxSummary)
                InvoiceRenderTaxRow(
                  rateDisplay: '${(t.gstRateBp / 100).toStringAsFixed(2)}%',
                  taxableDisplay: money(t.taxableValuePaise),
                  cgstDisplay: money(t.cgstPaise),
                  sgstDisplay: money(t.sgstPaise),
                  igstDisplay: money(t.igstPaise),
                  cessDisplay: money(t.cessPaise),
                ),
            ],
      subtotalDisplay: money(txn.subtotalPaise),
      discountDisplay:
          money(txn.itemDiscountPaise + txn.billDiscountPaise),
      taxableTotalDisplay: money(txn.taxableTotalPaise),
      taxTotalDisplay: money(txn.taxTotalPaise),
      roundOffDisplay: money(txn.roundOffPaise),
      grandTotalDisplay: money(txn.grandTotalPaise),
      amountInWords: NumberToWords.amountInWords(Money(txn.grandTotalPaise)),
      upiQrPayload: upiPayload,
      termsAndConditions: firm.settings.termsAndConditions,
      showTaxColumns: !composition,
      notes: txn.description,
    );
  }

  static String _trimNum(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();
}

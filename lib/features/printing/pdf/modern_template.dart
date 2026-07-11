import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../domain/pdf/invoice_render_model.dart';
import 'invoice_pdf_template.dart';
import 'pdf_common.dart';

/// Accent-color header band with the firm branding on the left.
class ModernTemplate implements InvoicePdfTemplate {
  const ModernTemplate({this.accentColor = PdfColors.teal700});

  final PdfColor accentColor;

  @override
  String get id => 'modern';

  @override
  String get name => 'Modern';

  @override
  pw.Document build(InvoiceRenderModel m) {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        header: (context) => _headerBand(m),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.fromLTRB(28, 0, 28, 20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Divider(),
              pw.Text(m.amountInWords, style: PdfCommon.valueStyle()),
              if (m.termsAndConditions.isNotEmpty) ...[
                pw.SizedBox(height: 4),
                pw.Text('Terms: ${m.termsAndConditions}',
                    style: PdfCommon.labelStyle()),
              ],
            ],
          ),
        ),
        build: (context) => [
          pw.Container(
            margin: const pw.EdgeInsets.fromLTRB(28, 16, 28, 0),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _partyRow(m),
                pw.SizedBox(height: 14),
                _linesTable(m),
                pw.SizedBox(height: 10),
                if (m.showTaxColumns && m.taxRows.isNotEmpty)
                  _taxSummaryTable(m),
                pw.SizedBox(height: 10),
                _totalsBlock(m),
                if (m.notes.isNotEmpty) ...[
                  pw.SizedBox(height: 12),
                  pw.Text('Notes: ${m.notes}', style: PdfCommon.labelStyle()),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return doc;
  }

  pw.Widget _headerBand(InvoiceRenderModel m) {
    final logo = PdfCommon.decodeBase64Image(m.logoBase64);
    return pw.Container(
      color: accentColor,
      padding: const pw.EdgeInsets.fromLTRB(28, 24, 28, 24),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (logo != null)
                pw.Container(
                    height: 36,
                    margin: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Image(logo)),
              pw.Text(m.firmName,
                  style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white)),
              if (m.firmAddress.isNotEmpty)
                pw.Text(m.firmAddress,
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.white)),
              if (m.firmGstin.isNotEmpty)
                pw.Text('GSTIN: ${m.firmGstin}',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.white)),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(m.documentTitle.toUpperCase(),
                  style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white)),
              pw.Text('No: ${m.number}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
              pw.Text('Date: ${m.dateDisplay}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
              if (m.dueDateDisplay != null)
                pw.Text('Due: ${m.dueDateDisplay}',
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _partyRow(InvoiceRenderModel m) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('BILL TO',
            style: pw.TextStyle(
                fontSize: 9, fontWeight: pw.FontWeight.bold, color: accentColor)),
        pw.SizedBox(height: 2),
        pw.Text(m.partyName, style: PdfCommon.valueStyle(bold: true)),
        if (m.partyAddress.isNotEmpty)
          pw.Text(m.partyAddress, style: PdfCommon.labelStyle()),
        if (m.partyGstin.isNotEmpty)
          pw.Text('GSTIN: ${m.partyGstin}', style: PdfCommon.labelStyle()),
      ],
    );
  }

  pw.Widget _linesTable(InvoiceRenderModel m) {
    final headers = [
      'Item',
      'HSN',
      'Qty',
      'Price',
      if (m.showTaxColumns) 'Tax',
      'Taxable',
      'Total',
    ];
    return pw.TableHelper.fromTextArray(
      headerStyle:
          pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: pw.BoxDecoration(color: accentColor),
      cellStyle: const pw.TextStyle(fontSize: 8),
      cellAlignments: {0: pw.Alignment.centerLeft},
      headers: headers,
      data: [
        for (final l in m.lines)
          [
            l.name,
            l.hsn,
            l.qtyDisplay,
            l.priceDisplay,
            if (m.showTaxColumns) l.taxRateDisplay,
            l.taxableDisplay,
            l.totalDisplay,
          ],
      ],
    );
  }

  pw.Widget _taxSummaryTable(InvoiceRenderModel m) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
      cellStyle: const pw.TextStyle(fontSize: 8),
      headers: ['Rate', 'Taxable', 'CGST', 'SGST', 'IGST', 'Cess'],
      data: [
        for (final t in m.taxRows)
          [
            t.rateDisplay,
            t.taxableDisplay,
            t.cgstDisplay,
            t.sgstDisplay,
            t.igstDisplay,
            t.cessDisplay,
          ],
      ],
    );
  }

  pw.Widget _totalsBlock(InvoiceRenderModel m) {
    pw.Widget row(String label, String value, {bool bold = false}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 1),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label, style: PdfCommon.valueStyle(bold: bold)),
              pw.Text(value, style: PdfCommon.valueStyle(bold: bold)),
            ],
          ),
        );
    final qr = PdfCommon.upiQr(m.upiQrPayload);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        if (qr != null)
          pw.Column(
              children: [qr, pw.Text('Pay via UPI', style: PdfCommon.labelStyle())])
        else
          pw.SizedBox(),
        pw.Container(
          width: 220,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            children: [
              row('Subtotal', m.subtotalDisplay),
              if (m.discountDisplay != 'Rs. 0.00')
                row('Discount', '−${m.discountDisplay}'),
              row('Taxable value', m.taxableTotalDisplay),
              if (m.showTaxColumns) row('Tax', m.taxTotalDisplay),
              row('Round off', m.roundOffDisplay),
              pw.Divider(),
              row('Total', m.grandTotalDisplay, bold: true),
            ],
          ),
        ),
      ],
    );
  }
}

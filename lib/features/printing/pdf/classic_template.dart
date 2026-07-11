import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../domain/pdf/invoice_render_model.dart';
import 'invoice_pdf_template.dart';
import 'pdf_common.dart';

/// Dense, bordered A4 layout — the traditional tax-invoice look.
class ClassicTemplate implements InvoicePdfTemplate {
  const ClassicTemplate();

  @override
  String get id => 'classic';

  @override
  String get name => 'Classic';

  @override
  pw.Document build(InvoiceRenderModel m) {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => _header(m),
        footer: (context) => pw.Column(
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
        build: (context) => [
          _partyBlock(m),
          pw.SizedBox(height: 12),
          _linesTable(m),
          pw.SizedBox(height: 8),
          if (m.showTaxColumns && m.taxRows.isNotEmpty) _taxSummaryTable(m),
          pw.SizedBox(height: 8),
          _totalsBlock(m),
          if (m.notes.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text('Notes: ${m.notes}', style: PdfCommon.labelStyle()),
          ],
        ],
      ),
    );
    return doc;
  }

  pw.Widget _header(InvoiceRenderModel m) {
    final logo = PdfCommon.decodeBase64Image(m.logoBase64);
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logo != null)
                  pw.Container(
                      height: 40, child: pw.Image(logo)),
                pw.Text(m.firmName,
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
                if (m.firmAddress.isNotEmpty)
                  pw.Text(m.firmAddress, style: PdfCommon.labelStyle()),
                if (m.firmGstin.isNotEmpty)
                  pw.Text('GSTIN: ${m.firmGstin}',
                      style: PdfCommon.labelStyle()),
                if (m.firmPhone.isNotEmpty)
                  pw.Text('Ph: ${m.firmPhone}', style: PdfCommon.labelStyle()),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(m.documentTitle,
                    style: pw.TextStyle(
                        fontSize: 14, fontWeight: pw.FontWeight.bold)),
                pw.Text('No: ${m.number}', style: PdfCommon.valueStyle()),
                pw.Text('Date: ${m.dateDisplay}', style: PdfCommon.valueStyle()),
                if (m.dueDateDisplay != null)
                  pw.Text('Due: ${m.dueDateDisplay}',
                      style: PdfCommon.valueStyle()),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(),
      ],
    );
  }

  pw.Widget _partyBlock(InvoiceRenderModel m) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration:
          pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Bill to', style: PdfCommon.labelStyle()),
          pw.Text(m.partyName, style: PdfCommon.valueStyle(bold: true)),
          if (m.partyAddress.isNotEmpty)
            pw.Text(m.partyAddress, style: PdfCommon.labelStyle()),
          if (m.partyGstin.isNotEmpty)
            pw.Text('GSTIN: ${m.partyGstin}', style: PdfCommon.labelStyle()),
          if (m.partyPhone.isNotEmpty)
            pw.Text(m.partyPhone, style: PdfCommon.labelStyle()),
        ],
      ),
    );
  }

  pw.Widget _linesTable(InvoiceRenderModel m) {
    final headers = [
      '#',
      'Item',
      'HSN',
      'Qty',
      'Price',
      if (m.showTaxColumns) 'Tax',
      'Taxable',
      'Total',
    ];
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
      cellStyle: const pw.TextStyle(fontSize: 8),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
      },
      headers: headers,
      data: [
        for (var i = 0; i < m.lines.length; i++)
          [
            '${i + 1}',
            m.lines[i].name,
            m.lines[i].hsn,
            m.lines[i].qtyDisplay,
            m.lines[i].priceDisplay,
            if (m.showTaxColumns) m.lines[i].taxRateDisplay,
            m.lines[i].taxableDisplay,
            m.lines[i].totalDisplay,
          ],
      ],
    );
  }

  pw.Widget _taxSummaryTable(InvoiceRenderModel m) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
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
          pw.Column(children: [qr, pw.Text('Pay via UPI', style: PdfCommon.labelStyle())])
        else
          pw.SizedBox(),
        pw.Container(
          width: 220,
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

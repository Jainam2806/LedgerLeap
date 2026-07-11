import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

import '../../../domain/pdf/invoice_render_model.dart';

/// Builds ESC/POS bytes for a 58/80mm thermal receipt from the same
/// [InvoiceRenderModel] the PDF templates use — one source of truth for
/// invoice content, two output formats.
class ThermalReceiptBuilder {
  ThermalReceiptBuilder._();

  static List<int> build(Generator generator, InvoiceRenderModel m) {
    final bytes = <int>[];

    bytes.addAll(generator.text(
      m.firmName,
      styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size1),
    ));
    if (m.firmAddress.isNotEmpty) {
      bytes.addAll(generator.text(m.firmAddress,
          styles: const PosStyles(align: PosAlign.center)));
    }
    if (m.firmGstin.isNotEmpty) {
      bytes.addAll(generator.text('GSTIN: ${m.firmGstin}',
          styles: const PosStyles(align: PosAlign.center)));
    }
    bytes.addAll(generator.hr());

    bytes.addAll(generator.text(m.documentTitle,
        styles: const PosStyles(align: PosAlign.center, bold: true)));
    bytes.addAll(generator.row([
      PosColumn(text: 'No: ${m.number}', width: 6),
      PosColumn(
          text: m.dateDisplay, width: 6, styles: const PosStyles(align: PosAlign.right)),
    ]));
    if (m.partyName.isNotEmpty) {
      bytes.addAll(generator.text(m.partyName));
    }
    bytes.addAll(generator.hr());

    for (final line in m.lines) {
      bytes.addAll(generator.text(line.name));
      bytes.addAll(generator.row([
        PosColumn(text: '${line.qtyDisplay} x ${line.priceDisplay}', width: 8),
        PosColumn(
            text: line.totalDisplay,
            width: 4,
            styles: const PosStyles(align: PosAlign.right)),
      ]));
    }
    bytes.addAll(generator.hr());

    bytes.addAll(generator.row([
      PosColumn(text: 'Subtotal', width: 6),
      PosColumn(
          text: m.subtotalDisplay, width: 6, styles: const PosStyles(align: PosAlign.right)),
    ]));
    if (m.showTaxColumns) {
      bytes.addAll(generator.row([
        PosColumn(text: 'Tax', width: 6),
        PosColumn(
            text: m.taxTotalDisplay,
            width: 6,
            styles: const PosStyles(align: PosAlign.right)),
      ]));
    }
    bytes.addAll(generator.row([
      PosColumn(
          text: 'TOTAL',
          width: 6,
          styles: const PosStyles(bold: true, height: PosTextSize.size1)),
      PosColumn(
          text: m.grandTotalDisplay,
          width: 6,
          styles: const PosStyles(align: PosAlign.right, bold: true)),
    ]));
    bytes.addAll(generator.hr());
    bytes.addAll(generator.text(m.amountInWords,
        styles: const PosStyles(fontType: PosFontType.fontB)));

    if (m.termsAndConditions.isNotEmpty) {
      bytes.addAll(generator.text(m.termsAndConditions,
          styles: const PosStyles(fontType: PosFontType.fontB)));
    }
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());
    return bytes;
  }
}

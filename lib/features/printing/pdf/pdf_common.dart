import 'dart:convert';

import 'package:barcode/barcode.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Shared visual building blocks reused across every A4 template.
class PdfCommon {
  PdfCommon._();

  /// UPI-pay QR code widget, or null when the firm has no UPI ID set.
  static pw.Widget? upiQr(String? payload, {double size = 90}) {
    if (payload == null || payload.isEmpty) return null;
    final svg = Barcode.qrCode().toSvg(payload, width: size, height: size);
    return pw.SvgImage(svg: svg);
  }

  static pw.ImageProvider? decodeBase64Image(String base64String) {
    if (base64String.isEmpty) return null;
    try {
      return pw.MemoryImage(base64Decode(base64String));
    } catch (_) {
      return null;
    }
  }

  static pw.TextStyle labelStyle() =>
      const pw.TextStyle(fontSize: 8, color: PdfColors.grey600);

  static pw.TextStyle valueStyle({bool bold = false}) => pw.TextStyle(
        fontSize: 9,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      );
}

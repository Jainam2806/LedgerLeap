import 'dart:typed_data';

import '../../domain/models/firm.dart';
import '../../domain/models/txn.dart';
import '../../domain/pdf/invoice_render_model.dart';
import 'pdf/template_registry.dart';

class InvoicePdfService {
  InvoicePdfService._();

  static Future<Uint8List> buildPdfBytes({
    required Txn txn,
    required Firm firm,
  }) async {
    final model = InvoiceRenderModel.from(txn: txn, firm: firm);
    final template = templateById(firm.settings.pdfTemplateId);
    final doc = template.build(model);
    return doc.save();
  }
}

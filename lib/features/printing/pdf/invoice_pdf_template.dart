import 'package:pdf/widgets.dart' as pw;

import '../../../domain/pdf/invoice_render_model.dart';

/// One switchable A4 invoice layout. Templates read only the pre-formatted
/// [InvoiceRenderModel] — no business logic (money formatting, GST
/// aggregation) belongs here.
abstract class InvoicePdfTemplate {
  String get id;
  String get name;

  pw.Document build(InvoiceRenderModel model);
}

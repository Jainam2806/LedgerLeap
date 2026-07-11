import 'classic_template.dart';
import 'invoice_pdf_template.dart';
import 'modern_template.dart';

/// Every switchable A4 template, keyed by [InvoicePdfTemplate.id]. Firm
/// settings store the chosen id (`FirmSettings.pdfTemplateId`); adding a new
/// template is just implementing [InvoicePdfTemplate] and registering it
/// here.
final Map<String, InvoicePdfTemplate> templateRegistry = {
  const ClassicTemplate().id: const ClassicTemplate(),
  const ModernTemplate().id: const ModernTemplate(),
};

InvoicePdfTemplate templateById(String id) =>
    templateRegistry[id] ?? const ClassicTemplate();

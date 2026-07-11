import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../domain/models/firm.dart';
import '../../domain/models/txn.dart';
import '../../domain/pdf/invoice_render_model.dart';
import 'invoice_pdf_service.dart';
import 'thermal/thermal_printer_service.dart';

/// Bottom sheet with every output path for one transaction's document:
/// preview/print (system dialog), share the PDF, or print to a paired
/// Bluetooth thermal printer.
Future<void> showSharePrintSheet(
  BuildContext context, {
  required Txn txn,
  required Firm firm,
}) {
  return showModalBottomSheet(
    context: context,
    builder: (_) => _SharePrintSheet(txn: txn, firm: firm),
  );
}

class _SharePrintSheet extends StatefulWidget {
  const _SharePrintSheet({required this.txn, required this.firm});
  final Txn txn;
  final Firm firm;

  @override
  State<_SharePrintSheet> createState() => _SharePrintSheetState();
}

class _SharePrintSheetState extends State<_SharePrintSheet> {
  bool _busy = false;

  Future<void> _previewAndPrint() async {
    setState(() => _busy = true);
    try {
      await Printing.layoutPdf(
        onLayout: (format) => InvoicePdfService.buildPdfBytes(
          txn: widget.txn,
          firm: widget.firm,
        ),
      );
    } finally {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final bytes =
          await InvoicePdfService.buildPdfBytes(txn: widget.txn, firm: widget.firm);
      await Printing.sharePdf(bytes: bytes, filename: '${widget.txn.number}.pdf');
    } finally {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _printThermal() async {
    final printers = await ThermalPrinterService.pairedPrinters();
    if (!mounted) return;
    if (printers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No paired Bluetooth printers found'),
      ));
      return;
    }
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choose a printer'),
        children: [
          for (final p in printers)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(p.macAddress),
              child: Text(p.name),
            ),
        ],
      ),
    );
    if (chosen == null) return;

    setState(() => _busy = true);
    try {
      final connected = await ThermalPrinterService.connect(chosen);
      if (!connected) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not connect to printer')));
        }
        return;
      }
      final model = InvoiceRenderModel.from(txn: widget.txn, firm: widget.firm);
      final ok = await ThermalPrinterService.printReceipt(
        model,
        paperWidthMm: widget.firm.settings.thermalPaperWidthMm,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok ? 'Sent to printer' : 'Print failed'),
        ));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_busy) const LinearProgressIndicator(),
            ListTile(
              leading: const Icon(Icons.print_outlined),
              title: const Text('Preview & print'),
              enabled: !_busy,
              onTap: _busy ? null : _previewAndPrint,
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Share PDF'),
              enabled: !_busy,
              onTap: _busy ? null : _share,
            ),
            ListTile(
              leading: const Icon(Icons.bluetooth_outlined),
              title: const Text('Print to thermal printer'),
              enabled: !_busy,
              onTap: _busy ? null : _printThermal,
            ),
          ],
        ),
      ),
    );
  }
}

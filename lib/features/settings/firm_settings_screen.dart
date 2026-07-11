import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../data/providers.dart';
import '../../domain/models/firm.dart';
import '../printing/pdf/template_registry.dart';
import '../txns/txn_providers.dart';

/// Invoice/branding settings: PDF template, logo, UPI ID, terms, round-off,
/// composition scheme, thermal paper width.
class FirmSettingsScreen extends ConsumerStatefulWidget {
  const FirmSettingsScreen({super.key});

  @override
  ConsumerState<FirmSettingsScreen> createState() =>
      _FirmSettingsScreenState();
}

class _FirmSettingsScreenState extends ConsumerState<FirmSettingsScreen> {
  final _upiController = TextEditingController();
  final _termsController = TextEditingController();
  String _templateId = 'classic';
  String _logoBase64 = '';
  bool _roundOffEnabled = true;
  bool _compositionScheme = false;
  int _thermalWidth = 58;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _upiController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  void _initFrom(Firm firm) {
    if (_initialized) return;
    _initialized = true;
    _upiController.text = firm.settings.upiId;
    _termsController.text = firm.settings.termsAndConditions;
    _templateId = firm.settings.pdfTemplateId;
    _logoBase64 = firm.settings.logoBase64;
    _roundOffEnabled = firm.settings.roundOffEnabled;
    _compositionScheme = firm.settings.compositionScheme;
    _thermalWidth = firm.settings.thermalPaperWidthMm;
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 600, maxHeight: 600);
    if (file == null) return;
    final compressed = await FlutterImageCompress.compressWithFile(
      file.path,
      minWidth: 300,
      minHeight: 300,
      quality: 70,
      format: CompressFormat.jpeg,
    );
    if (compressed == null) return;
    // Keep documents well under Firestore's 1 MiB doc limit.
    if (compressed.lengthInBytes > 60 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Image too large even after compression — try a simpler logo'),
        ));
      }
      return;
    }
    setState(() => _logoBase64 = base64Encode(compressed));
  }

  Future<void> _save(Firm firm) async {
    setState(() => _saving = true);
    try {
      final updated = firm.copyWith(
        settings: firm.settings.copyWith(
          upiId: _upiController.text.trim(),
          termsAndConditions: _termsController.text.trim(),
          pdfTemplateId: _templateId,
          logoBase64: _logoBase64,
          roundOffEnabled: _roundOffEnabled,
          compositionScheme: _compositionScheme,
          thermalPaperWidthMm: _thermalWidth,
        ),
      );
      await ref.read(firmRepoProvider).update(updated);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Settings saved')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final firmAsync = ref.watch(firmProvider(firmId));

    return Scaffold(
      appBar: AppBar(title: const Text('Firm settings')),
      body: firmAsync.when(
        data: (firm) {
          if (firm == null) return const Center(child: Text('Firm not found'));
          _initFrom(firm);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Invoice template',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  for (final t in templateRegistry.values)
                    ButtonSegment(value: t.id, label: Text(t.name)),
                ],
                selected: {_templateId},
                onSelectionChanged: (s) => setState(() => _templateId = s.first),
              ),
              const SizedBox(height: 20),
              const Text('Logo', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (_logoBase64.isNotEmpty)
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Theme.of(context).colorScheme.outline),
                      ),
                      child: Image.memory(base64Decode(_logoBase64)),
                    ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _pickLogo,
                    child: Text(_logoBase64.isEmpty ? 'Upload logo' : 'Change logo'),
                  ),
                  if (_logoBase64.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => _logoBase64 = ''),
                      child: const Text('Remove'),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _upiController,
                decoration: const InputDecoration(
                    labelText: 'UPI ID (for QR code on invoices)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _termsController,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Terms & conditions (printed on invoices)'),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Round off invoice totals'),
                value: _roundOffEnabled,
                onChanged: (v) => setState(() => _roundOffEnabled = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Composition scheme'),
                subtitle: const Text('No GST shown on invoices (Bill of Supply)'),
                value: _compositionScheme,
                onChanged: (v) => setState(() => _compositionScheme = v),
              ),
              const SizedBox(height: 12),
              const Text('Thermal receipt width',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 58, label: Text('58mm')),
                  ButtonSegment(value: 80, label: Text('80mm')),
                ],
                selected: {_thermalWidth},
                onSelectionChanged: (s) => setState(() => _thermalWidth = s.first),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : () => _save(firm),
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

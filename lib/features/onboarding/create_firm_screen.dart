import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/state_codes.dart';
import '../../core/utils/gstin_validator.dart';
import '../../data/providers.dart';
import '../../domain/models/firm.dart';
import '../../domain/models/party.dart' show Address;

class CreateFirmScreen extends ConsumerStatefulWidget {
  const CreateFirmScreen({super.key});

  @override
  ConsumerState<CreateFirmScreen> createState() => _CreateFirmScreenState();
}

class _CreateFirmScreenState extends ConsumerState<CreateFirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _gstin = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  String? _stateCode;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _gstin.dispose();
    _phone.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = ref.read(authStateProvider).valueOrNull;
      if (user == null) return;
      final gstin = _gstin.text.trim().toUpperCase();
      final firm = Firm(
        id: '',
        name: _name.text.trim(),
        gstin: gstin,
        phone: _phone.text.trim(),
        email: user.email ?? '',
        address: Address(city: _city.text.trim(), stateCode: _stateCode!),
      );
      final firmId = await ref.read(firmRepoProvider).create(
            uid: user.uid,
            email: user.email ?? '',
            displayName: user.displayName ?? '',
            firm: firm,
          );
      ref.read(activeFirmIdProvider.notifier).state = firmId;
      if (mounted) context.go('/dashboard');
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not create the firm. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create firm')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_error!),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Firm / business name',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter the firm name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _gstin,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'GSTIN (optional)',
                        helperText:
                            'Leave blank if unregistered / composition '
                            'scheme without a fixed GSTIN yet',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        return GstinValidator.validate(v.trim());
                      },
                      onChanged: (v) {
                        final code = GstinValidator.stateCodeOf(v.trim());
                        if (code != null) setState(() => _stateCode = code);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _stateCode,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'State (for GST calculation)',
                      ),
                      items: [
                        for (final e in StateCodes.entries)
                          DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value,
                                overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) => setState(() => _stateCode = v),
                      validator: (v) => v == null ? 'Select a state' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _city,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'Phone (optional)'),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create firm'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

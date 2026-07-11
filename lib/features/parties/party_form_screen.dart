import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/state_codes.dart';
import '../../core/money/money.dart';
import '../../core/utils/gstin_validator.dart';
import '../../core/widgets/money_field.dart';
import '../../data/providers.dart';
import '../../domain/models/party.dart';

/// Create or edit a party. Pass [existing] to edit; omit to create.
class PartyFormScreen extends ConsumerStatefulWidget {
  const PartyFormScreen({super.key, this.existing});

  final Party? existing;

  @override
  ConsumerState<PartyFormScreen> createState() => _PartyFormScreenState();
}

class _PartyFormScreenState extends ConsumerState<PartyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _gstin;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _city;
  late final TextEditingController _line1;
  late final TextEditingController _pincode;
  late final TextEditingController _openingBalance;
  late final TextEditingController _creditLimit;

  late PartyType _type;
  late GstRegistrationType _gstType;
  String? _stateCode;
  late OpeningBalanceType _obType;
  late PriceLevel _priceLevel;
  late bool _creditLimitEnabled;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _gstin = TextEditingController(text: p?.gstin ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _email = TextEditingController(text: p?.email ?? '');
    _city = TextEditingController(text: p?.billingAddress.city ?? '');
    _line1 = TextEditingController(text: p?.billingAddress.line1 ?? '');
    _pincode = TextEditingController(text: p?.billingAddress.pincode ?? '');
    _openingBalance = TextEditingController(
      text: p == null || p.openingBalancePaise == 0
          ? ''
          : Money(p.openingBalancePaise).plain,
    );
    _creditLimit = TextEditingController(
      text: p == null || p.creditLimitPaise == 0
          ? ''
          : Money(p.creditLimitPaise).plain,
    );
    _type = p?.type ?? PartyType.customer;
    _gstType = p?.gstType ?? GstRegistrationType.unregistered;
    _stateCode = p?.stateCode.isNotEmpty == true ? p!.stateCode : null;
    _obType = p?.openingBalanceType ?? OpeningBalanceType.receivable;
    _priceLevel = p?.priceLevel ?? PriceLevel.retail;
    _creditLimitEnabled = p?.creditLimitEnabled ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _gstin.dispose();
    _phone.dispose();
    _email.dispose();
    _city.dispose();
    _line1.dispose();
    _pincode.dispose();
    _openingBalance.dispose();
    _creditLimit.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final party = (widget.existing ?? const Party(id: '', name: '')).copyWith(
        name: _name.text.trim(),
        type: _type,
        gstin: _gstin.text.trim().toUpperCase(),
        gstType: _gstType,
        stateCode: _stateCode ?? '',
        billingAddress: Address(
          line1: _line1.text.trim(),
          city: _city.text.trim(),
          pincode: _pincode.text.trim(),
          stateCode: _stateCode ?? '',
        ),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        openingBalancePaise: MoneyField.parsePaise(_openingBalance.text),
        openingBalanceType: _obType,
        creditLimitEnabled: _creditLimitEnabled,
        creditLimitPaise: _creditLimitEnabled
            ? MoneyField.parsePaise(_creditLimit.text)
            : 0,
        priceLevel: _priceLevel,
      );

      final repo = ref.read(partyRepoProvider);
      if (_isEdit) {
        await repo.update(firmId, widget.existing!, party);
      } else {
        await repo.create(firmId, party);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = 'Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null || widget.existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${widget.existing!.name}?'),
        content: const Text(
            'This party will no longer appear in pickers, but past '
            'invoices that reference it are unaffected.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(partyRepoProvider)
          .softDelete(firmId, widget.existing!.id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not delete. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit party' : 'New party'),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _delete,
            ),
          TextButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_error!),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            SegmentedButton<PartyType>(
              segments: const [
                ButtonSegment(
                    value: PartyType.customer, label: Text('Customer')),
                ButtonSegment(
                    value: PartyType.supplier, label: Text('Supplier')),
                ButtonSegment(value: PartyType.both, label: Text('Both')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            const Text('GST details', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<GstRegistrationType>(
              value: _gstType,
              decoration: const InputDecoration(labelText: 'GST registration'),
              items: const [
                DropdownMenuItem(
                    value: GstRegistrationType.regular, child: Text('Regular')),
                DropdownMenuItem(
                    value: GstRegistrationType.composition,
                    child: Text('Composition')),
                DropdownMenuItem(
                    value: GstRegistrationType.unregistered,
                    child: Text('Unregistered business')),
                DropdownMenuItem(
                    value: GstRegistrationType.consumer,
                    child: Text('Consumer')),
              ],
              onChanged: (v) => setState(() => _gstType = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _gstin,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'GSTIN (optional)'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? null
                  : GstinValidator.validate(v.trim()),
              onChanged: (v) {
                final code = GstinValidator.stateCodeOf(v.trim());
                if (code != null) setState(() => _stateCode = code);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _stateCode,
              isExpanded: true,
              decoration:
                  const InputDecoration(labelText: 'State (for GST)'),
              items: [
                for (final e in StateCodes.entries)
                  DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _stateCode = v),
              validator: (v) => v == null ? 'Select a state' : null,
            ),
            const SizedBox(height: 16),
            const Text('Address & contact',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _line1,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _pincode,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Pincode'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 16),
            const Text('Opening balance',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: MoneyField(
                    label: 'Amount',
                    controller: _openingBalance,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<OpeningBalanceType>(
                    value: _obType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: OpeningBalanceType.receivable,
                        child: Text('You will get'),
                      ),
                      DropdownMenuItem(
                        value: OpeningBalanceType.payable,
                        child: Text('You will give'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _obType = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Set a credit limit'),
              value: _creditLimitEnabled,
              onChanged: (v) => setState(() => _creditLimitEnabled = v),
            ),
            if (_creditLimitEnabled)
              MoneyField(label: 'Credit limit', controller: _creditLimit),
            const SizedBox(height: 16),
            const Text('Pricing', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<PriceLevel>(
              segments: const [
                ButtonSegment(value: PriceLevel.retail, label: Text('Retail')),
                ButtonSegment(
                    value: PriceLevel.wholesale, label: Text('Wholesale')),
              ],
              selected: {_priceLevel},
              onSelectionChanged: (s) => setState(() => _priceLevel = s.first),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

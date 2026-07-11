import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../core/widgets/money_field.dart';
import '../../data/providers.dart';
import '../../domain/models/account.dart';

/// Create or edit a cash/bank account. Pass [existing] to edit.
class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key, this.existing});

  final Account? existing;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _openingBalance;
  late final TextEditingController _bankName;
  late final TextEditingController _accountNumber;
  late final TextEditingController _ifsc;
  late final TextEditingController _upiId;
  late AccountType _type;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    _name = TextEditingController(text: a?.name ?? '');
    _openingBalance = TextEditingController(
      text: a == null || a.openingBalancePaise == 0
          ? ''
          : Money(a.openingBalancePaise).plain,
    );
    _bankName = TextEditingController(text: a?.bankName ?? '');
    _accountNumber = TextEditingController(text: a?.accountNumber ?? '');
    _ifsc = TextEditingController(text: a?.ifsc ?? '');
    _upiId = TextEditingController(text: a?.upiId ?? '');
    _type = a?.type ?? AccountType.cash;
  }

  @override
  void dispose() {
    _name.dispose();
    _openingBalance.dispose();
    _bankName.dispose();
    _accountNumber.dispose();
    _ifsc.dispose();
    _upiId.dispose();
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
      final account = (widget.existing ?? const Account(id: '', name: ''))
          .copyWith(
        name: _name.text.trim(),
        type: _type,
        openingBalancePaise: MoneyField.parsePaise(_openingBalance.text),
        bankName: _type == AccountType.bank ? _bankName.text.trim() : '',
        accountNumber:
            _type == AccountType.bank ? _accountNumber.text.trim() : '',
        ifsc: _type == AccountType.bank ? _ifsc.text.trim() : '',
        upiId: _upiId.text.trim(),
      );

      final repo = ref.read(accountRepoProvider);
      if (_isEdit) {
        await repo.update(firmId, widget.existing!, account);
      } else {
        await repo.create(firmId, account);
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
            'This account will no longer appear in pickers, but past '
            'transactions that reference it are unaffected.'),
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
          .read(accountRepoProvider)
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
    final isBank = _type == AccountType.bank;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit account' : 'New account'),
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
            SegmentedButton<AccountType>(
              segments: const [
                ButtonSegment(value: AccountType.cash, label: Text('Cash')),
                ButtonSegment(value: AccountType.bank, label: Text('Bank')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Account name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            MoneyField(
              label: 'Opening balance',
              controller: _openingBalance,
            ),
            if (isBank) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _bankName,
                decoration: const InputDecoration(labelText: 'Bank name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _accountNumber,
                decoration:
                    const InputDecoration(labelText: 'Account number'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ifsc,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'IFSC'),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _upiId,
              decoration:
                  const InputDecoration(labelText: 'UPI ID (optional)'),
            ),
          ],
        ),
      ),
    );
  }
}

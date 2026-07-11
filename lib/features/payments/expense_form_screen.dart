import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/money_field.dart';
import '../../data/firestore_paths.dart';
import '../../data/providers.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../txns/txn_providers.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.existing});

  final Txn? existing;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _accountId;
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amountController.text = (e.grandTotalPaise / 100).toStringAsFixed(2);
      _categoryController.text = e.expenseCategoryName;
      _descriptionController.text = e.description;
      _accountId = e.accountId.isEmpty ? null : e.accountId;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;
    final amount = MoneyField.parsePaise(_amountController.text);
    if (amount <= 0) {
      setState(() => _error = 'Enter an amount greater than zero');
      return;
    }
    if (_accountId == null) {
      setState(() => _error = 'Select an account to pay from');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final newDocId = _isEdit
          ? widget.existing!.id
          : ref.read(firestoreProvider).collection(FsPaths.txns(firmId)).doc().id;
      final number = widget.existing?.number.isNotEmpty == true
          ? widget.existing!.number
          : 'EXP-${DateTime.now().millisecondsSinceEpoch % 100000}';

      final txn = (widget.existing ??
              Txn(id: newDocId, type: TxnType.expense, date: _date))
          .copyWith(
        number: number,
        date: _date,
        accountId: _accountId!,
        expenseCategoryName: _categoryController.text.trim(),
        grandTotalPaise: amount,
        description: _descriptionController.text.trim(),
      );

      final writer = ref.read(txnWriterProvider);
      if (_isEdit) {
        await writer.update(
            firmId: firmId, oldTxn: widget.existing!, newTxn: txn);
      } else {
        await writer.create(firmId: firmId, txn: txn);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = 'Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    final accountsAsync =
        firmId == null ? null : ref.watch(accountsProvider(firmId));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit expense' : 'New expense'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save'),
          ),
        ],
      ),
      body: ListView(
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
          MoneyField(label: 'Amount', controller: _amountController),
          const SizedBox(height: 12),
          TextFormField(
            controller: _categoryController,
            decoration: const InputDecoration(
                labelText: 'Category (e.g. Rent, Electricity)'),
          ),
          const SizedBox(height: 12),
          if (accountsAsync != null)
            accountsAsync.when(
              data: (accounts) => accounts.isEmpty
                  ? const Text(
                      'No cash/bank accounts yet — add one from the Accounts screen.')
                  : DropdownButtonFormField<String>(
                      value: _accountId,
                      decoration: const InputDecoration(labelText: 'Paid from'),
                      items: [
                        for (final a in accounts)
                          DropdownMenuItem(value: a.id, child: Text(a.name)),
                      ],
                      onChanged: (v) => setState(() => _accountId = v),
                    ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Date'),
              child: Text('${_date.day}/${_date.month}/${_date.year}'),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
        ],
      ),
    );
  }
}

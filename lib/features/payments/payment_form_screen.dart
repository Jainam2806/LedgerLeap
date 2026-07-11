import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../core/widgets/money_field.dart';
import '../../data/firestore_paths.dart';
import '../../data/providers.dart';
import '../../domain/engine/ledger/allocation_engine.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../txns/invoice_form/party_picker_sheet.dart';
import '../txns/txn_providers.dart';

/// Payment-in (receipt) or payment-out (voucher), with FIFO-suggested
/// allocation against the party's open invoices/bills that the user can
/// override per row.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key, required this.type, this.existing});

  final TxnType type; // paymentIn or paymentOut
  final Txn? existing;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _amountController = TextEditingController();
  final _refController = TextEditingController();
  final _chequeNoController = TextEditingController();
  final _discountController = TextEditingController();

  String? _partyId;
  PartySnapshot? _partySnapshot;
  String? _accountId;
  PaymentMode _mode = PaymentMode.cash;
  DateTime _date = DateTime.now();
  DateTime? _chequeDate;

  List<OpenInvoice> _openInvoices = [];
  final Map<String, TextEditingController> _allocControllers = {};
  bool _loadingInvoices = false;
  bool _saving = false;
  String? _error;

  bool get _isReceivable => widget.type == TxnType.paymentIn;
  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amountController.text = Money(e.grandTotalPaise).plain;
      _refController.text = e.refNumber;
      _chequeNoController.text = e.chequeNo;
      _discountController.text =
          e.discountGivenPaise == 0 ? '' : Money(e.discountGivenPaise).plain;
      _partyId = e.partyId.isEmpty ? null : e.partyId;
      _partySnapshot = e.partyId.isEmpty ? null : e.partySnapshot;
      _accountId = e.accountId.isEmpty ? null : e.accountId;
      _mode = e.mode ?? PaymentMode.cash;
      _date = e.date;
      _chequeDate = e.chequeDate;
      for (final a in e.allocations) {
        _allocControllers[a.txnId] =
            TextEditingController(text: Money(a.amountPaise).plain);
      }
      if (_partyId != null) _loadOpenInvoices(_partyId!);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _refController.dispose();
    _chequeNoController.dispose();
    _discountController.dispose();
    for (final c in _allocControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOpenInvoices(String partyId) async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;
    setState(() => _loadingInvoices = true);
    try {
      final openTxns = await ref.read(txnRepoProvider).openInvoicesOf(
            firmId,
            partyId,
            receivable: _isReceivable,
          );
      final invoices = [
        for (final t in openTxns)
          OpenInvoice(
            txnId: t.id,
            txnNumber: t.number,
            date: t.date,
            balancePaise: t.balancePaise,
          ),
      ];
      // Keep any allocation already typed for docs still open; drop the rest.
      final keep = <String, TextEditingController>{};
      for (final inv in invoices) {
        keep[inv.txnId] = _allocControllers[inv.txnId] ??
            TextEditingController();
      }
      setState(() {
        _openInvoices = invoices;
        _allocControllers
          ..clear()
          ..addAll(keep);
      });
    } finally {
      if (mounted) setState(() => _loadingInvoices = false);
    }
  }

  Future<void> _pickParty(String firmId) async {
    final party = await showPartyPicker(context, firmId);
    if (party == null) return;
    setState(() {
      _partyId = party.id;
      _partySnapshot = PartySnapshot(
        name: party.name,
        gstin: party.gstin,
        stateCode: party.stateCode,
        phone: party.phone,
      );
    });
    await _loadOpenInvoices(party.id);
  }

  void _autoAllocateFifo() {
    final amount = MoneyField.parsePaise(_amountController.text);
    final result = AllocationEngine.fifo(
      amountPaise: amount,
      openInvoices: _openInvoices,
    );
    setState(() {
      for (final inv in _openInvoices) {
        _allocControllers[inv.txnId]?.text = '';
      }
      for (final a in result.allocations) {
        _allocControllers[a.txnId]?.text = Money(a.amountPaise).plain;
      }
    });
  }

  List<Allocation> _currentAllocations() => [
        for (final inv in _openInvoices)
          if (MoneyField.parsePaise(_allocControllers[inv.txnId]?.text ?? '') >
              0)
            Allocation(
              txnId: inv.txnId,
              txnNumber: inv.txnNumber,
              amountPaise:
                  MoneyField.parsePaise(_allocControllers[inv.txnId]!.text),
            ),
      ];

  Future<void> _save() async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;
    if (_partyId == null) {
      setState(() => _error = 'Select a party');
      return;
    }
    final amount = MoneyField.parsePaise(_amountController.text);
    if (amount <= 0) {
      setState(() => _error = 'Enter an amount greater than zero');
      return;
    }
    final allocations = _currentAllocations();
    final validationError = AllocationEngine.validateManual(
      amountPaise: amount,
      openInvoices: _openInvoices,
      allocations: allocations,
    );
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final newDocId = _isEdit
          ? widget.existing!.id
          : ref
              .read(firestoreProvider)
              .collection(FsPaths.txns(firmId))
              .doc()
              .id;

      // Payments aren't legally numbered GST documents, so a simple
      // FY-less timestamp-derived sequence is enough (still user-editable
      // later via the edit flow if a firm wants a specific scheme).
      final number = widget.existing?.number.isNotEmpty == true
          ? widget.existing!.number
          : '${txnTypeConfigs[widget.type]!.numberPrefix}'
              '${DateTime.now().millisecondsSinceEpoch % 100000}';

      final txn = (widget.existing ??
              Txn(id: newDocId, type: widget.type, date: _date))
          .copyWith(
        number: number,
        numberPrefix: txnTypeConfigs[widget.type]!.numberPrefix,
        fy: '',
        date: _date,
        partyId: _partyId!,
        partySnapshot: _partySnapshot ?? const PartySnapshot(),
        accountId: _accountId ?? '',
        mode: _mode,
        refNumber: _refController.text.trim(),
        chequeNo: _mode == PaymentMode.cheque ? _chequeNoController.text.trim() : '',
        chequeDate: _mode == PaymentMode.cheque ? _chequeDate : null,
        chequeStatus: _mode == PaymentMode.cheque
            ? (widget.existing?.chequeStatus ?? ChequeStatus.open)
            : null,
        grandTotalPaise: amount,
        allocations: [
          for (final a in allocations)
            TxnAllocation(
                txnId: a.txnId, txnNumber: a.txnNumber, amountPaise: a.amountPaise),
        ],
        discountGivenPaise: MoneyField.parsePaise(_discountController.text),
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
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final accountsAsync = ref.watch(accountsProvider(firmId));
    final title = _isReceivable ? 'Payment in' : 'Payment out';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit $title' : 'New $title'),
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
          InkWell(
            onTap: () => _pickParty(firmId),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: _isReceivable ? 'Received from' : 'Paid to',
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
              child: Text(_partySnapshot?.name ?? 'Select'),
            ),
          ),
          const SizedBox(height: 12),
          MoneyField(label: 'Amount', controller: _amountController),
          const SizedBox(height: 12),
          accountsAsync.when(
            data: (accounts) => accounts.isEmpty
                ? const Text(
                    'No cash/bank accounts yet — add one from the Accounts screen.')
                : DropdownButtonFormField<String>(
                    value: _accountId,
                    decoration: const InputDecoration(labelText: 'Account'),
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
          DropdownButtonFormField<PaymentMode>(
            value: _mode,
            decoration: const InputDecoration(labelText: 'Mode'),
            items: const [
              DropdownMenuItem(value: PaymentMode.cash, child: Text('Cash')),
              DropdownMenuItem(value: PaymentMode.upi, child: Text('UPI')),
              DropdownMenuItem(value: PaymentMode.card, child: Text('Card')),
              DropdownMenuItem(value: PaymentMode.bank, child: Text('Bank transfer')),
              DropdownMenuItem(value: PaymentMode.cheque, child: Text('Cheque')),
            ],
            onChanged: (v) => setState(() => _mode = v!),
          ),
          if (_mode == PaymentMode.cheque) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _chequeNoController,
              decoration: const InputDecoration(labelText: 'Cheque number'),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _chequeDate ?? _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _chequeDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Cheque date'),
                child: Text(_chequeDate == null
                    ? '—'
                    : '${_chequeDate!.day}/${_chequeDate!.month}/${_chequeDate!.year}'),
              ),
            ),
          ] else
            TextFormField(
              controller: _refController,
              decoration:
                  const InputDecoration(labelText: 'Reference (optional)'),
            ),
          const SizedBox(height: 20),
          if (_partyId != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Allocate against',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: _openInvoices.isEmpty ? null : _autoAllocateFifo,
                  child: const Text('Auto (FIFO)'),
                ),
              ],
            ),
            if (_loadingInvoices) const LinearProgressIndicator(),
            if (!_loadingInvoices && _openInvoices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No open invoices for this party'),
              ),
            for (final inv in _openInvoices)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                          '${inv.txnNumber}  (bal ${Money(inv.balancePaise).plain})'),
                    ),
                    SizedBox(
                      width: 120,
                      child: MoneyField(
                        label: 'Amount',
                        controller: _allocControllers[inv.txnId]!,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            MoneyField(
                label: 'Settlement discount given (optional)',
                controller: _discountController),
          ],
        ],
      ),
    );
  }
}

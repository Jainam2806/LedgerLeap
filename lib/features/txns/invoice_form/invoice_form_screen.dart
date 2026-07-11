import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../core/utils/fy_utils.dart';
import '../../../data/firestore_paths.dart';
import '../../../data/providers.dart';
import '../../../domain/engine/gst/gst_engine.dart';
import '../../../domain/engine/ledger/allocation_engine.dart';
import '../../../domain/models/txn.dart';
import '../../../domain/models/txn_type.dart';
import '../txn_providers.dart';
import 'item_picker_sheet.dart';
import 'line_item_row.dart';
import 'party_picker_sheet.dart';
import 'place_of_supply_field.dart';

/// The single form used by every line-item voucher type (sale, purchase,
/// credit/debit note, quotation, proforma, delivery challan, sale/purchase
/// order). Behavior is driven entirely by [type]'s [TxnTypeConfig].
///
/// Pass [sourceTxn] to pre-fill a brand-new document from a quotation/order/
/// challan being converted (e.g. quotation → sale) — on save this stamps
/// the linkage fields on both documents.
class InvoiceFormScreen extends ConsumerStatefulWidget {
  const InvoiceFormScreen({
    super.key,
    required this.type,
    this.existing,
    this.sourceTxn,
  });

  final TxnType type;
  final Txn? existing;
  final Txn? sourceTxn;

  @override
  ConsumerState<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends ConsumerState<InvoiceFormScreen> {
  late final TxnTypeConfig _config;
  final _numberController = TextEditingController();
  final _descriptionController = TextEditingController();

  PartySnapshot? _partySnapshot;
  String? _partyId;
  DateTime _date = DateTime.now();
  DateTime? _dueDate;
  String? _placeOfSupply;
  num? _billDiscountPct;
  List<TxnLine> _lines = [];

  /// Snapshot of the party's loyalty balance at selection time (not
  /// live-updating) — enough for a redeem cap during invoice entry.
  num _partyLoyaltyPoints = 0;
  final _loyaltyRedeemController = TextEditingController();

  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _config = txnTypeConfigs[widget.type]!;
    final e = widget.existing ?? widget.sourceTxn;
    if (e != null) {
      if (widget.existing != null) {
        _numberController.text = e.number;
      }
      _descriptionController.text = e.description;
      _partyId = e.partyId.isEmpty ? null : e.partyId;
      _partySnapshot = e.partyId.isEmpty ? null : e.partySnapshot;
      _date = widget.existing != null ? e.date : DateTime.now();
      _dueDate = widget.existing != null ? e.dueDate : null;
      _placeOfSupply = e.placeOfSupply.isEmpty ? null : e.placeOfSupply;
      _billDiscountPct = e.billDiscountPct;
      _lines = List.of(e.lines);
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _descriptionController.dispose();
    _loyaltyRedeemController.dispose();
    super.dispose();
  }

  Future<void> _pickParty(String firmId) async {
    final party = await showPartyPicker(context, firmId);
    if (party == null) return;
    setState(() {
      _partyId = party.id;
      _partySnapshot = PartySnapshot(
        name: party.name,
        gstin: party.gstin,
        gstType: party.gstType.name,
        stateCode: party.stateCode,
        phone: party.phone,
        billingAddress: party.billingAddress.display,
        shippingAddress: party.shippingAddress.display,
      );
      _placeOfSupply ??= party.stateCode.isNotEmpty ? party.stateCode : null;
      _partyLoyaltyPoints = party.loyaltyPoints;
    });
  }

  Future<void> _addLine(String firmId, String defaultUnit) async {
    final item = await showItemPicker(context, firmId);
    if (item == null) return;
    final isPurchaseSide =
        widget.type == TxnType.purchase || widget.type == TxnType.debitNote;
    setState(() {
      _lines = [
        ..._lines,
        TxnLine(
          itemId: item.id,
          name: item.name,
          hsn: item.hsn,
          qty: 1,
          unit: item.baseUnit,
          unitsPerBase: 1,
          pricePerUnitPaise:
              isPurchaseSide ? item.purchasePricePaise : item.salePricePaise,
          priceIncludesTax: isPurchaseSide
              ? item.purchasePriceIncludesTax
              : item.salePriceIncludesTax,
          gstRateBp: item.gstRateBp,
          cessRateBp: item.cessRateBp,
          cessPerUnitPaise: item.cessPerUnitPaise,
        ),
      ];
    });
  }

  void _updateLine(int index, TxnLine updated) {
    setState(() {
      final copy = List.of(_lines);
      copy[index] = updated;
      _lines = copy;
    });
  }

  void _removeLine(int index) {
    setState(() {
      final copy = List.of(_lines)..removeAt(index);
      _lines = copy;
    });
  }

  /// (points earned on this sale, points the user asked to redeem capped to
  /// what's available and to the invoice total, rupee value of that
  /// redemption in paise). Only offered on brand-new sale invoices — once
  /// saved, amountSettled may also reflect payment allocations recorded via
  /// TxnWriter, and recomputing loyalty redemption on every edit risks
  /// clobbering that (this form always writes amountSettled from scratch).
  (num earned, num redeemed, int redeemPaise) _loyalty(int grandTotalPaise) {
    final firmId = ref.read(effectiveFirmIdProvider);
    final firm = firmId == null ? null : ref.read(firmProvider(firmId)).valueOrNull;
    final rupeesPerPoint = firm?.settings.loyaltyRupeesPerPoint ?? 0;
    if (rupeesPerPoint <= 0 ||
        widget.type != TxnType.sale ||
        _partyId == null ||
        _isEdit) {
      return (0, 0, 0);
    }
    final earned = (grandTotalPaise / 100 / rupeesPerPoint).floor();
    final requested = num.tryParse(_loyaltyRedeemController.text.trim()) ?? 0;
    final maxByPoints = _partyLoyaltyPoints;
    final maxByValue = grandTotalPaise / 100 / rupeesPerPoint;
    final redeemed = requested.clamp(0, maxByPoints < maxByValue ? maxByPoints : maxByValue);
    final redeemPaise = (redeemed * rupeesPerPoint * 100).round();
    return (earned, redeemed, redeemPaise);
  }

  GstComputation _compute(
    String firmStateCode, {
    bool roundOffEnabled = true,
    bool composition = false,
  }) {
    return GstEngine.compute(
      firmStateCode: firmStateCode,
      placeOfSupply: _placeOfSupply ?? firmStateCode,
      lines: [
        for (final l in _lines)
          GstLineInput(
            qty: l.qty,
            pricePerUnitPaise: l.pricePerUnitPaise,
            priceIncludesTax: l.priceIncludesTax,
            gstRateBp: l.gstRateBp,
            cessRateBp: l.cessRateBp,
            cessPerUnitPaise: l.cessPerUnitPaise,
            discountPct: l.discountPct,
            discountPaise: l.discountPct == null ? l.discountPaise : null,
          ),
      ],
      billDiscountPct: _billDiscountPct,
      roundOffEnabled: roundOffEnabled,
      composition: composition,
    );
  }

  Future<void> _save(String firmId) async {
    if (_config.hasParty && _partyId == null) {
      setState(() => _error = 'Select a party');
      return;
    }
    if (_config.hasLines && _lines.isEmpty) {
      setState(() => _error = 'Add at least one item');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final firm = ref.read(firmProvider(firmId)).valueOrNull;
      final firmStateCode = firm?.stateCode ?? '';
      final computation = _compute(
        firmStateCode,
        roundOffEnabled: firm?.settings.roundOffEnabled ?? true,
        composition: firm?.settings.compositionScheme ?? false,
      );
      final fy = FyUtils.fyOf(_date,
          fyStartMonth: firm?.settings.fyStartMonth ?? 4);

      final finalLines = [
        for (var i = 0; i < _lines.length; i++)
          _lines[i].copyWith(
            taxableValuePaise: computation.lines[i].taxableValuePaise,
            cgstPaise: computation.lines[i].cgstPaise,
            sgstPaise: computation.lines[i].sgstPaise,
            igstPaise: computation.lines[i].igstPaise,
            cessPaise: computation.lines[i].cessPaise,
            discountPaise: computation.lines[i].discountPaise,
          ),
      ];

      String number = _numberController.text.trim();
      if (number.isEmpty) {
        final prefix = firm?.settings.invoicePrefixes[widget.type.id] ??
            _config.numberPrefix;
        final next = await ref
            .read(txnRepoProvider)
            .nextNumber(firmId, widget.type, fy);
        number = '$prefix$next';
      }

      final (loyaltyEarned, loyaltyRedeemed, loyaltyRedeemPaise) =
          _loyalty(computation.grandTotalPaise);
      // Edits preserve whatever amountSettled already reflects (including
      // payment allocations recorded separately via TxnWriter); only a
      // brand-new invoice starts from the loyalty-redemption discount.
      final amountSettledPaise =
          _isEdit ? widget.existing!.amountSettledPaise : loyaltyRedeemPaise;

      final status = _config.settleable
          ? settlementStatusOf(
              grandTotalPaise: computation.grandTotalPaise,
              amountSettledPaise: amountSettledPaise,
            ).name
          : 'open';

      final newDocId = _isEdit
          ? widget.existing!.id
          : ref
              .read(firestoreProvider)
              .collection(FsPaths.txns(firmId))
              .doc()
              .id;

      final txn = (widget.existing ??
              Txn(id: newDocId, type: widget.type, date: _date))
          .copyWith(
        number: number,
        numberPrefix: firm?.settings.invoicePrefixes[widget.type.id] ??
            _config.numberPrefix,
        fy: fy,
        date: _date,
        dueDate: _dueDate,
        partyId: _config.hasParty ? (_partyId ?? '') : '',
        partySnapshot: _partySnapshot ?? const PartySnapshot(),
        placeOfSupply: _placeOfSupply ?? firmStateCode,
        isInterState: computation.isInterState,
        lines: finalLines,
        taxSummary: computation.taxSummary,
        subtotalPaise: computation.subtotalPaise,
        itemDiscountPaise: computation.itemDiscountPaise,
        billDiscountPct: _billDiscountPct,
        billDiscountPaise: computation.billDiscountPaise,
        taxableTotalPaise: computation.taxableTotalPaise,
        taxTotalPaise: computation.taxTotalPaise,
        roundOffPaise: computation.roundOffPaise,
        grandTotalPaise: computation.grandTotalPaise,
        status: status,
        amountSettledPaise: amountSettledPaise,
        receivedNowPaise: _isEdit ? widget.existing!.receivedNowPaise : loyaltyRedeemPaise,
        loyaltyPointsEarned: _isEdit ? widget.existing!.loyaltyPointsEarned : loyaltyEarned,
        loyaltyPointsRedeemed:
            _isEdit ? widget.existing!.loyaltyPointsRedeemed : loyaltyRedeemed,
        description: _descriptionController.text.trim(),
        sourceTxnId: widget.sourceTxn?.id ?? widget.existing?.sourceTxnId ?? '',
        sourceTxnType:
            widget.sourceTxn?.type.id ?? widget.existing?.sourceTxnType ?? '',
      );

      final writer = ref.read(txnWriterProvider);
      if (_isEdit) {
        await writer.update(
            firmId: firmId, oldTxn: widget.existing!, newTxn: txn);
      } else {
        await writer.create(firmId: firmId, txn: txn);
        if (widget.sourceTxn != null) {
          await ref
              .read(firestoreProvider)
              .doc(FsPaths.txn(firmId, widget.sourceTxn!.id))
              .update({'convertedToTxnId': txn.id});
        }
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
    final firm = ref.watch(firmProvider(firmId)).valueOrNull;
    final firmStateCode = firm?.stateCode ?? '';
    final computation = _compute(
      firmStateCode,
      roundOffEnabled: firm?.settings.roundOffEnabled ?? true,
      composition: firm?.settings.compositionScheme ?? false,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit
            ? 'Edit ${_config.title}'
            : 'New ${_config.title}'),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => _save(firmId),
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
          if (_config.hasParty) ...[
            InkWell(
              onTap: () => _pickParty(firmId),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: widget.type == TxnType.purchase ||
                          widget.type == TxnType.purchaseOrder ||
                          widget.type == TxnType.debitNote
                      ? 'Supplier'
                      : 'Customer',
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                child: Text(_partySnapshot?.name ?? 'Select'),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _numberController,
                  decoration: const InputDecoration(labelText: 'Number'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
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
                    child: Text(
                        '${_date.day}/${_date.month}/${_date.year}'),
                  ),
                ),
              ),
            ],
          ),
          if (_config.settleable) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Due date (optional)'),
                child: Text(_dueDate == null
                    ? '—'
                    : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'),
              ),
            ),
          ],
          if (_config.hasParty) ...[
            const SizedBox(height: 12),
            PlaceOfSupplyField(
              value: _placeOfSupply,
              onChanged: (v) => setState(() => _placeOfSupply = v),
            ),
          ],
          if (_config.hasLines) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () => _addLine(firmId, 'PCS'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add item'),
                ),
              ],
            ),
            for (var i = 0; i < _lines.length; i++)
              LineItemRow(
                key: ValueKey('${_lines[i].itemId}_$i'),
                line: _lines[i],
                computed: computation.lines[i],
                onChanged: (updated) => _updateLine(i, updated),
                onRemove: () => _removeLine(i),
              ),
            if (_lines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No items added yet')),
              ),
          ],
          if (!_isEdit &&
              widget.type == TxnType.sale &&
              _partyId != null &&
              (firm?.settings.loyaltyRupeesPerPoint ?? 0) > 0) ...[
            const SizedBox(height: 16),
            _LoyaltySection(
              availablePoints: _partyLoyaltyPoints,
              loyalty: _loyalty(computation.grandTotalPaise),
              redeemController: _loyaltyRedeemController,
              onChanged: () => setState(() {}),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: 20),
          _TotalsCard(
            computation: computation,
            billDiscountPct: _billDiscountPct,
            onBillDiscountChanged: (v) => setState(() => _billDiscountPct = v),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _LoyaltySection extends StatelessWidget {
  const _LoyaltySection({
    required this.availablePoints,
    required this.loyalty,
    required this.redeemController,
    required this.onChanged,
  });

  final num availablePoints;
  final (num earned, num redeemed, int redeemPaise) loyalty;
  final TextEditingController redeemController;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final (earned, redeemed, redeemPaise) = loyalty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Loyalty points',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text('Available: $availablePoints · Earns $earned on this sale'),
            const SizedBox(height: 8),
            TextFormField(
              controller: redeemController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Redeem points'),
              onChanged: (_) => onChanged(),
            ),
            if (redeemed > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Discount: ${Money(redeemPaise).plain}'),
              ),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.computation,
    required this.billDiscountPct,
    required this.onBillDiscountChanged,
  });

  final GstComputation computation;
  final num? billDiscountPct;
  final ValueChanged<num?> onBillDiscountChanged;

  @override
  Widget build(BuildContext context) {
    final rowStyle = Theme.of(context).textTheme.bodyMedium;
    final totalStyle = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);

    Widget row(String label, String value, {TextStyle? style}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: style ?? rowStyle),
              Text(value, style: style ?? rowStyle),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: billDiscountPct?.toString() ?? '',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Bill discount %'),
                    onChanged: (v) => onBillDiscountChanged(num.tryParse(v)),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            row('Subtotal', Money(computation.subtotalPaise).plain),
            if (computation.itemDiscountPaise > 0)
              row('Item discounts', '−${Money(computation.itemDiscountPaise).plain}'),
            if (computation.billDiscountPaise > 0)
              row('Bill discount', '−${Money(computation.billDiscountPaise).plain}'),
            row('Taxable value', Money(computation.taxableTotalPaise).plain),
            for (final t in computation.taxSummary) ...[
              if (t.cgstPaise > 0)
                row('CGST @ ${t.gstRateBp / 200}%',
                    Money(t.cgstPaise).plain),
              if (t.sgstPaise > 0)
                row('SGST @ ${t.gstRateBp / 200}%',
                    Money(t.sgstPaise).plain),
              if (t.igstPaise > 0)
                row('IGST @ ${t.gstRateBp / 100}%',
                    Money(t.igstPaise).plain),
              if (t.cessPaise > 0) row('Cess', Money(t.cessPaise).plain),
            ],
            if (computation.roundOffPaise != 0)
              row('Round off', Money(computation.roundOffPaise).plain),
            const Divider(height: 24),
            row('Total', Money(computation.grandTotalPaise).plain,
                style: totalStyle),
          ],
        ),
      ),
    );
  }
}

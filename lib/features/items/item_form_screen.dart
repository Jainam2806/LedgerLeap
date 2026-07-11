import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/gst_rates.dart';
import '../../core/constants/units.dart';
import '../../core/money/money.dart';
import '../../core/widgets/money_field.dart';
import '../../data/providers.dart';
import '../../domain/models/item.dart';

/// Create or edit an item. Pass [existing] to edit; omit to create.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.existing});

  final Item? existing;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final TextEditingController _hsn;
  late final TextEditingController _category;
  late final TextEditingController _salePrice;
  late final TextEditingController _wholesalePrice;
  late final TextEditingController _wholesaleMinQty;
  late final TextEditingController _purchasePrice;
  late final TextEditingController _openingStock;
  late final TextEditingController _openingStockRate;
  late final TextEditingController _minStock;
  late final TextEditingController _secondaryUnit;
  late final TextEditingController _conversionRate;

  late ItemType _type;
  late String _baseUnit;
  late int _gstRateBp;
  late bool _salePriceIncludesTax;
  late bool _purchasePriceIncludesTax;
  late bool _batchTrackingEnabled;
  bool _showWholesale = false;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final i = widget.existing;
    _name = TextEditingController(text: i?.name ?? '');
    _code = TextEditingController(text: i?.code ?? '');
    _hsn = TextEditingController(text: i?.hsn ?? '');
    _category = TextEditingController(text: i?.categoryName ?? '');
    _salePrice = TextEditingController(
        text: i == null || i.salePricePaise == 0
            ? ''
            : Money(i.salePricePaise).plain);
    _wholesalePrice = TextEditingController(
        text: i == null || i.wholesalePricePaise == 0
            ? ''
            : Money(i.wholesalePricePaise).plain);
    _wholesaleMinQty = TextEditingController(
        text: i == null || i.wholesaleMinQty == 0
            ? ''
            : i.wholesaleMinQty.toString());
    _purchasePrice = TextEditingController(
        text: i == null || i.purchasePricePaise == 0
            ? ''
            : Money(i.purchasePricePaise).plain);
    _openingStock = TextEditingController(
        text: i == null || i.openingStock == 0 ? '' : i.openingStock.toString());
    _openingStockRate = TextEditingController(
        text: i == null || i.openingStockRatePaise == 0
            ? ''
            : Money(i.openingStockRatePaise).plain);
    _minStock = TextEditingController(
        text: i == null || i.minStock == 0 ? '' : i.minStock.toString());
    _secondaryUnit = TextEditingController(text: i?.secondaryUnit ?? '');
    _conversionRate = TextEditingController(
        text: i == null || i.conversionRate == 1
            ? ''
            : i.conversionRate.toString());

    _type = i?.type ?? ItemType.product;
    _baseUnit = i?.baseUnit ?? Units.common.first;
    _gstRateBp = i?.gstRateBp ?? 0;
    _salePriceIncludesTax = i?.salePriceIncludesTax ?? false;
    _purchasePriceIncludesTax = i?.purchasePriceIncludesTax ?? false;
    _batchTrackingEnabled = i?.batchTrackingEnabled ?? false;
    _showWholesale = (i?.wholesalePricePaise ?? 0) > 0;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _hsn.dispose();
    _category.dispose();
    _salePrice.dispose();
    _wholesalePrice.dispose();
    _wholesaleMinQty.dispose();
    _purchasePrice.dispose();
    _openingStock.dispose();
    _openingStockRate.dispose();
    _minStock.dispose();
    _secondaryUnit.dispose();
    _conversionRate.dispose();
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
      final item = (widget.existing ?? const Item(id: '', name: '')).copyWith(
        name: _name.text.trim(),
        type: _type,
        code: _code.text.trim(),
        hsn: _hsn.text.trim(),
        categoryName: _category.text.trim(),
        baseUnit: _baseUnit,
        secondaryUnit: _secondaryUnit.text.trim(),
        conversionRate: num.tryParse(_conversionRate.text.trim()) ?? 1,
        salePricePaise: MoneyField.parsePaise(_salePrice.text),
        salePriceIncludesTax: _salePriceIncludesTax,
        wholesalePricePaise: _showWholesale
            ? MoneyField.parsePaise(_wholesalePrice.text)
            : 0,
        wholesaleMinQty: _showWholesale
            ? (num.tryParse(_wholesaleMinQty.text.trim()) ?? 0)
            : 0,
        purchasePricePaise: MoneyField.parsePaise(_purchasePrice.text),
        purchasePriceIncludesTax: _purchasePriceIncludesTax,
        gstRateBp: _gstRateBp,
        openingStock: _type == ItemType.product
            ? (num.tryParse(_openingStock.text.trim()) ?? 0)
            : 0,
        openingStockRatePaise: _type == ItemType.product
            ? MoneyField.parsePaise(_openingStockRate.text)
            : 0,
        minStock: _type == ItemType.product
            ? (num.tryParse(_minStock.text.trim()) ?? 0)
            : 0,
        batchTrackingEnabled:
            _type == ItemType.product && _batchTrackingEnabled,
      );

      final repo = ref.read(itemRepoProvider);
      if (_isEdit) {
        await repo.update(firmId, widget.existing!, item);
      } else {
        await repo.create(firmId, item);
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
            'This item will no longer appear in pickers, but past '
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
          .read(itemRepoProvider)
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
    final isProduct = _type == ItemType.product;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit item' : 'New item'),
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
            SegmentedButton<ItemType>(
              segments: const [
                ButtonSegment(value: ItemType.product, label: Text('Product')),
                ButtonSegment(value: ItemType.service, label: Text('Service')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Item name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _code,
                    decoration:
                        const InputDecoration(labelText: 'Barcode / SKU'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _hsn,
                    decoration: InputDecoration(
                        labelText: isProduct ? 'HSN code' : 'SAC code'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(labelText: 'Category (optional)'),
            ),
            const SizedBox(height: 20),
            const Text('Pricing & tax',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            MoneyField(label: 'Sale price', controller: _salePrice),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _salePriceIncludesTax,
              onChanged: (v) =>
                  setState(() => _salePriceIncludesTax = v ?? false),
              title: const Text('Sale price includes GST'),
            ),
            MoneyField(label: 'Purchase price', controller: _purchasePrice),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _purchasePriceIncludesTax,
              onChanged: (v) =>
                  setState(() => _purchasePriceIncludesTax = v ?? false),
              title: const Text('Purchase price includes GST'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _gstRateBp,
              decoration: const InputDecoration(labelText: 'GST rate'),
              items: [
                for (final bp in GstRates.slabsBp)
                  DropdownMenuItem(value: bp, child: Text(GstRates.label(bp))),
              ],
              onChanged: (v) => setState(() => _gstRateBp = v!),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Set a separate wholesale price'),
              value: _showWholesale,
              onChanged: (v) => setState(() => _showWholesale = v),
            ),
            if (_showWholesale) ...[
              MoneyField(
                  label: 'Wholesale price', controller: _wholesalePrice),
              TextFormField(
                controller: _wholesaleMinQty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Minimum qty for wholesale price'),
              ),
            ],
            if (isProduct) ...[
              const SizedBox(height: 20),
              const Text('Units & stock',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _baseUnit,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: [
                  for (final u in Units.common)
                    DropdownMenuItem(value: u, child: Text(u)),
                ],
                onChanged: (v) => setState(() => _baseUnit = v!),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _secondaryUnit,
                      decoration: const InputDecoration(
                          labelText: 'Secondary unit (optional)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _conversionRate,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText: '1 secondary = ? $_baseUnit'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!_isEdit) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _openingStock,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Opening stock'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MoneyField(
                        label: 'Rate per unit',
                        controller: _openingStockRate,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _minStock,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Low stock alert at'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _batchTrackingEnabled,
                onChanged: (v) =>
                    setState(() => _batchTrackingEnabled = v ?? false),
                title: const Text('Track batch numbers & expiry'),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

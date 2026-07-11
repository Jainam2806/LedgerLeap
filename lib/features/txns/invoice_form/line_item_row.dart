import 'package:flutter/material.dart';

import '../../../core/money/money.dart';
import '../../../core/widgets/money_field.dart';
import '../../../domain/engine/gst/gst_engine.dart';
import '../../../domain/models/txn.dart';

/// One editable line in the invoice form: qty, price, discount%, with a
/// live-computed taxable/tax/total readout driven by the parent's
/// [GstEngine] pass (never recomputed independently, so the row always
/// matches what gets saved).
class LineItemRow extends StatefulWidget {
  const LineItemRow({
    super.key,
    required this.line,
    required this.computed,
    required this.onChanged,
    required this.onRemove,
  });

  final TxnLine line;
  final GstLineResult computed;
  final ValueChanged<TxnLine> onChanged;
  final VoidCallback onRemove;

  @override
  State<LineItemRow> createState() => _LineItemRowState();
}

class _LineItemRowState extends State<LineItemRow> {
  late final TextEditingController _qty;
  late final TextEditingController _price;
  late final TextEditingController _discountPct;

  @override
  void initState() {
    super.initState();
    _qty = TextEditingController(text: _trimNum(widget.line.qty));
    _price = TextEditingController(text: Money(widget.line.pricePerUnitPaise).plain);
    _discountPct =
        TextEditingController(text: widget.line.discountPct?.toString() ?? '');
  }

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    _discountPct.dispose();
    super.dispose();
  }

  static String _trimNum(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  void _emit() {
    widget.onChanged(widget.line.copyWith(
      qty: num.tryParse(_qty.text.trim()) ?? widget.line.qty,
      pricePerUnitPaise: MoneyField.parsePaise(_price.text),
      discountPct: _discountPct.text.trim().isEmpty
          ? null
          : num.tryParse(_discountPct.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.line.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: widget.onRemove,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (widget.line.hsn.isNotEmpty)
              Text('HSN ${widget.line.hsn}',
                  style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qty,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        InputDecoration(labelText: 'Qty (${widget.line.unit})'),
                    onChanged: (_) => _emit(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: MoneyField(
                      label: 'Price/unit', controller: _price, onChanged: (_) => _emit()),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _discountPct,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Disc %'),
                    onChanged: (_) => _emit(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Taxable ${Money(widget.computed.taxableValuePaise).plain}'
                  ' · Tax ${Money(widget.computed.taxPaise).plain}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  Money(widget.computed.totalPaise).plain,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

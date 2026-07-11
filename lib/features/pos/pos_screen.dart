import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../core/utils/fy_utils.dart';
import '../../data/firestore_paths.dart';
import '../../data/providers.dart';
import '../../domain/engine/gst/gst_engine.dart';
import '../../domain/models/item.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../txns/txn_providers.dart';
import 'barcode_scanner_screen.dart';

/// Quick-billing screen: tap items (or scan a barcode) to build a cash-sale
/// cart, then check out in one step. Always creates a `sale` invoice with
/// no party required (walk-in customer) and the full amount received now.
class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  final Map<String, int> _cartQty = {}; // itemId -> qty
  String _query = '';
  bool _checkingOut = false;

  Future<void> _scan(String firmId) async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (code == null) return;
    final item = await ref.read(itemRepoProvider).findByCode(firmId, code);
    if (item == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No item found for code "$code"')));
      }
      return;
    }
    setState(() => _cartQty[item.id] = (_cartQty[item.id] ?? 0) + 1);
  }

  GstComputation _computeCart(List<Item> items, String firmStateCode) {
    final lines = <GstLineInput>[];
    for (final entry in _cartQty.entries) {
      if (entry.value <= 0) continue;
      final item = items.firstWhere((i) => i.id == entry.key, orElse: () => const Item(id: '', name: ''));
      if (item.id.isEmpty) continue;
      lines.add(GstLineInput(
        qty: entry.value,
        pricePerUnitPaise: item.salePricePaise,
        priceIncludesTax: item.salePriceIncludesTax,
        gstRateBp: item.gstRateBp,
        cessRateBp: item.cessRateBp,
        cessPerUnitPaise: item.cessPerUnitPaise,
      ));
    }
    return GstEngine.compute(
      firmStateCode: firmStateCode,
      placeOfSupply: firmStateCode,
      lines: lines,
    );
  }

  Future<void> _checkout(String firmId, List<Item> items, String firmStateCode) async {
    if (_cartQty.values.every((q) => q <= 0)) return;
    setState(() => _checkingOut = true);
    try {
      final firm = ref.read(firmProvider(firmId)).valueOrNull;
      final computation = _computeCart(items, firmStateCode);
      final now = DateTime.now();
      final fy = FyUtils.fyOf(now, fyStartMonth: firm?.settings.fyStartMonth ?? 4);

      final cartItems = _cartQty.entries
          .where((e) => e.value > 0)
          .map((e) => items.firstWhere((i) => i.id == e.key))
          .toList();
      final lines = <TxnLine>[
        for (var i = 0; i < cartItems.length; i++)
          TxnLine(
            itemId: cartItems[i].id,
            name: cartItems[i].name,
            hsn: cartItems[i].hsn,
            qty: _cartQty[cartItems[i].id]!,
            unit: cartItems[i].baseUnit,
            pricePerUnitPaise: cartItems[i].salePricePaise,
            priceIncludesTax: cartItems[i].salePriceIncludesTax,
            gstRateBp: cartItems[i].gstRateBp,
            cessRateBp: cartItems[i].cessRateBp,
            cessPerUnitPaise: cartItems[i].cessPerUnitPaise,
            taxableValuePaise: computation.lines[i].taxableValuePaise,
            cgstPaise: computation.lines[i].cgstPaise,
            sgstPaise: computation.lines[i].sgstPaise,
            igstPaise: computation.lines[i].igstPaise,
            cessPaise: computation.lines[i].cessPaise,
          ),
      ];

      final docId =
          ref.read(firestoreProvider).collection(FsPaths.txns(firmId)).doc().id;
      final prefix = firm?.settings.invoicePrefixes[TxnType.sale.id] ??
          txnTypeConfigs[TxnType.sale]!.numberPrefix;
      final next = await ref.read(txnRepoProvider).nextNumber(firmId, TxnType.sale, fy);

      final txn = Txn(
        id: docId,
        type: TxnType.sale,
        number: '$prefix$next',
        numberPrefix: prefix,
        fy: fy,
        date: now,
        placeOfSupply: firmStateCode,
        isInterState: computation.isInterState,
        lines: lines,
        taxSummary: computation.taxSummary,
        subtotalPaise: computation.subtotalPaise,
        taxableTotalPaise: computation.taxableTotalPaise,
        taxTotalPaise: computation.taxTotalPaise,
        roundOffPaise: computation.roundOffPaise,
        grandTotalPaise: computation.grandTotalPaise,
        receivedNowPaise: computation.grandTotalPaise,
        amountSettledPaise: computation.grandTotalPaise,
        status: 'paid',
        description: 'POS sale',
      );

      await ref.read(txnWriterProvider).create(firmId: firmId, txn: txn);
      setState(() => _cartQty.clear());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Sale ${txn.number} recorded')));
      }
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final firm = ref.watch(firmProvider(firmId)).valueOrNull;
    final itemsAsync = ref.watch(itemsProvider(firmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick sale'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => _scan(firmId),
          ),
        ],
      ),
      body: itemsAsync.when(
        data: (items) {
          final filtered = _query.isEmpty
              ? items
              : items.where((i) => i.name.toLowerCase().contains(_query)).toList();
          final firmStateCode = firm?.stateCode ?? '';
          final computation = _computeCart(items, firmStateCode);
          final cartCount = _cartQty.values.fold<int>(0, (a, b) => a + b);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search items',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final item = filtered[i];
                    final qty = _cartQty[item.id] ?? 0;
                    return Card(
                      color: qty > 0
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: InkWell(
                        onTap: qty == 0
                            ? () => setState(() => _cartQty[item.id] = 1)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(item.name,
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(Money(item.salePricePaise).plain),
                                  if (qty > 0)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(qty == 1
                                              ? Icons.delete_outline
                                              : Icons.remove_circle_outline),
                                          iconSize: 20,
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          onPressed: () => setState(() {
                                            if (qty <= 1) {
                                              _cartQty.remove(item.id);
                                            } else {
                                              _cartQty[item.id] = qty - 1;
                                            }
                                          }),
                                        ),
                                        Text('$qty',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        IconButton(
                                          icon: const Icon(
                                              Icons.add_circle_outline),
                                          iconSize: 20,
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          onPressed: () => setState(
                                              () => _cartQty[item.id] =
                                                  qty + 1),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (cartCount > 0)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, -2)),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$cartCount item(s)'),
                              Text(Money(computation.grandTotalPaise).plain,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 18)),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: _checkingOut
                              ? null
                              : () => _checkout(firmId, items, firmStateCode),
                          child: _checkingOut
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Charge'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load items: $e')),
      ),
    );
  }
}

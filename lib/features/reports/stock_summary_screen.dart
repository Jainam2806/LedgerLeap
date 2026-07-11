import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/item.dart';
import '../items/item_form_screen.dart';
import '../txns/txn_providers.dart';

/// Current quantity and value on hand for every product, valued at
/// purchase price (a simple current-cost view — full weighted-average
/// costing lives in the P&L's bill-wise profit calculation).
class StockSummaryScreen extends ConsumerWidget {
  const StockSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final itemsAsync = ref.watch(itemsProvider(firmId));

    return Scaffold(
      appBar: AppBar(title: const Text('Stock summary')),
      body: itemsAsync.when(
        data: (items) {
          final products = items.where((i) => i.type == ItemType.product).toList()
            ..sort((a, b) => a.name.compareTo(b.name));
          if (products.isEmpty) {
            return const Center(child: Text('No products yet'));
          }
          final totalValue = products.fold<int>(
              0, (a, i) => a + (i.stockQty * i.purchasePricePaise).round());
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total stock value'),
                        Text(Money(totalValue).plain,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = products[i];
                    final value =
                        (item.stockQty * item.purchasePricePaise).round();
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text(
                          '${item.stockQty} ${item.baseUnit}${item.isLowStock ? ' · Low stock' : ''}'),
                      trailing: Text(Money(value).plain),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ItemFormScreen(existing: item)),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
      ),
    );
  }
}

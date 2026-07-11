import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/item.dart';
import '../txns/txn_providers.dart';
import 'item_form_screen.dart';

class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({super.key});

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final itemsAsync = ref.watch(itemsProvider(firmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ItemFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: itemsAsync.when(
        data: (items) {
          final filtered = _query.isEmpty
              ? items
              : items
                  .where((i) =>
                      i.name.toLowerCase().contains(_query) ||
                      i.code.toLowerCase().contains(_query))
                  .toList();
          if (filtered.isEmpty) {
            return Center(
              child: Text(items.isEmpty
                  ? 'No items yet. Tap + to add one.'
                  : 'No matches for "$_query"'),
            );
          }
          return ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) => _ItemTile(item: filtered[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load items: $e')),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: item.type == ItemType.service
            ? scheme.tertiaryContainer
            : scheme.primaryContainer,
        child: Icon(
          item.type == ItemType.service
              ? Icons.design_services_outlined
              : Icons.inventory_2_outlined,
          size: 20,
        ),
      ),
      title: Text(item.name),
      subtitle: Text(
        item.type == ItemType.product
            ? '${item.stockQty} ${item.baseUnit} in stock'
            : 'Service',
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            Money(item.salePricePaise).plain,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (item.isLowStock)
            Text('Low stock', style: TextStyle(color: scheme.error, fontSize: 12)),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ItemFormScreen(existing: item)),
      ),
    );
  }
}

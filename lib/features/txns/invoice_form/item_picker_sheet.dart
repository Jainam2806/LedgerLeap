import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../domain/models/item.dart';
import '../../items/item_form_screen.dart';
import '../txn_providers.dart';

/// Modal picker returning an [Item], with inline "create new" support.
Future<Item?> showItemPicker(BuildContext context, String firmId) {
  return showModalBottomSheet<Item>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ItemPickerSheet(firmId: firmId),
  );
}

class _ItemPickerSheet extends ConsumerStatefulWidget {
  const _ItemPickerSheet({required this.firmId});
  final String firmId;

  @override
  ConsumerState<_ItemPickerSheet> createState() => _ItemPickerSheetState();
}

class _ItemPickerSheetState extends ConsumerState<_ItemPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemsProvider(widget.firmId));
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search items or scan barcode',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: itemsAsync.when(
              data: (items) {
                final filtered = _query.isEmpty
                    ? items
                    : items
                        .where((i) =>
                            i.name.toLowerCase().contains(_query) ||
                            i.code.toLowerCase().contains(_query))
                        .toList();
                return ListView.builder(
                  controller: scrollController,
                  itemCount: filtered.length + 1,
                  itemBuilder: (context, i) {
                    if (i == filtered.length) {
                      return ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Create new item'),
                        onTap: () async {
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute(
                                builder: (_) => const ItemFormScreen()),
                          );
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      );
                    }
                    final item = filtered[i];
                    return ListTile(
                      title: Text(item.name),
                      subtitle: item.type == ItemType.product
                          ? Text('${item.stockQty} ${item.baseUnit} in stock')
                          : const Text('Service'),
                      trailing: Text(Money(item.salePricePaise).plain),
                      onTap: () => Navigator.of(context).pop(item),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

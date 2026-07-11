import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/models/recurring.dart';

final _recurringListProvider =
    StreamProvider.family.autoDispose<List<RecurringInvoice>, String>(
        (ref, firmId) => ref.watch(recurringRepoProvider).watchAll(firmId));

class RecurringListScreen extends ConsumerWidget {
  const RecurringListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final listAsync = ref.watch(_recurringListProvider(firmId));

    return Scaffold(
      appBar: AppBar(title: const Text('Recurring invoices')),
      body: listAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No recurring invoices yet. Open a sale invoice and use '
                  '"Make recurring" to schedule one.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = list[i];
              return ListTile(
                title: Text(r.partyName.isEmpty ? 'Recurring invoice' : r.partyName),
                subtitle: Text(
                    '${r.frequency.name} · next: ${r.nextRunDate.day}/${r.nextRunDate.month}/${r.nextRunDate.year}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: r.active,
                      onChanged: (v) => ref
                          .read(recurringRepoProvider)
                          .setActive(firmId, r.id, v),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          ref.read(recurringRepoProvider).delete(firmId, r.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
      ),
    );
  }
}

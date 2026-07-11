import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../txns/txn_providers.dart';

/// Lists payment-in/out, expense, and transfer docs — simpler voucher types
/// with no line items, edited directly (no separate detail screen).
class SimpleTxnListScreen extends ConsumerWidget {
  const SimpleTxnListScreen({
    super.key,
    required this.type,
    required this.title,
    required this.formBuilder,
  });

  final TxnType type;
  final String title;
  final Widget Function(Txn? existing) formBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final txnsAsync =
        ref.watch(txnsByTypeProvider((firmId: firmId, type: type)));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => formBuilder(null)),
        ),
        child: const Icon(Icons.add),
      ),
      body: txnsAsync.when(
        data: (txns) {
          if (txns.isEmpty) {
            return Center(
                child: Text('No ${title.toLowerCase()} yet. Tap + to add.'));
          }
          return ListView.separated(
            itemCount: txns.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final txn = txns[i];
              return ListTile(
                title: Text(_subtitleFor(txn)),
                subtitle: Text(
                    '${txn.number} · ${txn.date.day}/${txn.date.month}/${txn.date.year}'),
                trailing: Text(
                  Money(txn.grandTotalPaise).plain,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => formBuilder(txn)),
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

  String _subtitleFor(Txn txn) => switch (txn.type) {
        TxnType.paymentIn || TxnType.paymentOut =>
          txn.partySnapshot.name.isNotEmpty ? txn.partySnapshot.name : '—',
        TxnType.expense =>
          txn.expenseCategoryName.isNotEmpty ? txn.expenseCategoryName : 'Expense',
        TxnType.transfer => 'Transfer',
        _ => txn.number,
      };
}

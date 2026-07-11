import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import 'invoice_form/invoice_form_screen.dart';
import 'txn_detail_screen.dart';
import 'txn_providers.dart';

/// Lists all transactions of one voucher [type].
class TxnListScreen extends ConsumerWidget {
  const TxnListScreen({super.key, required this.type});

  final TxnType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    final config = txnTypeConfigs[type]!;
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final txnsAsync =
        ref.watch(txnsByTypeProvider((firmId: firmId, type: type)));

    return Scaffold(
      appBar: AppBar(title: Text('${config.title}s')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => InvoiceFormScreen(type: type)),
        ),
        child: const Icon(Icons.add),
      ),
      body: txnsAsync.when(
        data: (txns) {
          if (txns.isEmpty) {
            return Center(
              child: Text('No ${config.title.toLowerCase()}s yet. '
                  'Tap + to create one.'),
            );
          }
          return ListView.separated(
            itemCount: txns.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) => _TxnTile(txn: txns[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
      ),
    );
  }
}

class _TxnTile extends StatelessWidget {
  const _TxnTile({required this.txn});

  final Txn txn;

  Color? _statusColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (txn.status) {
      'paid' || 'closed' => Colors.green.shade700,
      'partial' => Colors.orange.shade800,
      'unpaid' => scheme.error,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(txn.number),
      subtitle: Text(
        '${txn.partySnapshot.name.isNotEmpty ? txn.partySnapshot.name : '—'} '
        '· ${txn.date.day}/${txn.date.month}/${txn.date.year}',
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            Money(txn.grandTotalPaise).plain,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            txn.status,
            style: TextStyle(color: _statusColor(context), fontSize: 12),
          ),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TxnDetailScreen(txn: txn)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/party.dart';
import '../../domain/models/txn.dart';
import '../txns/txn_detail_screen.dart';

/// Aging breakdown (not due / 1-30 / 31-60 / 61-90 / 90+ days overdue) of
/// one party's open sale invoices or purchase bills.
class PartyAgingScreen extends ConsumerStatefulWidget {
  const PartyAgingScreen({super.key, required this.party, required this.receivable});

  final Party party;

  /// true = the party's open sale invoices; false = open purchase bills.
  final bool receivable;

  @override
  ConsumerState<PartyAgingScreen> createState() => _PartyAgingScreenState();
}

class _PartyAgingScreenState extends ConsumerState<PartyAgingScreen> {
  List<Txn> _openTxns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;
    final txns = await ref.read(txnRepoProvider).openInvoicesOf(
          firmId,
          widget.party.id,
          receivable: widget.receivable,
        );
    if (mounted) {
      setState(() {
        _openTxns = txns;
        _loading = false;
      });
    }
  }

  int _daysOverdue(Txn t) {
    final due = t.dueDate ?? t.date;
    return DateTime.now().difference(due).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final buckets = <String, List<Txn>>{
      'Not yet due': [],
      '1-30 days': [],
      '31-60 days': [],
      '61-90 days': [],
      '90+ days': [],
    };
    for (final t in _openTxns) {
      final days = _daysOverdue(t);
      final key = days <= 0
          ? 'Not yet due'
          : days <= 30
              ? '1-30 days'
              : days <= 60
                  ? '31-60 days'
                  : days <= 90
                      ? '61-90 days'
                      : '90+ days';
      buckets[key]!.add(t);
    }
    final total = _openTxns.fold<int>(0, (a, t) => a + t.balancePaise);

    return Scaffold(
      appBar: AppBar(title: Text(widget.party.name)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _openTxns.isEmpty
              ? const Center(child: Text('No open invoices'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total outstanding'),
                            Text(Money(total).plain,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final entry in buckets.entries)
                      if (entry.value.isNotEmpty) ...[
                        Text(entry.key,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        for (final t in entry.value)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(t.number),
                            subtitle: Text(
                                '${t.date.day}/${t.date.month}/${t.date.year}'),
                            trailing: Text(Money(t.balancePaise).plain),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => TxnDetailScreen(txn: t)),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                  ],
                ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/party.dart';
import '../txns/txn_providers.dart';
import 'party_aging_screen.dart';

/// Two tabs: parties who owe the firm money (receivables) and parties the
/// firm owes money to (payables), each tappable into an aging breakdown.
class ReceivablesScreen extends ConsumerWidget {
  const ReceivablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final partiesAsync = ref.watch(partiesProvider(firmId));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Receivables & Payables'),
          bottom: const TabBar(tabs: [
            Tab(text: "You'll get"),
            Tab(text: "You'll give"),
          ]),
        ),
        body: partiesAsync.when(
          data: (parties) {
            final receivables = parties.where((p) => p.currentBalancePaise > 0).toList()
              ..sort((a, b) => b.currentBalancePaise.compareTo(a.currentBalancePaise));
            final payables = parties.where((p) => p.currentBalancePaise < 0).toList()
              ..sort((a, b) => a.currentBalancePaise.compareTo(b.currentBalancePaise));
            return TabBarView(
              children: [
                _PartyBalanceList(parties: receivables, receivable: true),
                _PartyBalanceList(parties: payables, receivable: false),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load: $e')),
        ),
      ),
    );
  }
}

class _PartyBalanceList extends StatelessWidget {
  const _PartyBalanceList({required this.parties, required this.receivable});

  final List<Party> parties;
  final bool receivable;

  @override
  Widget build(BuildContext context) {
    if (parties.isEmpty) {
      return const Center(child: Text('Nothing outstanding'));
    }
    final total = parties.fold<int>(0, (a, p) => a + p.currentBalancePaise.abs());
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total'),
              Text(Money(total).plain,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: parties.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final party = parties[i];
              return ListTile(
                title: Text(party.name),
                trailing: Text(
                  Money(party.currentBalancePaise.abs()).plain,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PartyAgingScreen(
                      party: party,
                      receivable: receivable,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

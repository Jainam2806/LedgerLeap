import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/party.dart';
import '../txns/txn_providers.dart';
import 'party_form_screen.dart';

class PartiesScreen extends ConsumerStatefulWidget {
  const PartiesScreen({super.key});

  @override
  ConsumerState<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends ConsumerState<PartiesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final partiesAsync = ref.watch(partiesProvider(firmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parties'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search parties',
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
          MaterialPageRoute(builder: (_) => const PartyFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: partiesAsync.when(
        data: (parties) {
          final filtered = _query.isEmpty
              ? parties
              : parties
                  .where((p) => p.name.toLowerCase().contains(_query))
                  .toList();
          if (filtered.isEmpty) {
            return Center(
              child: Text(parties.isEmpty
                  ? 'No parties yet. Tap + to add one.'
                  : 'No matches for "$_query"'),
            );
          }
          return ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) => _PartyTile(party: filtered[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load parties: $e')),
      ),
    );
  }
}

class _PartyTile extends StatelessWidget {
  const _PartyTile({required this.party});

  final Party party;

  @override
  Widget build(BuildContext context) {
    final balance = Money(party.currentBalancePaise);
    final youGet = balance.paise > 0;
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: CircleAvatar(
        child: Text(party.name.isNotEmpty ? party.name[0].toUpperCase() : '?'),
      ),
      title: Text(party.name),
      subtitle: Text(party.phone.isNotEmpty ? party.phone : party.gstin),
      trailing: balance.isZero
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  balance.abs.plain,
                  style: TextStyle(
                    color: youGet ? Colors.green.shade700 : scheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  youGet ? 'You will get' : 'You will give',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PartyFormScreen(existing: party)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/engine/reports/report_engine.dart';
import '../../domain/models/party.dart';
import '../txns/invoice_form/party_picker_sheet.dart';
import '../txns/txn_detail_screen.dart';
import '../txns/txn_providers.dart';

class PartyStatementScreen extends ConsumerStatefulWidget {
  const PartyStatementScreen({super.key});

  @override
  ConsumerState<PartyStatementScreen> createState() =>
      _PartyStatementScreenState();
}

class _PartyStatementScreenState extends ConsumerState<PartyStatementScreen> {
  Party? _party;

  Future<void> _pickParty(String firmId) async {
    final party = await showPartyPicker(context, firmId);
    if (party != null) setState(() => _party = party);
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Party statement')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _pickParty(firmId),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Party',
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                child: Text(_party?.name ?? 'Select a party'),
              ),
            ),
          ),
          if (_party != null)
            Expanded(
              child: _StatementBody(firmId: firmId, party: _party!),
            ),
        ],
      ),
    );
  }
}

class _StatementBody extends ConsumerWidget {
  const _StatementBody({required this.firmId, required this.party});
  final String firmId;
  final Party party;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txnsAsync = ref.watch(txnsByPartyProvider((firmId: firmId, partyId: party.id)));
    return txnsAsync.when(
      data: (txns) {
        final rows = ReportEngine.partyStatement(
          partyTxns: txns,
          openingBalancePaise: party.signedOpeningBalancePaise,
        );
        if (rows.isEmpty) {
          return const Center(child: Text('No transactions yet'));
        }
        return ListView.separated(
          itemCount: rows.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final row = rows[i];
            return ListTile(
              title: Text(row.txn.number),
              subtitle: Text(
                  '${row.txn.type.name} · ${row.txn.date.day}/${row.txn.date.month}/${row.txn.date.year}'),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    row.debitPaise > 0
                        ? '+${Money(row.debitPaise).plain}'
                        : '−${Money(row.creditPaise).plain}',
                  ),
                  Text('Bal: ${Money(row.runningBalancePaise).plain}',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => TxnDetailScreen(txn: row.txn)),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load: $e')),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/engine/reports/report_engine.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../txns/txn_detail_screen.dart';
import '../txns/txn_providers.dart';
import 'date_range_field.dart';

/// Day book, P&L, and sale/purchase register — all driven by the same
/// date-ranged transaction fetch, each engine call is a cheap in-memory
/// aggregation over the already-cached list.
class FinancialReportsScreen extends ConsumerStatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  ConsumerState<FinancialReportsScreen> createState() =>
      _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends ConsumerState<FinancialReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late DateTime _from;
  late DateTime _to;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final (from, to) = DateRangePresets.thisMonth();
    _from = from;
    _to = to;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final txnsAsync = ref.watch(txnsInRangeProvider((
      firmId: firmId,
      from: _from,
      to: DateTime(_to.year, _to.month, _to.day, 23, 59, 59),
    )));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day book & P&L'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Day book'),
            Tab(text: 'P&L'),
            Tab(text: 'Registers'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DateRangeField(
              from: _from,
              to: _to,
              onChanged: (range) => setState(() {
                _from = range.$1;
                _to = range.$2;
              }),
            ),
          ),
          Expanded(
            child: txnsAsync.when(
              data: (txns) => TabBarView(
                controller: _tabController,
                children: [
                  _DayBookTab(txns: txns),
                  _PnlTab(txns: txns),
                  _RegistersTab(txns: txns),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBookTab extends StatelessWidget {
  const _DayBookTab({required this.txns});
  final List<Txn> txns;

  @override
  Widget build(BuildContext context) {
    final rows = ReportEngine.dayBook(txns);
    if (rows.isEmpty) return const Center(child: Text('No activity in range'));
    final totalIn = rows.fold<int>(0, (a, r) => a + r.moneyInPaise);
    final totalOut = rows.fold<int>(0, (a, r) => a + r.moneyOutPaise);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _totalChip(context, 'In', totalIn, Colors.green.shade700),
              _totalChip(context, 'Out', totalOut, Colors.red.shade700),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final row = rows[i];
              return ListTile(
                title: Text(row.txn.number),
                subtitle: Text(
                    '${row.txn.type.name} · ${row.txn.date.day}/${row.txn.date.month}/${row.txn.date.year}'),
                trailing: Text(
                  row.moneyInPaise > 0
                      ? '+${Money(row.moneyInPaise).plain}'
                      : row.moneyOutPaise > 0
                          ? '−${Money(row.moneyOutPaise).plain}'
                          : Money(row.txn.grandTotalPaise).plain,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TxnDetailScreen(txn: row.txn)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _totalChip(BuildContext context, String label, int paise, Color color) =>
      Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(Money(paise).plain,
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      );
}

class _PnlTab extends StatelessWidget {
  const _PnlTab({required this.txns});
  final List<Txn> txns;

  @override
  Widget build(BuildContext context) {
    final pnl = ReportEngine.pnl(txns);
    Widget row(String label, int paise, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(
                      fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
              Text(Money(paise).plain,
                  style: TextStyle(
                      fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        row('Sales', pnl.salePaise),
        row('Sale returns', -pnl.saleReturnsPaise),
        row('Purchases', -pnl.purchasePaise),
        row('Purchase returns', pnl.purchaseReturnsPaise),
        const Divider(),
        row('Gross profit', pnl.grossProfitPaise, bold: true),
        row('Expenses', -pnl.expensePaise),
        const Divider(),
        row('Net profit', pnl.netProfitPaise, bold: true),
      ],
    );
  }
}

class _RegistersTab extends StatelessWidget {
  const _RegistersTab({required this.txns});
  final List<Txn> txns;

  @override
  Widget build(BuildContext context) {
    final sale = ReportEngine.registerTotals(txns, TxnType.sale);
    final purchase = ReportEngine.registerTotals(txns, TxnType.purchase);
    Widget section(String title, ({int taxable, int tax, int total, int count}) r) =>
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${r.count} documents'),
                Text('Taxable: ${Money(r.taxable).plain}'),
                Text('Tax: ${Money(r.tax).plain}'),
                Text('Total: ${Money(r.total).plain}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        section('Sales register', sale),
        const SizedBox(height: 12),
        section('Purchase register', purchase),
      ],
    );
  }
}

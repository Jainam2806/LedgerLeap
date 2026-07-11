import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/engine/reports/report_engine.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../items/item_form_screen.dart';
import '../recurring/recurring_runner.dart';
import '../reports/date_range_field.dart';
import '../reports/receivables_screen.dart';
import '../txns/txn_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    // Fire-and-forget: on the dashboard opening for this firm, issue any
    // recurring invoices whose schedule has come due (no server cron on
    // the free tier, so "on app open" is the trigger).
    ref.watch(recurringRunnerProvider(firmId));
    final firm = ref.watch(firmProvider(firmId)).valueOrNull;
    // Truncated to end-of-day (not DateTime.now() directly): txnsInRangeProvider
    // is a .family provider keyed on this value, so a fresh millisecond-precision
    // timestamp on every rebuild would mint a brand-new provider instance each
    // time — discarding the in-flight/just-loaded stream and restarting it from
    // AsyncLoading before it ever gets a chance to resolve, which looks exactly
    // like "stuck loading forever". Staying constant for the rest of the day
    // keeps the key (and therefore the listener) stable across rebuilds.
    final rawNow = DateTime.now();
    final now =
        DateTime(rawNow.year, rawNow.month, rawNow.day, 23, 59, 59, 999);
    final (monthStart, _) = DateRangePresets.thisMonth();
    final weekStart = now.subtract(const Duration(days: 6));

    final monthTxnsAsync = ref.watch(txnsInRangeProvider((
      firmId: firmId,
      from: monthStart,
      to: now,
    )));
    final weekTxnsAsync = ref.watch(txnsInRangeProvider((
      firmId: firmId,
      from: DateTime(weekStart.year, weekStart.month, weekStart.day),
      to: now,
    )));
    final partiesAsync = ref.watch(partiesProvider(firmId));
    final itemsAsync = ref.watch(itemsProvider(firmId));

    return Scaffold(
      appBar: AppBar(title: Text(firm?.name ?? 'Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          monthTxnsAsync.when(
            data: (txns) {
              final pnl = ReportEngine.pnl(txns);
              return Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          label: 'Sales (MTD)',
                          value: Money(pnl.salePaise).plain,
                          color: Colors.green)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _StatCard(
                          label: 'Purchases (MTD)',
                          value: Money(pnl.purchasePaise).plain,
                          color: Colors.orange)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _StatCard(
                          label: 'Net profit (MTD)',
                          value: Money(pnl.netProfitPaise).plain,
                          color: Colors.blue)),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
          const SizedBox(height: 16),
          partiesAsync.when(
            data: (parties) {
              final receivable = parties.fold<int>(
                  0, (a, p) => a + (p.currentBalancePaise > 0 ? p.currentBalancePaise : 0));
              final payable = parties.fold<int>(
                  0, (a, p) => a + (p.currentBalancePaise < 0 ? -p.currentBalancePaise : 0));
              return Card(
                child: ListTile(
                  title: const Text("You'll get / You'll give"),
                  subtitle: Text(
                      '${Money(receivable).plain}  /  ${Money(payable).plain}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ReceivablesScreen()),
                  ),
                ),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
          const SizedBox(height: 16),
          const Text('Sales — last 7 days',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(
            height: 160,
            child: weekTxnsAsync.when(
              data: (txns) => _SalesTrendChart(txns: txns, weekStart: weekStart),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Low stock', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          itemsAsync.when(
            data: (items) {
              final low = items.where((i) => i.isLowStock).toList();
              if (low.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Nothing running low'),
                );
              }
              return Column(
                children: [
                  for (final item in low)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.name),
                      subtitle: Text('${item.stockQty} ${item.baseUnit} left'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ItemFormScreen(existing: item)),
                      ),
                    ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _SalesTrendChart extends StatelessWidget {
  const _SalesTrendChart({required this.txns, required this.weekStart});
  final List<Txn> txns;
  final DateTime weekStart;

  @override
  Widget build(BuildContext context) {
    final days = List.generate(
        7, (i) => DateTime(weekStart.year, weekStart.month, weekStart.day + i));
    final totals = [
      for (final day in days)
        txns
            .where((t) =>
                t.type == TxnType.sale &&
                !t.isDeleted &&
                t.date.year == day.year &&
                t.date.month == day.month &&
                t.date.day == day.day)
            .fold<int>(0, (a, t) => a + t.grandTotalPaise),
    ];
    final maxY = totals.isEmpty
        ? 100.0
        : (totals.reduce((a, b) => a > b ? a : b) / 100).toDouble() * 1.2 + 1;

    return BarChart(
      BarChartData(
        maxY: maxY,
        barGroups: [
          for (var i = 0; i < days.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: totals[i] / 100,
                color: Theme.of(context).colorScheme.primary,
                width: 16,
                borderRadius: BorderRadius.circular(2),
              ),
            ]),
        ],
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= days.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('${days[i].day}/${days[i].month}',
                      style: const TextStyle(fontSize: 9)),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

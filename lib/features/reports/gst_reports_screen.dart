import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/engine/reports/gstr.dart';
import '../txns/txn_providers.dart';
import 'csv_export.dart';
import 'date_range_field.dart';

class GstReportsScreen extends ConsumerStatefulWidget {
  const GstReportsScreen({super.key});

  @override
  ConsumerState<GstReportsScreen> createState() => _GstReportsScreenState();
}

class _GstReportsScreenState extends ConsumerState<GstReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late DateTime _from;
  late DateTime _to;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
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
        title: const Text('GST reports'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'B2B'),
            Tab(text: 'B2CL'),
            Tab(text: 'B2CS'),
            Tab(text: 'CDNR'),
            Tab(text: 'HSN'),
            Tab(text: 'GSTR-3B'),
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
                  _B2bTab(rows: GstrEngine.b2b(txns)),
                  _B2bTab(rows: GstrEngine.b2cl(txns), filenamePrefix: 'b2cl'),
                  _B2csTab(rows: GstrEngine.b2cs(txns)),
                  _B2bTab(rows: GstrEngine.cdnr(txns), filenamePrefix: 'cdnr'),
                  _HsnTab(rows: GstrEngine.hsnSummary(txns)),
                  _Gstr3bTab(summary: GstrEngine.gstr3b(txns)),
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

class _B2bTab extends StatelessWidget {
  const _B2bTab({required this.rows, this.filenamePrefix = 'b2b'});
  final List<Gstr1B2bRow> rows;
  final String filenamePrefix;

  Future<void> _export() => CsvExport.shareRows(
        filename: '$filenamePrefix.csv',
        rows: [
          ['GSTIN', 'Party', 'Invoice No', 'Date', 'Invoice Value', 'POS',
              'Rate %', 'Taxable Value', 'Cess'],
          for (final r in rows)
            [
              r.gstin,
              r.partyName,
              r.invoiceNumber,
              '${r.invoiceDate.day}/${r.invoiceDate.month}/${r.invoiceDate.year}',
              Money(r.invoiceValuePaise).rupees,
              r.placeOfSupply,
              r.ratePct,
              Money(r.taxableValuePaise).rupees,
              Money(r.cessPaise).rupees,
            ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const Center(child: Text('No rows in range'));
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _export,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Export CSV'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = rows[i];
              return ListTile(
                title: Text('${r.invoiceNumber} · ${r.partyName}'),
                subtitle: Text('${r.gstin.isEmpty ? 'Unregistered' : r.gstin} · '
                    'POS ${r.placeOfSupply} · ${r.ratePct}%'),
                trailing: Text(Money(r.taxableValuePaise).plain),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _B2csTab extends StatelessWidget {
  const _B2csTab({required this.rows});
  final List<Gstr1B2csRow> rows;

  Future<void> _export() => CsvExport.shareRows(
        filename: 'b2cs.csv',
        rows: [
          ['Place of Supply', 'Rate %', 'Taxable Value', 'Cess', 'Inter-state'],
          for (final r in rows)
            [
              r.placeOfSupply,
              r.ratePct,
              Money(r.taxableValuePaise).rupees,
              Money(r.cessPaise).rupees,
              r.interState ? 'Y' : 'N',
            ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const Center(child: Text('No rows in range'));
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _export,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Export CSV'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = rows[i];
              return ListTile(
                title: Text('POS ${r.placeOfSupply} · ${r.ratePct}%'),
                subtitle: Text(r.interState ? 'Inter-state' : 'Intra-state'),
                trailing: Text(Money(r.taxableValuePaise).plain),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HsnTab extends StatelessWidget {
  const _HsnTab({required this.rows});
  final List<GstrHsnRow> rows;

  Future<void> _export() => CsvExport.shareRows(
        filename: 'hsn_summary.csv',
        rows: [
          ['HSN', 'Description', 'Qty', 'Rate %', 'Taxable Value', 'CGST',
              'SGST', 'IGST', 'Cess'],
          for (final r in rows)
            [
              r.hsn,
              r.description,
              r.qty,
              r.ratePct,
              Money(r.taxableValuePaise).rupees,
              Money(r.cgstPaise).rupees,
              Money(r.sgstPaise).rupees,
              Money(r.igstPaise).rupees,
              Money(r.cessPaise).rupees,
            ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const Center(child: Text('No rows in range'));
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _export,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Export CSV'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = rows[i];
              return ListTile(
                title: Text('${r.hsn} · ${r.description}'),
                subtitle: Text('Qty ${r.qty} · ${r.ratePct}%'),
                trailing: Text(Money(r.taxableValuePaise).plain),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Gstr3bTab extends StatelessWidget {
  const _Gstr3bTab({required this.summary});
  final Gstr3bSummary summary;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, int paise) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label), Text(Money(paise).plain)],
          ),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('3.1(a) Outward taxable supplies',
            style: TextStyle(fontWeight: FontWeight.bold)),
        row('Taxable value', summary.outwardTaxablePaise),
        row('CGST', summary.outwardCgstPaise),
        row('SGST', summary.outwardSgstPaise),
        row('IGST', summary.outwardIgstPaise),
        row('Cess', summary.outwardCessPaise),
        const Divider(height: 32),
        const Text('4(A) Eligible ITC from purchases',
            style: TextStyle(fontWeight: FontWeight.bold)),
        row('Taxable value', summary.itcTaxablePaise),
        row('CGST', summary.itcCgstPaise),
        row('SGST', summary.itcSgstPaise),
        row('IGST', summary.itcIgstPaise),
        row('Cess', summary.itcCessPaise),
      ],
    );
  }
}

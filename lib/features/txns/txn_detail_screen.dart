import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/auth/permissions.dart';
import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../printing/share_print_sheet.dart';
import '../txns/txn_providers.dart';
import 'invoice_form/invoice_form_screen.dart';

class TxnDetailScreen extends ConsumerWidget {
  const TxnDetailScreen({super.key, required this.txn});

  final Txn txn;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${txn.number}?'),
        content: const Text(
            'This will reverse its effect on stock, balances and totals.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(txnWriterProvider).delete(firmId: firmId, txn: txn);
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _sendReminder(BuildContext context) async {
    final digits = txn.partySnapshot.phone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;
    final phone = digits.length == 10 ? '91$digits' : digits;
    final message = Uri.encodeComponent(
      'Hi ${txn.partySnapshot.name}, this is a reminder that '
      '${Money(txn.balancePaise).plain} is due for invoice ${txn.number}. '
      'Thank you!',
    );
    final uri = Uri.parse('https://wa.me/$phone?text=$message');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _makeRecurring(BuildContext context, WidgetRef ref) async {
    final firmId = ref.read(effectiveFirmIdProvider);
    if (firmId == null) return;
    RecurringFrequency frequency = RecurringFrequency.monthly;
    DateTime nextRun = txn.date;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Make recurring'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<RecurringFrequency>(
                value: frequency,
                decoration: const InputDecoration(labelText: 'Repeats'),
                items: const [
                  DropdownMenuItem(
                      value: RecurringFrequency.daily, child: Text('Daily')),
                  DropdownMenuItem(
                      value: RecurringFrequency.weekly, child: Text('Weekly')),
                  DropdownMenuItem(
                      value: RecurringFrequency.monthly, child: Text('Monthly')),
                ],
                onChanged: (v) => setState(() => frequency = v!),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: nextRun,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => nextRun = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Starts on'),
                  child: Text('${nextRun.day}/${nextRun.month}/${nextRun.year}'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Schedule'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    await ref.read(recurringRepoProvider).create(
          firmId,
          RecurringInvoice(
            id: '',
            templateTxn: txn.toMap(),
            partyName: txn.partySnapshot.name,
            frequency: frequency,
            nextRunDate: nextRun,
          ),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Recurring invoice scheduled')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = txnTypeConfigs[txn.type]!;
    final me = ref.watch(currentMemberProvider).valueOrNull;
    final canEdit = Permissions.has(me?.role, Permission.editOthersTxns) ||
        txn.createdBy == ref.watch(authStateProvider).valueOrNull?.uid;
    final convertTarget = conversionTargetOf(txn.type);
    final canConvert = convertTarget != null && txn.convertedToTxnId.isEmpty;
    final firmId = ref.watch(effectiveFirmIdProvider);
    final firm = firmId == null ? null : ref.watch(firmProvider(firmId)).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(txn.number),
        actions: [
          if (config.hasLines && firm != null)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Share / print',
              onPressed: () =>
                  showSharePrintSheet(context, txn: txn, firm: firm),
            ),
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      InvoiceFormScreen(type: txn.type, existing: txn),
                ),
              ),
            ),
          if (txn.type == TxnType.sale ||
              (config.settleable && txn.balancePaise > 0 &&
                  txn.partySnapshot.phone.isNotEmpty))
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'recurring') _makeRecurring(context, ref);
                if (value == 'reminder') _sendReminder(context);
              },
              itemBuilder: (context) => [
                if (txn.type == TxnType.sale)
                  const PopupMenuItem(
                      value: 'recurring', child: Text('Make recurring')),
                if (config.settleable &&
                    txn.balancePaise > 0 &&
                    txn.partySnapshot.phone.isNotEmpty)
                  const PopupMenuItem(
                      value: 'reminder', child: Text('Send WhatsApp reminder')),
              ],
            ),
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref),
            ),
        ],
      ),
      floatingActionButton: canConvert
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => InvoiceFormScreen(
                    type: convertTarget,
                    sourceTxn: txn,
                  ),
                ),
              ),
              icon: const Icon(Icons.sync_alt),
              label: Text('Convert to ${txnTypeConfigs[convertTarget]!.title}'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(config.documentTitle ?? config.title,
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(txn.number, style: Theme.of(context).textTheme.headlineSmall),
          Text('${txn.date.day}/${txn.date.month}/${txn.date.year}'),
          if (txn.partySnapshot.name.isNotEmpty) ...[
            const Divider(height: 32),
            Text(txn.partySnapshot.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (txn.partySnapshot.gstin.isNotEmpty)
              Text('GSTIN: ${txn.partySnapshot.gstin}'),
            if (txn.partySnapshot.phone.isNotEmpty)
              Text(txn.partySnapshot.phone),
          ],
          if (txn.lines.isNotEmpty) ...[
            const Divider(height: 32),
            const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final line in txn.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(line.name),
                          Text(
                            '${line.qty} ${line.unit} × '
                            '${Money(line.pricePerUnitPaise).plain}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(Money(line.lineTotalPaise).plain),
                  ],
                ),
              ),
          ],
          const Divider(height: 32),
          _totalsSection(context),
          if (txn.description.isNotEmpty) ...[
            const Divider(height: 32),
            const Text('Notes', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(txn.description),
          ],
          if (config.settleable) ...[
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Status'),
                Chip(label: Text(txn.status)),
              ],
            ),
            if (txn.balancePaise > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Balance due'),
                    Text(Money(txn.balancePaise).plain,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
          if (txn.convertedToTxnId.isNotEmpty) ...[
            const Divider(height: 32),
            Row(
              children: [
                Icon(Icons.check_circle_outline,
                    color: Colors.green.shade700, size: 18),
                const SizedBox(width: 8),
                const Text('Converted to an invoice'),
              ],
            ),
          ],
          if (txn.sourceTxnId.isNotEmpty) ...[
            const Divider(height: 32),
            Text('Created from ${txn.sourceTxnType} document',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _totalsSection(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label, style: style), Text(value, style: style)],
          ),
        );
    return Column(
      children: [
        row('Subtotal', Money(txn.subtotalPaise).plain),
        if (txn.taxTotalPaise > 0) row('Tax', Money(txn.taxTotalPaise).plain),
        if (txn.roundOffPaise != 0)
          row('Round off', Money(txn.roundOffPaise).plain),
        row('Total', Money(txn.grandTotalPaise).plain),
      ],
    );
  }
}

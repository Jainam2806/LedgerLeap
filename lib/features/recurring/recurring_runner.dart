import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/fy_utils.dart';
import '../../data/firestore_paths.dart';
import '../../data/providers.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';

/// Runs once per app-open (per active firm): finds recurring templates
/// whose `nextRunDate` has arrived, issues a fresh sale invoice from each,
/// and advances the schedule. There is no server-side cron on the Firebase
/// free tier, so this "on app open" check is the recurring-invoice engine.
final recurringRunnerProvider =
    FutureProvider.family.autoDispose<void, String>((ref, firmId) async {
  final repo = ref.read(recurringRepoProvider);
  final txnRepo = ref.read(txnRepoProvider);
  final writer = ref.read(txnWriterProvider);
  final firm = await ref.read(firmRepoProvider).get(firmId);
  final fyStartMonth = firm?.settings.fyStartMonth ?? 4;

  final now = DateTime.now();
  final due = await repo.due(firmId, now);

  for (final recurring in due) {
    var template = Txn.fromMap('template', recurring.templateTxn);
    var nextRun = recurring.nextRunDate;
    var endReached = false;

    // Catch up on any missed runs (app not opened for a while) without
    // spamming — cap at 24 issued invoices per template per session.
    for (var i = 0; i < 24; i++) {
      if (nextRun.isAfter(now)) break;
      if (recurring.endDate != null && nextRun.isAfter(recurring.endDate!)) {
        endReached = true;
        break;
      }

      final fy = FyUtils.fyOf(nextRun, fyStartMonth: fyStartMonth);
      final prefix = firm?.settings.invoicePrefixes[TxnType.sale.id] ??
          txnTypeConfigs[TxnType.sale]!.numberPrefix;
      final next = await txnRepo.nextNumber(firmId, TxnType.sale, fy);
      final docId =
          ref.read(firestoreProvider).collection(FsPaths.txns(firmId)).doc().id;

      final issued = template.copyWith(
        id: docId,
        number: '$prefix$next',
        numberPrefix: prefix,
        fy: fy,
        date: nextRun,
        dueDate: null,
        amountSettledPaise: 0,
        receivedNowPaise: 0,
        status: 'unpaid',
        convertedToTxnId: '',
        sourceTxnId: '',
        sourceTxnType: '',
      );
      await writer.create(firmId: firmId, txn: issued);

      nextRun = RecurringInvoice.advance(nextRun, recurring.frequency);
      template = issued; // keep line items/party, but chain off the new date
    }

    await repo.update(
      firmId,
      recurring.copyWith(
        nextRunDate: nextRun,
        active: !endReached,
      ),
    );
  }
});

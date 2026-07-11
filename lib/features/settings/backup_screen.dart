import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/firestore_paths.dart';
import '../../data/providers.dart';

/// Every firm-scoped collection included in a backup. Restoring writes each
/// document back by its original id, so re-restoring the same file is safe
/// (idempotent) — it only ever touches the currently active firm.
const _backupCollections = {
  'parties': FsPaths.parties,
  'items': FsPaths.items,
  'accounts': FsPaths.accounts,
  'txns': FsPaths.txns,
  'stockMoves': FsPaths.stockMoves,
  'counters': FsPaths.counters,
  'recurring': FsPaths.recurring,
  'itemCategories': FsPaths.itemCategories,
  'expenseCategories': FsPaths.expenseCategories,
};

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;
  String? _status;

  Future<void> _export(String firmId) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final db = ref.read(firestoreProvider);
      final data = <String, dynamic>{
        'firmId': firmId,
        'exportedAt': DateTime.now().toIso8601String(),
      };
      for (final entry in _backupCollections.entries) {
        final snap = await db.collection(entry.value(firmId)).get();
        data[entry.key] = [
          for (final doc in snap.docs) {'id': doc.id, ...doc.data()},
        ];
      }
      final json = const JsonEncoder.withIndent('  ').convert(data);
      final dir = await getTemporaryDirectory();
      final filename =
          'ledgerleap-backup-${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${dir.path}/$filename');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)], text: filename);
      setState(() => _status = 'Backup exported and shared.');
    } catch (e) {
      setState(() => _status = 'Export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore(String firmId) async {
    final result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    final path = result?.files.single.path;
    if (path == null) return;
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore backup?'),
        content: const Text(
          'This writes every document from the backup file into the '
          'current firm, overwriting any document that shares the same id. '
          'It does not touch other firms. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final raw = await File(path).readAsString();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final db = ref.read(firestoreProvider);
      var written = 0;

      for (final entry in _backupCollections.entries) {
        final docs = (data[entry.key] as List?) ?? const [];
        if (docs.isEmpty) continue;
        // Firestore batches cap at 500 writes.
        for (var offset = 0; offset < docs.length; offset += 450) {
          final batch = db.batch();
          for (final raw in docs.skip(offset).take(450)) {
            final doc = Map<String, dynamic>.from(raw as Map);
            final id = doc.remove('id') as String;
            batch.set(db.collection(entry.value(firmId)).doc(id), doc);
            written++;
          }
          await batch.commit();
        }
      }
      setState(() => _status = 'Restored $written documents.');
    } catch (e) {
      setState(() => _status = 'Restore failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & restore')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Firestore is already your live, synced backup. Use this only '
              'for an offline copy or to migrate data.',
            ),
            const SizedBox(height: 24),
            if (_busy) const LinearProgressIndicator(),
            if (_status != null) ...[
              const SizedBox(height: 8),
              Text(_status!),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : () => _export(firmId),
              icon: const Icon(Icons.download_outlined),
              label: const Text('Export backup (JSON)'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _restore(firmId),
              icon: const Icon(Icons.upload_outlined),
              label: const Text('Restore from backup'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Converts rows to CSV, writes to a temp file, and opens the share sheet —
/// the common tail end of every GSTR export button.
class CsvExport {
  CsvExport._();

  static Future<void> shareRows({
    required String filename,
    required List<List<dynamic>> rows,
  }) async {
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)], text: filename);
  }
}

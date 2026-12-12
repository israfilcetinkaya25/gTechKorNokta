import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import 'widgets.dart';

/// Bayt sayısını okunur biçime çevirir.
String formatBytes(int bytes) => bytes < 1024
    ? '$bytes B'
    : bytes < 1024 * 1024
    ? '${(bytes / 1024).toStringAsFixed(1)} kB'
    : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

/// Dosya adlarında kullanılan zaman damgası (YYYYAAGG_SSDDSS).
String exportStamp(DateTime t) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${t.year}${two(t.month)}${two(t.day)}_'
      '${two(t.hour)}${two(t.minute)}${two(t.second)}';
}

/// İçeriği üretir, dışa aktarır ve sonucu kullanıcıya bildirir.
Future<void> runExport(
  BuildContext context,
  WidgetRef ref, {
  required String fileName,
  required String mimeType,
  required Future<String> Function() build,
}) async {
  final l = context.l10n;
  try {
    final file = await ref
        .read(appServicesProvider)
        .exporter
        .export(fileName: fileName, content: await build(), mimeType: mimeType);
    if (context.mounted) {
      showSnack(context, l.repExported(file.name, formatBytes(file.bytes)));
    }
  } catch (e) {
    if (context.mounted) showSnack(context, l.repExportFailed('$e'));
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Dışa aktarılan bir dosya.
class ExportedFile {
  const ExportedFile({required this.name, required this.bytes, this.path});

  final String name;
  final int bytes;

  /// Dosyanın cihazdaki yolu; dosya yazılmadıysa (testler) null.
  final String? path;
}

/// Metin içeriğini dosyaya yazar ve kullanıcının seçtiği uygulamayla
/// paylaşır. Veri yalnızca kullanıcının açık isteğiyle uygulamadan çıkar.
abstract interface class ExportService {
  Future<ExportedFile> export({
    required String fileName,
    required String content,
    required String mimeType,
  });
}

/// Dosya yazmayan sürüm (testler). Son dışa aktarımları bellekte tutar.
class MemoryExportService implements ExportService {
  final Map<String, String> files = {};

  @override
  Future<ExportedFile> export({
    required String fileName,
    required String content,
    required String mimeType,
  }) async {
    files[fileName] = content;
    return ExportedFile(name: fileName, bytes: utf8.encode(content).length);
  }
}

/// Dosyayı uygulamanın geçici klasörüne yazar ve sistemin paylaşım
/// penceresini açar. Depolama izni gerektirmez.
class DeviceExportService implements ExportService {
  @override
  Future<ExportedFile> export({
    required String fileName,
    required String content,
    required String mimeType,
  }) async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, 'exports'),
    );
    await dir.create(recursive: true);
    // Eski dışa aktarımlar birikmesin.
    await for (final f in dir.list()) {
      if (f is File) {
        try {
          await f.delete();
        } catch (_) {
          // Başka bir uygulama hâlâ okuyor olabilir.
        }
      }
    }
    final file = File(p.join(dir.path, fileName));
    final bytes = utf8.encode(content);
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
    return ExportedFile(name: fileName, bytes: bytes.length, path: file.path);
  }
}

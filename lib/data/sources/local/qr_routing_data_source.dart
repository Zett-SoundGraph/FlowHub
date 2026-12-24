import 'dart:convert';
import 'dart:io';

import 'package:flowhub/core/utils/log.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:path_provider/path_provider.dart';

abstract interface class IQrRoutingDataSource {
  /// The saved JSON, or null when none was saved (or unreadable).
  Future<Map<String, dynamic>?> read();

  /// Saves [json], replacing what was saved.
  Future<void> write(Map<String, dynamic> json);
}

/// The QR reader settings in one small JSON file in the app support dir.
@Singleton(as: IQrRoutingDataSource)
class QrRoutingDataSource implements IQrRoutingDataSource {
  static const String _tag = 'QrRouting';
  static const String _fileName = 'qr_routing.json';

  File? _file;

  Future<File> _resolveFile() async {
    final File? cached = _file;
    if (cached != null) {
      return cached;
    }
    final Directory dir = await getApplicationSupportDirectory();
    final File file = File('${dir.path}${Platform.pathSeparator}$_fileName');
    _file = file;
    return file;
  }

  @override
  Future<Map<String, dynamic>?> read() async {
    try {
      final File file = await _resolveFile();
      if (!await file.exists()) {
        return null;
      }
      final Object? json = jsonDecode(await file.readAsString());
      return json is Map<String, dynamic> ? json : null;
    } catch (e) {
      Log.e(_tag, 'Failed to read the QR reader settings: $e');
      return null;
    }
  }

  @override
  Future<void> write(Map<String, dynamic> json) async {
    final File file = await _resolveFile();
    await file.writeAsString(jsonEncode(json), flush: true);
  }
}

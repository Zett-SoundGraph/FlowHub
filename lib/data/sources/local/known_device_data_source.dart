import 'dart:convert';
import 'dart:io';

import 'package:flowhub/core/utils/log.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:path_provider/path_provider.dart';

abstract interface class IKnownDeviceDataSource {
  /// The saved JSON, or null when none was saved (or unreadable).
  Future<Map<String, dynamic>?> read();

  /// Saves [json], replacing what was saved.
  Future<void> write(Map<String, dynamic> json);
}

/// The known device list in one small JSON file in the app support dir
/// (removed with the app).
@Singleton(as: IKnownDeviceDataSource)
class KnownDeviceDataSource implements IKnownDeviceDataSource {
  static const String _tag = 'KnownDevices';
  static const String _fileName = 'known_devices.json';

  File? _file;

  Future<File> _resolveFile() async {
    final File? cached = _file;
    if (cached != null) return cached;
    final Directory dir = await getApplicationSupportDirectory();
    final File file = File('${dir.path}${Platform.pathSeparator}$_fileName');
    _file = file;
    return file;
  }

  @override
  Future<Map<String, dynamic>?> read() async {
    try {
      final File file = await _resolveFile();
      if (!await file.exists()) return null;
      final Object? json = jsonDecode(await file.readAsString());
      return json is Map<String, dynamic> ? json : null;
    } catch (e) {
      Log.e(_tag, 'Failed to read the known devices: $e');
      return null;
    }
  }

  @override
  Future<void> write(Map<String, dynamic> json) async {
    final File file = await _resolveFile();
    await file.writeAsString(jsonEncode(json), flush: true);
  }
}

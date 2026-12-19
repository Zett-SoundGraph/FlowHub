import 'dart:io';

import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:path_provider/path_provider.dart';

abstract interface class IHubRoleDataSource {
  /// The role saved on the Device Setting screen, or `null` when none was
  /// ever saved on this device (the role then comes from the IP).
  Future<FlowHubRole?> readRole();

  /// Saves [role]; it applies from the next app start.
  Future<void> saveRole(FlowHubRole role);

  /// The role still to be reported to FlowManager (`/clone/hub-role`), or
  /// `null` when nothing is pending. Kept across restarts until it is sent.
  Future<FlowHubRole?> readPendingReport();

  /// Marks [role] as still to be reported, replacing any older one (the
  /// latest role is the only one worth sending).
  Future<void> savePendingReport(FlowHubRole role);

  /// Clears the pending report (sent, or refused for good).
  Future<void> clearPendingReport();
}

/// The Hub's role (leader / follower), kept in a small text file like
/// [CayeKeyDataSource]. Registered by hand in setupLocator, not by
/// injectable: it is read before the generated graph, to resolve
/// [FlowHubIdentity] before anything connects.
class HubRoleDataSource implements IHubRoleDataSource {
  static const _tag = 'HubRole';
  static const _fileName = 'hub_role.txt';
  static const _pendingFileName = 'hub_role_report_pending.txt';

  final Map<String, File> _files = <String, File>{};

  Future<File> _resolveFile([String name = _fileName]) async {
    final cached = _files[name];
    if (cached != null) return cached;
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    _files[name] = file;
    return file;
  }

  @override
  Future<FlowHubRole?> readRole() => _readRoleFile(_fileName);

  Future<FlowHubRole?> _readRoleFile(String fileName) async {
    try {
      final file = await _resolveFile(fileName);
      if (!await file.exists()) return null;
      final name = (await file.readAsString()).trim();
      for (final role in FlowHubRole.values) {
        if (role.name == name) return role;
      }
      if (name.isNotEmpty) Log.w(_tag, 'Unknown role "$name" in $fileName — ignored');
      return null;
    } catch (e) {
      Log.e(_tag, 'Failed to read $fileName: $e');
      return null;
    }
  }

  @override
  Future<FlowHubRole?> readPendingReport() => _readRoleFile(_pendingFileName);

  @override
  Future<void> savePendingReport(FlowHubRole role) async {
    final file = await _resolveFile(_pendingFileName);
    await file.writeAsString(role.name, flush: true);
  }

  @override
  Future<void> clearPendingReport() async {
    try {
      final file = await _resolveFile(_pendingFileName);
      if (await file.exists()) await file.delete();
    } catch (e) {
      Log.e(_tag, 'Failed to clear the pending role report: $e');
    }
  }

  /// Throws when the file cannot be written, so the screen can say so.
  @override
  Future<void> saveRole(FlowHubRole role) async {
    final file = await _resolveFile();
    await file.writeAsString(role.name, flush: true);
    Log.i(_tag, 'Saved role ${role.name} (${file.path})');
  }
}

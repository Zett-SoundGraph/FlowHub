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
}

/// The Hub's role (leader / follower), kept in a small text file like
/// [CayeKeyDataSource]. Registered by hand in setupLocator, not by
/// injectable: it is read before the generated graph, to resolve
/// [FlowHubIdentity] before anything connects.
class HubRoleDataSource implements IHubRoleDataSource {
  static const _tag = 'HubRole';
  static const _fileName = 'hub_role.txt';

  File? _file;

  Future<File> _resolveFile() async {
    final cached = _file;
    if (cached != null) return cached;
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$_fileName');
    _file = file;
    return file;
  }

  @override
  Future<FlowHubRole?> readRole() async {
    try {
      final file = await _resolveFile();
      if (!await file.exists()) return null;
      final name = (await file.readAsString()).trim();
      for (final role in FlowHubRole.values) {
        if (role.name == name) return role;
      }
      Log.w(_tag, 'Unknown saved role "$name" — ignored');
      return null;
    } catch (e) {
      Log.e(_tag, 'Failed to read saved role: $e');
      return null;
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

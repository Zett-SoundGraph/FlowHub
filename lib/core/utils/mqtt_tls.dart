import 'dart:io';

import 'package:flowhub/core/utils/log.dart';
import 'package:flutter/services.dart';

/// MQTT over TLS: which broker port needs it and what the connection trusts.
abstract final class MqttTls {
  static const String _tag = 'MqttTls';

  /// The MQTT-over-TLS port. Any other port (1883) connects in plain TCP.
  static const int securePort = 8883;

  /// Let's Encrypt's ISRG Root X1 and X2. The Flow Cloud broker's certificate
  /// chains to one of them, and older Android trust stores lack them (Android
  /// 6 has neither), so the connection trusts them on top of the system roots.
  static const String rootsAsset = 'assets/certs/mqtt_trusted_roots.pem';

  /// Whether a broker on [port] is reached over TLS.
  static bool isSecurePort(int port) => port == securePort;

  /// The system roots plus the PEM certificates in [pemBytes].
  static SecurityContext contextFrom(List<int> pemBytes) =>
      SecurityContext(withTrustedRoots: true)
        ..setTrustedCertificatesBytes(pemBytes);

  /// [contextFrom] the bundled [rootsAsset]. If the asset cannot be loaded,
  /// the system roots alone, so the connection still tries TLS.
  static Future<SecurityContext> load() async {
    try {
      final ByteData data = await rootBundle.load(rootsAsset);
      return contextFrom(data.buffer.asUint8List());
    } catch (e) {
      Log.e(_tag, 'load: $e — using the system roots only');
      return SecurityContext(withTrustedRoots: true);
    }
  }
}

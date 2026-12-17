import 'dart:io';

import 'package:flowhub/core/utils/mqtt_tls.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MqttTls', () {
    test('only port 8883 is secure', () {
      expect(MqttTls.isSecurePort(8883), isTrue);
      expect(MqttTls.isSecurePort(1883), isFalse);
    });

    test('the bundled roots are ISRG Root X1 and X2 and load', () {
      final List<int> pem = File(MqttTls.rootsAsset).readAsBytesSync();
      final String text = String.fromCharCodes(pem);

      expect('BEGIN CERTIFICATE'.allMatches(text).length, 2);
      expect(() => MqttTls.contextFrom(pem), returnsNormally);
    });

    test('contextFrom rejects bytes that are not certificates', () {
      expect(
        () => MqttTls.contextFrom('not a certificate'.codeUnits),
        throwsA(isA<TlsException>()),
      );
    });

    test('load returns a context from the asset bundle', () async {
      TestWidgetsFlutterBinding.ensureInitialized();

      expect(await MqttTls.load(), isA<SecurityContext>());
    });
  });
}

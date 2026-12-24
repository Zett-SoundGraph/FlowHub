import 'package:flowhub/domain/entities/qr_routing/qr_routing_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings survive the JSON round trip and compare by value', () {
    final QrRoutingSettings settings = const QrRoutingSettings()
        .withBrewTarget('flow-qr-reader-brew01', QrRoutingSettings.none)
        .withCallByOrderType(true);
    final QrRoutingSettings read =
        QrRoutingSettings.fromJson(settings.toJson());
    expect(read, settings);
    expect(read.brewTargets['flow-qr-reader-brew01'], QrRoutingSettings.none);
    expect(read.callByOrderType, isTrue);
    expect(read == const QrRoutingSettings(), isFalse);
  });

  test('nothing saved: no brew setting, every cup to the pickup table', () {
    final QrRoutingSettings read =
        QrRoutingSettings.fromJson(const <String, dynamic>{});
    expect(read.brewTargets, isEmpty);
    expect(read.callByOrderType, isFalse);
  });
}

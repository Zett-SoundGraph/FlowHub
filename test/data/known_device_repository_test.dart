import 'package:flowhub/data/repositories/known_device_repository_impl.dart';
import 'package:flowhub/data/sources/local/known_device_data_source.dart';
import 'package:flowhub/domain/entities/device/known_device.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryDataSource implements IKnownDeviceDataSource {
  Map<String, dynamic>? saved;

  @override
  Future<Map<String, dynamic>?> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> json) async => saved = json;
}

void main() {
  test('devices are listed in the order they were first seen', () async {
    final KnownDeviceRepositoryImpl repo =
        KnownDeviceRepositoryImpl(_MemoryDataSource());
    await repo.register('flow-board', connectedNow: true);
    await repo.register(KnownDeviceIds.labelPrinter, connectedNow: false);
    await repo.register('flow-board', connectedNow: true);
    final List<KnownDevice> devices = await repo.load();
    expect(devices.map((KnownDevice d) => d.id),
        <String>['flow-board', KnownDeviceIds.labelPrinter]);
  });

  test('a removed device comes back only when it connects again', () async {
    final _MemoryDataSource source = _MemoryDataSource();
    final KnownDeviceRepositoryImpl repo = KnownDeviceRepositoryImpl(source);
    await repo.register(KnownDeviceIds.caye, connectedNow: false);
    await repo.remove(KnownDeviceIds.caye);
    await repo.register(KnownDeviceIds.caye, connectedNow: false);
    expect(await repo.load(), isEmpty);
    await repo.register(KnownDeviceIds.caye, connectedNow: true);
    expect((await repo.load()).single.id, KnownDeviceIds.caye);
  });

  test('the list survives a restart', () async {
    final _MemoryDataSource source = _MemoryDataSource();
    final KnownDeviceRepositoryImpl first = KnownDeviceRepositoryImpl(source);
    await first.register('flow-pickup-table', connectedNow: true);
    await first.register('wled-caye-01', connectedNow: false);
    await first.remove('wled-caye-01');
    await Future<void>.delayed(Duration.zero);
    final KnownDeviceRepositoryImpl second = KnownDeviceRepositoryImpl(source);
    expect((await second.load()).single.id, 'flow-pickup-table');
    await second.register('wled-caye-01', connectedNow: false);
    expect((await second.load()).length, 1);
  });
}

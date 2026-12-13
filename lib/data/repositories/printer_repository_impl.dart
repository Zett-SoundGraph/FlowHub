import 'dart:typed_data';

import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/data/sources/remote/printer_data_source.dart';
import 'package:flowhub/domain/entities/label_printer_event/label_printer_event.dart';
import 'package:flowhub/domain/repositories/printer_repository.dart';

@Singleton(as: PrinterRepository)
class PrinterRepositoryImpl implements PrinterRepository {
  final IPrinterDataSource _dataSource;

  PrinterRepositoryImpl(this._dataSource);

  @override
  // Stream<bool> get statusStream => _dataSource.statusStream;
  Stream<LabelPrinterEvent> get statusStream => _dataSource.statusStream;

  @override
  Stream<bool> get connectionStream => _dataSource.connectionStream;

  @override
  // Future<void> printLabel(Uint8List pngBytes) => _dataSource.printLabel(pngBytes);
  Future<void> printLabel(Uint8List pngBytes, int labelId) =>
      _dataSource.printLabel(pngBytes, labelId);

  @override
  Future<void> printTest(List<String> menus) => _dataSource.printTest(menus);

  @override
  Future<void> reconnect() => _dataSource.reconnect();

  @override
  Future<void> setAwaitingDetach(bool awaiting) => _dataSource.setAwaitingDetach(awaiting);

  @override
  void dispose() => _dataSource.dispose();
}

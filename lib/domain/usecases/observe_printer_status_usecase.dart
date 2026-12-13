import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/domain/entities/label_printer_event/label_printer_event.dart';
import 'package:flowhub/domain/repositories/printer_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

@injectable
// class ObservePrinterStatusUseCase extends StreamUseCase<bool> {
class ObservePrinterStatusUseCase extends StreamUseCase<LabelPrinterEvent> {
  final PrinterRepository _printerRepository;

  const ObservePrinterStatusUseCase(this._printerRepository);

  @override
  // Stream<bool> call() => _printerRepository.statusStream;
  Stream<LabelPrinterEvent> call() => _printerRepository.statusStream;
}

import 'dart:typed_data';

import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:flowhub/domain/repositories/printer_repository.dart';
import 'package:flowhub/domain/usecases/usecase.dart';

/// Params: the label image and its printer label id (1–255).
typedef PrintLabelParams = ({Uint8List pngBytes, int labelId});

@injectable
// class PrintLabelUseCase extends UseCase<void, Uint8List> {
class PrintLabelUseCase extends UseCase<void, PrintLabelParams> {
  final PrinterRepository _repository;

  PrintLabelUseCase(this._repository);

  @override
  // Future<Either<BaseException, void>> call(Uint8List params) async {
  Future<Either<BaseException, void>> call(PrintLabelParams params) async {
    try {
      // await _repository.printLabel(params);
      await _repository.printLabel(params.pngBytes, params.labelId);
      return const Right(null);
    } catch (e) {
      return Left(exceptionHandler.handle(e));
    }
  }
}

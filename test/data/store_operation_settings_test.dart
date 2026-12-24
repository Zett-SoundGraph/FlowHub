import 'package:flowhub/domain/entities/staff/staff.dart';
import 'package:flowhub/domain/entities/store_operation/store_operation_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the staff change time survives the round trip', () {
    final StoreOperationSettings settings = StoreOperationSettings(
      staff: const <Staff>[Staff(id: '1', name: 'Kim')],
      staffUpdatedAt: DateTime(2026, 12, 22, 10),
    );
    final StoreOperationSettings read =
        StoreOperationSettings.fromJson(settings.toJson());
    expect(read.staff.single.name, 'Kim');
    expect(read.staffUpdatedAt, DateTime(2026, 12, 22, 10));
    expect(
      StoreOperationSettings.fromJson(const <String, dynamic>{}).staffUpdatedAt,
      isNull,
    );
  });
}

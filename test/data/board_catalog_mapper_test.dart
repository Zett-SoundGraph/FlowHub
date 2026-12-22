import 'package:flowhub/data/mappers/board_catalog_mapper.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads a Promotion Board catalog and drops entries without an id', () {
    final BoardCatalog c = BoardCatalogMapper.fromJson('promo-a', <String, dynamic>{
      'eventId': 'promo-a-1',
      'deviceId': 'ignored',
      'deviceName': 'Promotion Board A',
      'updatedAt': '2026-12-20T03:00:00Z',
      'campaigns': <Object>[
        <String, dynamic>{'campaignId': 'xmas', 'name': 'Christmas', 'durationSec': 30},
        <String, dynamic>{'name': 'no id'},
      ],
      'contents': <Object>[
        <String, dynamic>{'contentId': 'c1', 'name': 'Latte'},
        'junk',
      ],
    });
    expect(c.deviceId, 'promo-a');
    expect(c.displayName, 'Promotion Board A');
    expect(c.isPickupTable, isFalse);
    expect(c.updatedAt, DateTime.utc(2026, 12, 20, 3));
    expect(c.campaigns.map((x) => x.campaignId), <String>['xmas']);
    expect(c.campaigns.single.durationSec, 30);
    expect(c.contents.map((x) => x.contentId), <String>['c1']);
  });

  test('the pickup table catalog is routed as a pickup table', () {
    final BoardCatalog c = BoardCatalogMapper.fromJson('flow-pickup-table', <String, dynamic>{
      'deviceType': 'pickupTable',
      'contents': <Object>[
        <String, dynamic>{'contentId': 'spring', 'name': 'spring.png'},
      ],
    });
    expect(c.isPickupTable, isTrue);
    expect(c.displayName, 'flow-pickup-table');
    expect(c.campaigns, isEmpty);
  });
}

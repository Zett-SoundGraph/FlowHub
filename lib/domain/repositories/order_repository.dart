import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/enums/index.dart';

typedef FleetHeartbeatEvent = ({
  String deviceId,
  DateTime timestamp,
  String topic,
  String payload,
  String qos,
  bool retain,
});

abstract class OrderRepository {
  Stream<bool> get connectionStream;
  // Stream<({String orderNo, String menuName})> get pickupCompleteStream;
  Stream<({String orderNo, String menuName, String source})> get pickupCompleteStream;
  Stream<String> get calibrationStatusStream;
  Stream<String> get barcodeScanStream;
  /// Like [barcodeScanStream], with the reader that sent the scan.
  Stream<({String raw, String source})> get brewScanStream;
  /// Raw `beta/qr/complete` scan — see [OrderRepository] callers for how
  /// this is now the single source of truth for "this drink is done"
  /// across every production type.
  // Stream<String> get qrCompleteStream;
  // Stream<({String raw, String source})> get qrCompleteStream;
  Stream<({String raw, String source, String eventId})> get qrCompleteStream;
  Stream<FleetHeartbeatEvent> get fleetHeartbeatStream;
  Stream<Order> get kioskOrderStream;
  Stream<LeaderUpdateMessage> get leaderUpdateStream;
  /// Follower-side: DONE orders from the leader (see DoneOrdersMessage).
  Stream<DoneOrdersMessage> get doneOrdersStream;
  Stream<FollowerSyncRequest> get followerSyncRequestStream;
  Map<String, DateTime> get fleetLastSeen;

  Future<void> connect();
  void disconnect();
  void sendStartCalibration(
    double height, {
    required String displayModel,
    required double edgeMarginMm,
    double? displayWidthMm,
    double? displayHeightMm,
  });
  /// Leader-only: see IMqttDataSource.publishPickupTableTheme's doc comment.
  Future<void> sendPickupTableTheme(PickupTableThemeSelection selection);
  /// Leader-only: see IMqttDataSource.publishPickupTableThemeReset's doc comment.
  Future<void> resetPickupTableTheme();
  /// Leader-only: see IMqttDataSource.publishCreateTestOrders's doc comment.
  Future<void> createPickupTableTestOrders();
  /// Leader-only: see IMqttDataSource.publishClearTestOrders's doc comment.
  Future<void> clearPickupTableTestOrders();
  /// Leader-only: see IMqttDataSource.publishFillGridTest's doc comment.
  Future<void> fillPickupTableTestGrid(int count);
  /// Leader-only: see IMqttDataSource.publishClearFillGridTest's doc comment.
  Future<void> clearPickupTableTestGrid();
  Future<void> publishLeaderUpdate(LeaderUpdateMessage message);
  /// Leader-only: sends DONE orders to followers (see DoneOrdersMessage).
  Future<void> publishDoneOrders({
    required String mode,
    required String batchId,
    required List<Order> orders,
  });
  Future<void> publishFollowerSync(FollowerSyncRequest request);
  /// Leader-only: broadcasts the lightweight order summary display boards
  /// (Flow Board / Pickup Board) need, on its own dedicated topic.
  Future<void> publishBoardUpdate(BoardUpdateMessage message);
  /// Leader-only: broadcasts the order/waiting counts the kiosk mirrors in
  /// its own bottom bar.
  Future<void> publishKioskUpdate(KioskUpdateMessage message);
  /// Leader-only: broadcasts a Caye 0x30 Fault Report on its own retained topic.
  Future<void> publishCayeFault(CayeFaultMessage message);
  /// Leader-only: broadcasts a Caye 0x31 Query Running Status response on
  /// its own retained topic.
  Future<void> publishCayeStatus(CayeStatusMessage message);
  /// Leader-only: broadcasts a Caye 0x12 Rinsing Event Report on its own
  /// non-retained topic.
  Future<void> publishCayeRinsing(CayeEventMessage message);
  /// Leader-only: broadcasts a Caye 0x03 Cleaning Event Report on its own
  /// non-retained topic.
  Future<void> publishCayeCleaning(CayeEventMessage message);
  /// Leader-only: announces a Nudof dispense end on its own non-retained
  /// topic.
  Future<void> publishNudofDispense(NudofDispenseMessage message);
  /// See IMqttDataSource.publishWledApi's doc comment.
  Future<void> publishWledApi(WledDevice device, Map<String, dynamic> body);
  /// See IMqttDataSource.wledOnlineStream's doc comment.
  Stream<({WledDevice device, bool online})> get wledOnlineStream;
  /// See IMqttDataSource.wledOnlineByDevice's doc comment.
  Map<WledDevice, bool> get wledOnlineByDevice;

  // Future<bool> completeCooking(Order order, SubItem subItem);
  /// [reopened]: the cup was moved back from DONE to CALL by hand; the
  /// pickup table shows its grid but does not count it as a CALL scan.
  Future<bool> completeCooking(Order order, SubItem subItem,
      {bool reopened = false});
  Future<bool> completePickup(Order order);
  /// Tells the pickup table [orderNo] was cancelled.
  Future<bool> notifyOrderCancelled(String orderNo);
  /// Tells the pickup table [orderNo] (display number) passed its DUMP time.
  Future<bool> notifyOrderDump(String orderNo);
  /// Tells the pickup table cup [seq] ([menuName]) of [orderNo] (display
  /// number) was recalled to be remade.
  Future<bool> notifyOrderRecall(String orderNo, int seq, String menuName);
  /// Tells the pickup table [orderNo] (display number) was moved to DONE by
  /// hand on FlowHub, so its guide/grid goes away.
  Future<bool> notifyOrderDone(String orderNo);
}

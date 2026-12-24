import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:flowhub/core/constants/drink_led_colors.dart';
import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/constants/network.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/domain/enums/order_status.dart';
import 'package:flowhub/domain/enums/production_stage.dart';
import 'package:flowhub/domain/enums/wled_device.dart';
import 'package:flowhub/domain/usecases/publish_wled_api_usecase.dart';
import 'package:flowhub/domain/usecases/append_order_history_usecase.dart';
import 'package:flowhub/domain/usecases/check_machine_availability_usecase.dart';
// import 'package:flowhub/domain/usecases/clear_live_orders_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/complete_cooking_usecase.dart';
import 'package:flowhub/domain/usecases/complete_pickup_usecase.dart';
import 'package:flowhub/domain/usecases/notify_order_cancelled_usecase.dart';
import 'package:flowhub/domain/usecases/notify_order_dump_usecase.dart';
import 'package:flowhub/domain/usecases/notify_order_recall_usecase.dart';
import 'package:flowhub/domain/usecases/notify_order_done_usecase.dart';
import 'package:flowhub/domain/usecases/sod_eod/get_sod_eod_record_usecase.dart';
import 'package:flowhub/domain/usecases/sod_eod/observe_sod_eod_signal_usecase.dart';
import 'package:flowhub/domain/usecases/sod_eod/publish_sod_eod_event_usecase.dart';
import 'package:flowhub/domain/usecases/sod_eod/save_sod_eod_record_usecase.dart';
import 'package:flowhub/domain/usecases/sod_eod/publish_store_status_usecase.dart';
import 'package:flowhub/domain/usecases/sod_eod/get_pending_order_sync_count_usecase.dart';
import 'package:flowhub/domain/usecases/get_fleet_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/observe_fleet_heartbeats_usecase.dart';
import 'package:flowhub/domain/repositories/order_repository.dart'
    show FleetHeartbeatEvent;
import 'package:flowhub/domain/usecases/device/observe_known_devices_usecase.dart';
import 'package:flowhub/domain/usecases/device/register_known_device_usecase.dart';
import 'package:flowhub/domain/usecases/device/remove_known_device_usecase.dart';
import 'package:flowhub/domain/usecases/device/replace_known_devices_usecase.dart';
import 'package:flowhub/domain/entities/device/known_device.dart';
import 'package:flowhub/domain/usecases/store_operation/get_store_operation_settings_usecase.dart';
import 'package:flowhub/domain/usecases/observe_done_orders_usecase.dart';
import 'package:flowhub/domain/usecases/publish_done_orders_usecase.dart';
import 'package:flowhub/domain/usecases/connect_order_socket_usecase.dart';
import 'package:flowhub/domain/repositories/device_repository.dart';
import 'package:flowhub/domain/usecases/device/set_update_busy_check_usecase.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:flowhub/domain/repositories/cloud_repository.dart';
import 'package:flowhub/domain/entities/order_sync/order_sync_rejection.dart';
import 'package:flowhub/domain/repositories/order_store_repository.dart';
import 'package:flowhub/domain/entities/flow_log/flow_log_rejection.dart';
import 'package:flowhub/domain/repositories/flow_log_repository.dart';
import 'package:flowhub/domain/entities/pos_order/pos_order_ack.dart';
import 'package:flowhub/domain/entities/pos_order/pos_order_message.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:flowhub/domain/repositories/pos_order_repository.dart';
import 'package:flowhub/domain/usecases/pos_order/decide_pos_order_usecase.dart';
import 'package:flowhub/domain/usecases/disconnect_order_socket_usecase.dart';
import 'package:flowhub/domain/usecases/dispose_machine_usecase.dart';
import 'package:flowhub/domain/usecases/dispose_printer_usecase.dart';
import 'package:flowhub/domain/usecases/get_menu_info_by_sku_usecase.dart';
import 'package:flowhub/domain/repositories/menu_repository.dart'
    show ProductionType, RecipeDispenser, RecipeTiming, RecipeTimingClassifier;
import 'package:flowhub/domain/usecases/get_menu_ingredients_usecase.dart';
import 'package:flowhub/domain/usecases/get_menu_info_usecase.dart';
import 'package:flowhub/domain/usecases/get_machine_connection_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/get_recipe_dispenser_usecase.dart';
import 'package:flowhub/domain/usecases/get_recipe_image_usecase.dart';
import 'package:flowhub/domain/usecases/get_label_options_usecase.dart';
import 'package:flowhub/domain/usecases/get_recipe_ingredient_labels_usecase.dart';
import 'package:flowhub/domain/usecases/get_recipe_popup_ingredients_usecase.dart';
import 'package:flowhub/domain/usecases/get_recipe_timing_usecase.dart';
import 'package:flowhub/domain/usecases/get_recipe_version_usecase.dart';
// import 'package:flowhub/domain/usecases/load_live_orders_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/observe_machine_connection_usecase.dart';
// import 'package:flowhub/domain/usecases/observe_barcode_scan_usecase.dart';
import 'package:flowhub/domain/usecases/observe_brew_scan_usecase.dart';
import 'package:flowhub/domain/usecases/qr_routing/observe_qr_routing_usecase.dart';
import 'package:flowhub/domain/usecases/qr_routing/save_qr_routing_usecase.dart';
import 'package:flowhub/domain/enums/order_type.dart';
import 'package:flowhub/domain/usecases/observe_calibration_status_usecase.dart';
import 'package:flowhub/domain/usecases/observe_follower_sync_request_usecase.dart';
import 'package:flowhub/domain/usecases/observe_kiosk_order_usecase.dart';
import 'package:flowhub/domain/usecases/observe_leader_update_usecase.dart';
import 'package:flowhub/domain/usecases/observe_nudof_online_usecase.dart';
import 'package:flowhub/domain/usecases/get_nudof_online_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/observe_nudof_power_usecase.dart';
import 'package:flowhub/domain/usecases/observe_wled_online_usecase.dart';
import 'package:flowhub/domain/usecases/get_wled_online_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/observe_machine_progress_usecase.dart';
import 'package:flowhub/domain/usecases/observe_order_connection_usecase.dart';
import 'package:flowhub/domain/usecases/observe_pickup_complete_usecase.dart';
import 'package:flowhub/domain/usecases/observe_printer_connection_usecase.dart';
import 'package:flowhub/domain/usecases/observe_printer_status_usecase.dart';
import 'package:flowhub/domain/usecases/observe_qr_complete_usecase.dart';
import 'package:flowhub/domain/usecases/print_label_usecase.dart';
import 'package:flowhub/domain/usecases/print_receipt_usecase.dart';
import 'package:flowhub/domain/usecases/publish_board_update_usecase.dart';
import 'package:flowhub/domain/usecases/publish_caye_cleaning_usecase.dart';
import 'package:flowhub/domain/usecases/publish_caye_fault_usecase.dart';
import 'package:flowhub/domain/usecases/publish_caye_rinsing_usecase.dart';
import 'package:flowhub/domain/usecases/publish_nudof_dispense_usecase.dart';
import 'package:flowhub/domain/usecases/publish_caye_status_usecase.dart';
import 'package:flowhub/domain/usecases/publish_follower_sync_usecase.dart';
import 'package:flowhub/domain/usecases/publish_kiosk_update_usecase.dart';
import 'package:flowhub/domain/usecases/publish_leader_update_usecase.dart';
import 'package:flowhub/domain/usecases/reconnect_printer_usecase.dart';
import 'package:flowhub/domain/usecases/resolve_menu_options_usecase.dart';
import 'package:flowhub/domain/usecases/restart_app_usecase.dart';
// import 'package:flowhub/domain/usecases/save_live_orders_snapshot_usecase.dart';
import 'package:flowhub/domain/usecases/send_cancel_command_usecase.dart';
import 'package:flowhub/domain/usecases/send_cleaning_command_usecase.dart';
import 'package:flowhub/domain/usecases/send_make_command_usecase.dart';
import 'package:flowhub/domain/usecases/send_query_status_usecase.dart';
import 'package:flowhub/domain/usecases/send_rinsing_command_usecase.dart';
import 'package:flowhub/domain/usecases/send_time_sync_usecase.dart';
import 'package:flowhub/domain/usecases/set_awaiting_detach_usecase.dart';
import 'package:flowhub/domain/usecases/set_caye_api_key_usecase.dart';
import 'package:flowhub/domain/usecases/start_calibration_usecase.dart';
import 'package:flowhub/domain/usecases/sync_recipe_data_usecase.dart';
import 'package:flowhub/presentation/enums/order_tab.dart';
import 'package:flowhub/presentation/widgets/order_label_widget.dart';
import 'package:screenshot/screenshot.dart';

import 'flowhub_state.dart';
import 'label_queue_entry.dart';

part 'flowhub_cubit_barcode.dart';
part 'flowhub_cubit_manufacturing.dart';
part 'flowhub_cubit_printer.dart';
part 'flowhub_cubit_pos_order.dart';
part 'flowhub_cubit_done_sync.dart';
part 'flowhub_cubit_dump.dart';
part 'flowhub_cubit_recall.dart';
part 'flowhub_cubit_label_queue.dart';
part 'flowhub_cubit_sod_eod.dart';
part 'flowhub_cubit_known_devices.dart';
part 'flowhub_cubit_qr_routing.dart';

// Dummy orderNo shared by every queue item startConsecutiveShotTest() adds —
// never matches a real Order, so _updateSubItemByIndex silently no-ops for
// these; also used by _applyProgressToSubItem (flowhub_cubit_manufacturing.dart)
// to recognize a completion as belonging to the shot test, for the
// shotTestCompleted/shotTestFinishedAt bookkeeping.
const _shotTestOrderNo = '__shot_test__';

@injectable
class FlowHubCubit extends Cubit<FlowHubState> {
  final CompleteCookingUseCase _completeCooking;
  final CompletePickupUseCase _completePickup;
  final NotifyOrderCancelledUseCase _notifyOrderCancelled;
  final NotifyOrderDumpUseCase _notifyOrderDump;
  final NotifyOrderRecallUseCase _notifyOrderRecall;
  final NotifyOrderDoneUseCase _notifyOrderDone;
  final GetStoreOperationSettingsUseCase _getStoreOperationSettings;
  final GetSodEodRecordUseCase _getSodEodRecord;
  final SaveSodEodRecordUseCase _saveSodEodRecord;
  final ObserveSodEodSignalUseCase _observeSodEodSignal;
  final PublishSodEodEventUseCase _publishSodEodEvent;
  final PublishStoreStatusUseCase _publishStoreStatus;
  final GetPendingOrderSyncCountUseCase _getPendingOrderSyncCount;
  final GetFleetSnapshotUseCase _getFleetSnapshot;
  final ObserveFleetHeartbeatsUseCase _observeFleetHeartbeats;
  final ObserveKnownDevicesUseCase _observeKnownDevices;
  final RegisterKnownDeviceUseCase _registerKnownDevice;
  final RemoveKnownDeviceUseCase _removeKnownDevice;
  final ReplaceKnownDevicesUseCase _replaceKnownDevices;
  StreamSubscription<FleetHeartbeatEvent>? _knownDeviceHeartbeatSubscription;
  StreamSubscription<List<KnownDevice>>? _knownDevicesSubscription;
  // The known device ids in order (see flowhub_cubit_known_devices.dart).
  List<String> _knownDeviceIds = const <String>[];
  bool _knownDevicesLoaded = false;
  // Shortly after start, a device status that turns on may only be the
  // broker's retained one: it does not bring back a removed device.
  bool _knownDevicesSettled = false;
  final ConnectOrderSocketUseCase _connectOrderSocket;
  final DisconnectOrderSocketUseCase _disconnectOrderSocket;
  final ObserveOrderConnectionUseCase _observeOrderConnection;
  // final ObserveBarcodeScanUseCase _observeBarcodeScan;
  // Brew scans with their reader (the reader's machine setting applies).
  final ObserveBrewScanUseCase _observeBrewScan;
  final ObserveQrRoutingUseCase _observeQrRouting;
  final SaveQrRoutingUseCase _saveQrRouting;
  StreamSubscription<QrRoutingSettings>? _qrRoutingSubscription;
  final ObserveQrCompleteUseCase _observeQrComplete;
  final ObservePickupCompleteUseCase _observePickupComplete;
  final ObserveKioskOrderUseCase _observeKioskOrder;
  final ObserveMachineProgressUseCase _observeMachineProgress;
  final CheckMachineAvailabilityUseCase _checkMachineAvailability;
  // Sent alongside _checkMachineAvailability (0x23) right before a brew
  // attempt — 0x23 answers "can THIS recipe be made right now", 0x31
  // answers "what's the machine's overall state" (cleaning/rinsing
  // wait-or-progress, fault presence + list). Reception-side is
  // observational only for now (see CayeMachineDataSource._handleIncoming's
  // 0x31 branch) — the real response's field shape hasn't been seen yet.
  final SendQueryStatusUseCase _sendQueryStatus;
  final SendMakeCommandUseCase _sendMakeCommand;
  final SendCancelCommandUseCase _sendCancelCommand;
  final ObservePrinterStatusUseCase _observePrinterStatus;
  final ObservePrinterConnectionUseCase _observePrinterConnection;
  final ObserveMachineConnectionUseCase _observeMachineConnection;
  final GetMachineConnectionSnapshotUseCase _getMachineConnectionSnapshot;
  // Nudof plug reachability — unlike the two above, sourced identically on
  // both roles (see the _init() call site and FlowHubState.isNudofOnline).
  final ObserveNudofOnlineUseCase _observeNudofOnline;
  final GetNudofOnlineSnapshotUseCase _getNudofOnlineSnapshot;
  // Each WLED guidance light's own presence — same reasoning/sourcing as
  // the Nudof plug pair above (see _initWledOnline).
  final ObserveWledOnlineUseCase _observeWledOnline;
  final GetWledOnlineSnapshotUseCase _getWledOnlineSnapshot;
  // Raw apower readings from the Shelly plug — drives the real Nudof
  // dispensing start/end detector (see _handleNudofPowerReading), distinct
  // from NudofControlCubit's own identical-looking but independent
  // TEST/LOG-ONLY detector on the separate Nudof Machine Control screen.
  final ObserveNudofPowerUseCase _observeNudofPower;
  final PrintLabelUseCase _printLabel;
  final PrintReceiptUseCase _printReceipt;
  final ReconnectPrinterUseCase _reconnectPrinter;
  final SetAwaitingDetachUseCase _setAwaitingDetach;
  final AppendOrderHistoryUseCase _appendOrderHistory;
  final StartCalibrationUseCase _startCalibration;
  final SyncRecipeDataUseCase _syncRecipeData;
  final GetMenuInfoUseCase _getMenuInfo;
  final GetMenuInfoBySkuUseCase _getMenuInfoBySku;
  final GetRecipeTimingUseCase _getRecipeTiming;
  final GetRecipeDispenserUseCase _getRecipeDispenser;
  final GetRecipeImageUseCase _getRecipeImage;
  final GetRecipeVersionUseCase _getRecipeVersion;
  final GetRecipeIngredientLabelsUseCase _getRecipeIngredientLabels;
  final GetRecipePopupIngredientsUseCase _getRecipePopupIngredients;
  final GetLabelOptionsUseCase _getLabelOptions;
  final GetMenuIngredientsUseCase _getMenuIngredients;
  final ResolveMenuOptionsUseCase _resolveMenuOptions;
  final ObserveCalibrationStatusUseCase _observeCalibrationStatus;
  final DisposeMachineUseCase _disposeMachine;
  final DisposePrinterUseCase _disposePrinter;

  // Reboot feature (real OS-level process kill+relaunch, see
  // RestartAppUseCase / MainActivity.kt's "restartApp") — order persistence
  // only matters for the leader, the only role where state.orders is
  // authoritative (a follower just mirrors the leader's next broadcast on
  // restart, see _initAsFollower).
  final RestartAppUseCase _restartApp;
  // Replaced by [_orderStore] (the SQLite order table).
  // final SaveLiveOrdersSnapshotUseCase _saveLiveOrdersSnapshot;
  // final LoadLiveOrdersSnapshotUseCase _loadLiveOrdersSnapshot;
  // final ClearLiveOrdersSnapshotUseCase _clearLiveOrdersSnapshot;

  // FlowUpdater link (see FlowUpdaterService): the device record is only
  // logged for now (no UI yet), and the leader answers update.imminent
  // with ACK/BUSY through [_isBusyForUpdate].
  final DeviceRepository _deviceRepository;
  final SetUpdateBusyCheckUseCase _setUpdateBusyCheck;
  StreamSubscription<void>? _deviceInfoChangedSubscription;

  // Flow Cloud (leader only): the session starts once FlowUpdater reports a
  // registered device.
  final CloudRepository _cloud;

  // The local order table (leader only): keeps the live orders across a
  // restart and syncs every order change to Flow Manager.
  final OrderStoreRepository _orderStore;

  /// Order versions Flow Manager rejected for good (leader only).
  Stream<OrderSyncRejection> get orderSyncRejections => _orderStore.rejections;

  // Flow Log (leader only): records the store's MQTT traffic and syncs it
  // to Flow Manager.
  final FlowLogRepository _flowLog;

  /// Log batches Flow Manager rejected for good (leader only).
  Stream<FlowLogRejection> get flowLogRejections => _flowLog.rejections;

  // POS (Smaregi) orders from Flow Cloud (leader only) — see
  // flowhub_cubit_pos_order.dart. Handled one at a time through
  // [_posOrderQueue]; cancel alerts for staff go out on [posCancelAlerts].
  final PosOrderRepository _posOrders;
  final DecidePosOrderUseCase _decidePosOrder;
  StreamSubscription<PosOrderMessage>? _posOrderSubscription;
  Future<void> _posOrderQueue = Future<void>.value();
  final StreamController<String> _posCancelAlertController =
      StreamController<String>.broadcast();

  /// "Cancelled at POS" alerts for orders that were already brewing or done.
  Stream<String> get posCancelAlerts => _posCancelAlertController.stream;

  // Live orders are saved shortly after every change (leader only), so they
  // survive a crash or restart — not just a manual Reboot. Nothing is saved
  // until the previous run's orders are restored, so an early empty state
  // can't overwrite them.
  static const _persistOrdersDelay = Duration(seconds: 1);
  Timer? _persistOrdersTimer;
  bool _liveOrdersRestored = false;

  // Leader/follower sync (see FlowHubIdentity) — leader broadcasts full
  // state on every change and executes whatever followers ask for; a
  // follower has none of the subscriptions above at all, and instead just
  // mirrors whatever the leader broadcasts.
  final ObserveLeaderUpdateUseCase _observeLeaderUpdate;
  // DONE order sync (interim, see flowhub_cubit_done_sync.dart).
  final ObserveDoneOrdersUseCase _observeDoneOrders;
  final PublishDoneOrdersUseCase _publishDoneOrders;
  final ObserveFollowerSyncRequestUseCase _observeFollowerSyncRequest;
  final PublishLeaderUpdateUseCase _publishLeaderUpdate;
  final PublishFollowerSyncUseCase _publishFollowerSync;
  final PublishBoardUpdateUseCase _publishBoardUpdate;
  final PublishKioskUpdateUseCase _publishKioskUpdate;
  // Caye machine diagnostics (0x30/0x31/0x12/0x03) — published on their own
  // dedicated topics as soon as they're observed, independent of whether a
  // brew task is currently queued (see _handleMachineProgress's early
  // branches for these codes).
  final PublishCayeFaultUseCase _publishCayeFault;
  final PublishCayeStatusUseCase _publishCayeStatus;
  final PublishCayeRinsingUseCase _publishCayeRinsing;
  final PublishNudofDispenseUseCase _publishNudofDispense;
  final PublishCayeCleaningUseCase _publishCayeCleaning;
  // Caye commands a follower might ask for — kept here (not just in
  // CayeManagementCubit) because this cubit is the one instance that's
  // always alive for the app's lifetime, so a follower's request can't be
  // missed just because the leader's own Caye Machine Control screen isn't
  // currently open.
  final SendRinsingCommandUseCase _sendRinsingCommand;
  final SendCleaningCommandUseCase _sendCleaningCommand;
  final SendTimeSyncUseCase _sendTimeSync;
  final SetCayeApiKeyUseCase _setCayeApiKey;
  // Caye/Nudof WLED guidance lights — see _handlePrinterStatus (Nudof-on at
  // label-detach) and _handleMachineProgress's 0x22 status=3 branch
  // (Caye-off at brew-complete) for the actual per-drink flow.
  final PublishWledApiUseCase _publishWledApi;

  final ScreenshotController _screenshotController = ScreenshotController();

  StreamSubscription<bool>? _connectionSubscription;
  // StreamSubscription<String>? _barcodeScanSubscription;
  StreamSubscription<({String raw, String source})>? _barcodeScanSubscription;
  // StreamSubscription<String>? _qrCompleteSubscription;
  // StreamSubscription<({String orderNo, String menuName})>?
  // _pickupCompleteSubscription;
  // StreamSubscription<({String raw, String source})>? _qrCompleteSubscription;
  StreamSubscription<({String raw, String source, String eventId})>? _qrCompleteSubscription;
  StreamSubscription<({String orderNo, String menuName, String source})>?
  _pickupCompleteSubscription;
  StreamSubscription<Order>? _kioskOrderSubscription;
  StreamSubscription<ExtractionProgress>? _machineProgressSubscription;
  // StreamSubscription<bool>? _printerStatusSubscription;
  StreamSubscription<LabelPrinterEvent>? _printerStatusSubscription;
  StreamSubscription<bool>? _printerConnectionSubscription;
  StreamSubscription<bool>? _cayeConnectionSubscription;
  StreamSubscription<bool>? _nudofOnlineSubscription;
  StreamSubscription<({WledDevice device, bool online})>?
      _wledOnlineSubscription;
  StreamSubscription<NudofPowerReading>? _nudofPowerSubscription;

  // The sub-item currently waiting on a real Nudof dispense, claimed at
  // label-detach (see _startWledGuidanceForDetachedLabel) and released
  // either by the power-based end-of-dispense detection below or, as a
  // safety net if that signal is ever missed, by _handleScanHandoffForWledGuidance
  // — see _handleNudofPowerReading's doc comment for why a timer-based
  // fallback was rejected in favor of reusing that already-guaranteed event.
  // Single pointer, not a queue — relies on the same "Nudof is a one-
  // person-at-a-time manual station" assumption _startWledGuidanceForDetachedLabel
  // already makes; a second label detached before this one's dispense ends
  // just overwrites it (same graceful-overwrite behavior as the WLED
  // off-then-on pattern elsewhere), with a bigger queue-based redesign
  // deferred until that's shown to be a real problem in practice.
  ({String orderNo, int subItemIndex})? _activeNudofItem;
  bool _isNudofDispensing = false;
  // Last apower reading seen while NOT flagged as dispensing — tracks slow
  // drift in Nudof's idle power draw instead of a single hardcoded number.
  // Seeded from the first reading ever received.
  double? _nudofBaseline;
  // UNCONFIRMED placeholders — tune from real on-site readings (idle ~19-
  // 20W observed; a 10g water pour spiked to 23-28W, syrup/larger pours much
  // higher). No consecutive-reading streak requirement (unlike
  // NudofControlCubit's test detector): the Shelly plug only pushes a new
  // reading "on significant change", so a single dispense may only ever
  // produce one elevated reading and one dropped-back reading, never two
  // in a row — requiring a streak could make real events undetectable.
  static const double _nudofDispensingStartDeltaWatts = 3.0;
  static const double _nudofDispensingEndDeltaWatts = 1.0;
  StreamSubscription<String>? _calibrationStatusSubscription;
  StreamSubscription<LeaderUpdateMessage>? _leaderUpdateSubscription;
  // ── DONE order sync (interim, see flowhub_cubit_done_sync.dart) ──
  StreamSubscription<DoneOrdersMessage>? _doneOrdersSubscription;
  // Leader: DONE keys already sent to followers.
  Set<String> _broadcastDoneKeys = <String>{};
  // Follower: unfinished orders from the last leader/update, its own DONE
  // list (by DoneSyncKeys.keyOf), and the leader's DONE count/digest.
  List<Order> _followerActiveOrders = <Order>[];
  final Map<String, Order> _followerDoneOrders = <String, Order>{};
  int _leaderDoneCount = 0;
  String _leaderDoneDigest = '';
  // Follower: resync parts collected per batch.
  final Map<String, Map<int, List<Order>>> _doneResyncParts =
      <String, Map<int, List<Order>>>{};
  Timer? _doneCheckTimer;
  DateTime? _lastDoneResyncRequestAt;
  StreamSubscription<FollowerSyncRequest>? _followerSyncRequestSubscription;

  int _leaderUpdateVersion = 0;
  int _lastAppliedLeaderVersion = -1;
  int _followerSyncSeq = 0;

  // Throttles [_broadcastLeaderUpdate] so a burst of rapid state changes
  // (e.g. the printer's paper sensor flipping ATTACHED/DETACHED several
  // times a second while a print job feeds through) collapses into one
  // publish per [_broadcastMinInterval] instead of one per emit() — real
  // devices were seen receiving nothing but empty payloads on
  // beta/flowhub/leader/update once the leader published several times a
  // second, consistent with the broker's flood/flapping protection kicking
  // in (see the "persistent session" comment in mqtt_data_source.dart).
  static const _broadcastMinInterval = Duration(milliseconds: 500);
  DateTime? _lastBroadcastAt;
  Timer? _pendingBroadcastTimer;

  final List<ManufacturingQueueItem> _manufacturingQueue = [];
  bool _isMachineBusy = false;
  bool _acceptMachinePackets = false;
  bool _isWaitingForCleanStart = false;
  bool _isRetrying = false;
  Timer? _availabilityTimer;

  final List<ManufacturingQueueItem> _pendingPrintJobs = [];
  bool _isPrinting = false;

  /// Print jobs that have been sent to the printer and are waiting for the
  /// physical DETACHED signal (label peeled off) before the order enters
  /// BREW. [sawAttached] starts false and only flips true once a real
  /// ATTACHED tick is observed for this job — a DETACHED tick before that
  /// doesn't mean "peeled off", it just means the label hasn't physically
  /// reached the sensor yet (print/cut still in flight), so it must be
  /// ignored rather than resolving the job early. See [_handlePrinterStatus].
  // final List<({String orderNo, int subItemIndex, bool sawAttached})> _awaitingDetachQueue = [];
  ///
  /// [labelId] tags the label at the printer (1–255, see [_nextLabelId]);
  /// [printed] flips true when the printer reports that label cut
  /// ([LabelPrintedEvent]). Once the printer has sent any such report
  /// ([_receiptIdSupported]), removal is judged only from sensor states
  /// AFTER [printed] — see [_handlePrinterStatus].
  final List<_LabelJob> _awaitingDetachQueue = [];

  /// Last label id handed to the printer; cycles 1–255.
  int _nextLabelId = 0;

  /// True once the printer has answered any label with a printed report —
  /// until then the old ATTACHED→DETACHED rule stays in charge.
  bool _receiptIdSupported = false;

  /// The job being captured/sent right now (between [_processPrintQueue]
  /// starting it and the print call returning) and its label id.
  ManufacturingQueueItem? _inFlightPrintJob;
  int _inFlightLabelId = 0;

  /// Set when [_dropLabelJobs] drops [_inFlightPrintJob]: once sent, it is
  /// not put in [_awaitingDetachQueue].
  bool _inFlightDropped = false;

  /// A printed report that arrived before its job reached
  /// [_awaitingDetachQueue] (only possible for the in-flight label).
  int? _earlyPrintedLabelId;

  /// Recomputes every active estimated-time gauge phase (see SubItem's
  /// phase-tracking fields) and re-emits — the Caye machine's own real
  /// telemetry (0x24 packets) drives its own items directly instead, this
  /// timer only interpolates phases that have no real signal to follow
  /// (Nudof, which has no data channel at all).
  static const _gaugeTickInterval = Duration(milliseconds: 500);
  Timer? _gaugeTickTimer;

  // Fires once at the next local-midnight rollover and triggers a full,
  // order-clearing reboot (see rebootClearingOrders) — without this, a
  // manual Reboot's deliberate order-preservation would let orders
  // accumulate across the exhibition forever. Leader-only: a follower's
  // order list is never authoritative, so it has nothing to reset and no
  // reason to restart on its own schedule.
  Timer? _dailyRolloverTimer;

  // Leader-only: looks for CALL orders past the DUMP time (see
  // flowhub_cubit_dump.dart).
  Timer? _dumpCheckTimer;

  /// Complete scans of one cup label that recall it (RECALL by QR, see
  /// flowhub_cubit_recall.dart); FlowHub shows the progress as n/this.
  static const int recallScansNeeded = 3;

  /// How long the scans of one RECALL may take, counted from the first.
  static const Duration recallScanWindow = Duration(seconds: 5);

  // RECALL by QR: per cup (`orderNo#index`), clears the scan progress once
  // the scan window has passed.
  final Map<String, Timer> _recallScanTimers = <String, Timer>{};

  // Print jobs of recalled cups (`orderNo#index`) still waiting in
  // [_pendingPrintJobs]: they stay ahead of the other jobs.
  final Set<String> _recallPrintKeys = <String>{};


  // Leader only: retries the label printer connection while it is off (see
  // flowhub_cubit_label_queue.dart).
  Timer? _printerRetryTimer;

  // Leader only: SOD / EOD (see flowhub_cubit_sod_eod.dart).
  SodEodRecord _sodEod = const SodEodRecord();
  bool _sodEodLoaded = false;
  Future<void> _sodEodSave = Future<void>.value();
  StreamSubscription<SodEodSignal>? _sodEodSignalSubscription;

  FlowHubCubit({
    required CompleteCookingUseCase completeCooking,
    required CompletePickupUseCase completePickup,
    required NotifyOrderCancelledUseCase notifyOrderCancelled,
    required NotifyOrderDumpUseCase notifyOrderDump,
    required NotifyOrderRecallUseCase notifyOrderRecall,
    required NotifyOrderDoneUseCase notifyOrderDone,
    required GetStoreOperationSettingsUseCase getStoreOperationSettings,
    required GetSodEodRecordUseCase getSodEodRecord,
    required SaveSodEodRecordUseCase saveSodEodRecord,
    required ObserveSodEodSignalUseCase observeSodEodSignal,
    required PublishSodEodEventUseCase publishSodEodEvent,
    required PublishStoreStatusUseCase publishStoreStatus,
    required GetPendingOrderSyncCountUseCase getPendingOrderSyncCount,
    required GetFleetSnapshotUseCase getFleetSnapshot,
    required ObserveFleetHeartbeatsUseCase observeFleetHeartbeats,
    required ObserveKnownDevicesUseCase observeKnownDevices,
    required RegisterKnownDeviceUseCase registerKnownDevice,
    required RemoveKnownDeviceUseCase removeKnownDevice,
    required ReplaceKnownDevicesUseCase replaceKnownDevices,
    required ConnectOrderSocketUseCase connectOrderSocket,
    required DisconnectOrderSocketUseCase disconnectOrderSocket,
    required ObserveOrderConnectionUseCase observeOrderConnection,
    // required ObserveBarcodeScanUseCase observeBarcodeScan,
    required ObserveBrewScanUseCase observeBrewScan,
    required ObserveQrRoutingUseCase observeQrRouting,
    required SaveQrRoutingUseCase saveQrRouting,
    required ObserveQrCompleteUseCase observeQrComplete,
    required ObservePickupCompleteUseCase observePickupComplete,
    required ObserveKioskOrderUseCase observeKioskOrder,
    required ObserveMachineProgressUseCase observeMachineProgress,
    required CheckMachineAvailabilityUseCase checkMachineAvailability,
    required SendQueryStatusUseCase sendQueryStatus,
    required SendMakeCommandUseCase sendMakeCommand,
    required SendCancelCommandUseCase sendCancelCommand,
    required ObservePrinterStatusUseCase observePrinterStatus,
    required ObservePrinterConnectionUseCase observePrinterConnection,
    required ObserveMachineConnectionUseCase observeMachineConnection,
    required GetMachineConnectionSnapshotUseCase getMachineConnectionSnapshot,
    required ObserveNudofOnlineUseCase observeNudofOnline,
    required GetNudofOnlineSnapshotUseCase getNudofOnlineSnapshot,
    required ObserveWledOnlineUseCase observeWledOnline,
    required GetWledOnlineSnapshotUseCase getWledOnlineSnapshot,
    required ObserveNudofPowerUseCase observeNudofPower,
    required PrintLabelUseCase printLabel,
    required PrintReceiptUseCase printReceipt,
    required ReconnectPrinterUseCase reconnectPrinter,
    required SetAwaitingDetachUseCase setAwaitingDetach,
    required AppendOrderHistoryUseCase appendOrderHistory,
    required StartCalibrationUseCase startCalibration,
    required SyncRecipeDataUseCase syncRecipeData,
    required GetMenuInfoUseCase getMenuInfo,
    required GetMenuInfoBySkuUseCase getMenuInfoBySku,
    required GetRecipeTimingUseCase getRecipeTiming,
    required GetRecipeDispenserUseCase getRecipeDispenser,
    required GetRecipeImageUseCase getRecipeImage,
    required GetRecipeVersionUseCase getRecipeVersion,
    required GetRecipeIngredientLabelsUseCase getRecipeIngredientLabels,
    required GetRecipePopupIngredientsUseCase getRecipePopupIngredients,
    required GetLabelOptionsUseCase getLabelOptions,
    required GetMenuIngredientsUseCase getMenuIngredients,
    required ResolveMenuOptionsUseCase resolveMenuOptions,
    required ObserveCalibrationStatusUseCase observeCalibrationStatus,
    required DisposeMachineUseCase disposeMachine,
    required DisposePrinterUseCase disposePrinter,
    required RestartAppUseCase restartApp,
    // required SaveLiveOrdersSnapshotUseCase saveLiveOrdersSnapshot,
    // required LoadLiveOrdersSnapshotUseCase loadLiveOrdersSnapshot,
    // required ClearLiveOrdersSnapshotUseCase clearLiveOrdersSnapshot,
    required DeviceRepository deviceRepository,
    required SetUpdateBusyCheckUseCase setUpdateBusyCheck,
    required CloudRepository cloud,
    required OrderStoreRepository orderStore,
    required FlowLogRepository flowLog,
    required PosOrderRepository posOrders,
    required DecidePosOrderUseCase decidePosOrder,
    required ObserveLeaderUpdateUseCase observeLeaderUpdate,
    required ObserveDoneOrdersUseCase observeDoneOrders,
    required PublishDoneOrdersUseCase publishDoneOrders,
    required ObserveFollowerSyncRequestUseCase observeFollowerSyncRequest,
    required PublishLeaderUpdateUseCase publishLeaderUpdate,
    required PublishFollowerSyncUseCase publishFollowerSync,
    required PublishBoardUpdateUseCase publishBoardUpdate,
    required PublishKioskUpdateUseCase publishKioskUpdate,
    required PublishCayeFaultUseCase publishCayeFault,
    required PublishCayeStatusUseCase publishCayeStatus,
    required PublishCayeRinsingUseCase publishCayeRinsing,
    required PublishNudofDispenseUseCase publishNudofDispense,
    required PublishCayeCleaningUseCase publishCayeCleaning,
    required SendRinsingCommandUseCase sendRinsingCommand,
    required SendCleaningCommandUseCase sendCleaningCommand,
    required SendTimeSyncUseCase sendTimeSync,
    required SetCayeApiKeyUseCase setCayeApiKey,
    required PublishWledApiUseCase publishWledApi,
  }) : _completeCooking = completeCooking,
       _completePickup = completePickup,
       _notifyOrderCancelled = notifyOrderCancelled,
       _notifyOrderDump = notifyOrderDump,
       _notifyOrderRecall = notifyOrderRecall,
       _notifyOrderDone = notifyOrderDone,
       _getStoreOperationSettings = getStoreOperationSettings,
       _getSodEodRecord = getSodEodRecord,
       _saveSodEodRecord = saveSodEodRecord,
       _observeSodEodSignal = observeSodEodSignal,
       _publishSodEodEvent = publishSodEodEvent,
       _publishStoreStatus = publishStoreStatus,
       _getPendingOrderSyncCount = getPendingOrderSyncCount,
       _getFleetSnapshot = getFleetSnapshot,
       _observeFleetHeartbeats = observeFleetHeartbeats,
       _observeKnownDevices = observeKnownDevices,
       _registerKnownDevice = registerKnownDevice,
       _removeKnownDevice = removeKnownDevice,
       _replaceKnownDevices = replaceKnownDevices,
       _connectOrderSocket = connectOrderSocket,
       _disconnectOrderSocket = disconnectOrderSocket,
       _observeOrderConnection = observeOrderConnection,
       // _observeBarcodeScan = observeBarcodeScan,
       _observeBrewScan = observeBrewScan,
       _observeQrRouting = observeQrRouting,
       _saveQrRouting = saveQrRouting,
       _observeQrComplete = observeQrComplete,
       _observePickupComplete = observePickupComplete,
       _observeKioskOrder = observeKioskOrder,
       _observeMachineProgress = observeMachineProgress,
       _checkMachineAvailability = checkMachineAvailability,
       _sendQueryStatus = sendQueryStatus,
       _sendMakeCommand = sendMakeCommand,
       _sendCancelCommand = sendCancelCommand,
       _observePrinterStatus = observePrinterStatus,
       _observePrinterConnection = observePrinterConnection,
       _observeMachineConnection = observeMachineConnection,
       _getMachineConnectionSnapshot = getMachineConnectionSnapshot,
       _observeNudofOnline = observeNudofOnline,
       _getNudofOnlineSnapshot = getNudofOnlineSnapshot,
       _observeWledOnline = observeWledOnline,
       _getWledOnlineSnapshot = getWledOnlineSnapshot,
       _observeNudofPower = observeNudofPower,
       _printLabel = printLabel,
       _printReceipt = printReceipt,
       _reconnectPrinter = reconnectPrinter,
       _setAwaitingDetach = setAwaitingDetach,
       _appendOrderHistory = appendOrderHistory,
       _startCalibration = startCalibration,
       _syncRecipeData = syncRecipeData,
       _getMenuInfo = getMenuInfo,
       _getMenuInfoBySku = getMenuInfoBySku,
       _getRecipeTiming = getRecipeTiming,
       _getRecipeDispenser = getRecipeDispenser,
       _getRecipeImage = getRecipeImage,
       _getRecipeVersion = getRecipeVersion,
       _getRecipeIngredientLabels = getRecipeIngredientLabels,
       _getRecipePopupIngredients = getRecipePopupIngredients,
       _getLabelOptions = getLabelOptions,
       _getMenuIngredients = getMenuIngredients,
       _resolveMenuOptions = resolveMenuOptions,
       _observeCalibrationStatus = observeCalibrationStatus,
       _disposeMachine = disposeMachine,
       _disposePrinter = disposePrinter,
       _restartApp = restartApp,
       // _saveLiveOrdersSnapshot = saveLiveOrdersSnapshot,
       // _loadLiveOrdersSnapshot = loadLiveOrdersSnapshot,
       // _clearLiveOrdersSnapshot = clearLiveOrdersSnapshot,
       _deviceRepository = deviceRepository,
       _setUpdateBusyCheck = setUpdateBusyCheck,
       _cloud = cloud,
       _orderStore = orderStore,
       _flowLog = flowLog,
       _posOrders = posOrders,
       _decidePosOrder = decidePosOrder,
       _observeLeaderUpdate = observeLeaderUpdate,
       _observeDoneOrders = observeDoneOrders,
       _publishDoneOrders = publishDoneOrders,
       _observeFollowerSyncRequest = observeFollowerSyncRequest,
       _publishLeaderUpdate = publishLeaderUpdate,
       _publishFollowerSync = publishFollowerSync,
       _publishBoardUpdate = publishBoardUpdate,
       _publishKioskUpdate = publishKioskUpdate,
       _publishCayeFault = publishCayeFault,
       _publishCayeStatus = publishCayeStatus,
       _publishCayeRinsing = publishCayeRinsing,
       _publishNudofDispense = publishNudofDispense,
       _publishCayeCleaning = publishCayeCleaning,
       _sendRinsingCommand = sendRinsingCommand,
       _sendCleaningCommand = sendCleaningCommand,
       _sendTimeSync = sendTimeSync,
       _setCayeApiKey = setCayeApiKey,
       _publishWledApi = publishWledApi,
       super(FlowHubState.initial()) {
    _init();
  }

  /// Connects to the order socket/MQTT (needed by both roles — MQTT is
  /// bundled into the same connect() call), then wires up role-appropriate
  /// subscriptions: the leader owns every real hardware/order-source stream
  /// (see [_initAsLeader]); a follower has none of them and instead mirrors
  /// whatever the leader broadcasts (see [_initAsFollower]).
  void _init() {
    this._startKnownDevices();
    this._startQrRouting();
    unawaited(_connectOrderSocket());
    _initNudofOnline();
    _initWledOnline();
    // Universal like the other two above — the Shelly plug's power topic is
    // broker-broadcast and visible to every FlowHub instance directly.
    _nudofPowerSubscription = _observeNudofPower().listen(_handleNudofPowerReading);
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _initAsFollower();
    } else {
      _initAsLeader();
    }
    _initFlowUpdater();
  }

  /// The Nudof plug's `beta/nudof/online` topic is broker-broadcast and
  /// visible to every FlowHub instance directly (leader or follower) — same
  /// situation as the Raspberry Pi heartbeat row, so this runs unconditionally
  /// here instead of only inside [_initAsLeader] (unlike isCayeConnected/
  /// isPrinterConnected, which only the leader can ever observe for real and
  /// so are mirrored to followers via LeaderUpdateMessage instead).
  void _initNudofOnline() {
    emit(state.copyWith(isNudofOnline: _getNudofOnlineSnapshot()));
    _nudofOnlineSubscription = _observeNudofOnline().listen(
      (online) => emit(state.copyWith(isNudofOnline: online)),
    );
  }

  /// Same reasoning as [_initNudofOnline] — each WLED unit's `.../status`
  /// topic is broker-broadcast and visible to every FlowHub instance
  /// directly, so this also runs unconditionally here rather than only for
  /// the leader.
  void _initWledOnline() {
    final snapshot = _getWledOnlineSnapshot();
    emit(state.copyWith(
      isNudofWledOnline: snapshot[WledDevice.nudof01] ?? false,
      isCayeWledOnline: snapshot[WledDevice.caye01] ?? false,
    ));
    _wledOnlineSubscription = _observeWledOnline().listen((event) {
      switch (event.device) {
        case WledDevice.nudof01:
          emit(state.copyWith(isNudofWledOnline: event.online));
          break;
        case WledDevice.caye01:
          emit(state.copyWith(isCayeWledOnline: event.online));
          break;
      }
    });
  }

  /// 1. Observe order socket connection state
  /// 2. Observe barcode scan events → [_handleBarcodeScan]
  /// 3. Observe pickup complete events → [_handlePickupComplete]
  /// 4. Observe Caye machine progress → [_handleMachineProgress]
  /// 5. Observe printer status → [_handlePrinterStatus]
  /// 6. Observe calibration status → [_handleCalibrationStatus]
  /// 7. Observe follower action requests → [_handleFollowerSyncRequest]
  void _initAsLeader() {
    unawaited(_flowLog.start());
    final Future<void> restore = _restoreLiveOrdersSnapshot();
    unawaited(restore);
    // POS orders wait for the restore, so the duplicate check sees the
    // orders saved before the restart.
    // _posOrderQueue = restore;
    // _scheduleDailyRollover();
    // ...and for SOD / EOD, so their SOD check sees the saved day. The
    // midnight reboot is replaced by EOD (see flowhub_cubit_sod_eod.dart).
    _posOrderQueue = restore.then((_) => this._startSodEod());
    // Both guidance lights power on to idle (solid black) right away, rather
    // than leaving them at whatever real power state they happened to be in
    // before this launch — see _wledIdleCommand's own doc comment for why
    // staying continuously powered (never a real on:false) is the point: it
    // avoids the big off->on current swing suspected of causing Nudof's
    // brownout reboots.
    unawaited(_publishWledApi(WledDevice.nudof01, _wledIdleCommand));
    unawaited(_publishWledApi(WledDevice.caye01, _wledIdleCommand));
    _connectionSubscription = _observeOrderConnection().listen((connected) {
      emit(state.copyWith(isConnected: connected));
    });
    // _barcodeScanSubscription = _observeBarcodeScan().listen(
    //   this._handleBarcodeScan,
    // );
    _barcodeScanSubscription = _observeBrewScan().listen(
      this._handleBrewScan,
    );
    _qrCompleteSubscription = _observeQrComplete().listen(
      this._handleQrComplete,
    );
    _pickupCompleteSubscription = _observePickupComplete().listen(
      _handlePickupComplete,
    );
    _kioskOrderSubscription = _observeKioskOrder().listen(_handleKioskOrder);
    _posOrderSubscription = _posOrders.messages.listen(this._handlePosOrder);
    _machineProgressSubscription = _observeMachineProgress().listen(
      this._handleMachineProgress,
    );
    _printerStatusSubscription = _observePrinterStatus().listen(
      // _handlePrinterStatus,
      _handlePrinterEvent,
    );
    _printerConnectionSubscription = _observePrinterConnection().listen(
      // (connected) => emit(state.copyWith(isPrinterConnected: connected)),
      // Also reconnects automatically and stops / resumes label printing.
      this._handlePrinterConnection,
    );
    // Seed from the CURRENT connection state first — connectionStream is a
    // plain broadcast stream that only replays FUTURE transitions, so if
    // Caye is already connected by the time this cubit starts, no new
    // transition may ever fire and the Device Management screen would show
    // OFF forever despite a real, live connection (same reasoning as
    // CayeManagementCubit's own seeding).
    emit(state.copyWith(isCayeConnected: _getMachineConnectionSnapshot()));
    _cayeConnectionSubscription = _observeMachineConnection().listen(
      (connected) => emit(state.copyWith(isCayeConnected: connected)),
    );
    _calibrationStatusSubscription = _observeCalibrationStatus().listen(
      _handleCalibrationStatus,
    );
    _followerSyncRequestSubscription = _observeFollowerSyncRequest().listen(
      _handleFollowerSyncRequest,
    );
    _gaugeTickTimer = Timer.periodic(_gaugeTickInterval, (_) => _tickGaugePhases());
    _startDumpCheck();
  }

  /// No hardware/order-source subscriptions at all — this device's state is
  /// entirely a mirror of whatever the leader last broadcast.
  void _initAsFollower() {
    _leaderUpdateSubscription = _observeLeaderUpdate().listen(_handleLeaderUpdate);
    _doneOrdersSubscription = _observeDoneOrders().listen(_handleDoneOrders);
  }

  // ── FlowUpdater ───────────────────────────────────────────────────────────

  /// 1. Leader only: register [_isBusyForUpdate] as the update.imminent
  ///    answer. A follower registers nothing, so FlowUpdater gets ACK — its
  ///    state is only a mirror and comes back from the leader's next
  ///    broadcast after the restart.
  /// 2. Load the device record once → [_loadDeviceInfo] (log only for now).
  /// 3. Reload it whenever FlowUpdater reports `device.changed`.
  void _initFlowUpdater() {
    if (FlowHubIdentity.role == FlowHubRole.leader) {
      _setUpdateBusyCheck(_isBusyForUpdate);
    }
    unawaited(_loadDeviceInfo());
    _deviceInfoChangedSubscription = _deviceRepository.deviceInfoChanges.listen(
      (_) => unawaited(_loadDeviceInfo()),
    );
  }

  /// Reads the device record from FlowUpdater and logs it.
  /// 1. Leader only: starts (or restarts) the Flow Cloud session as the
  ///    store and device in the record — see [_startCloud].
  Future<void> _loadDeviceInfo() async {
    final Device device;
    try {
      device = await _deviceRepository.getDeviceInfo();
    } catch (e) {
      Log.w('FlowHub', 'getDeviceInfo failed: $e');
      return;
    }
    if (isClosed) return;
    Log.i('FlowHub', 'Device info loaded: $device');
    if (FlowHubIdentity.role == FlowHubRole.leader) {
      unawaited(_startCloud(device));
    }
  }

  /// Connects to Flow Cloud as [device]'s store and hub. Logs and waits for
  /// the next `device.changed` when the device is not registered yet. Order
  /// sync starts with the session and resends whatever is still pending.
  Future<void> _startCloud(Device device) async {
    try {
      final CloudIdentity? identity = await _cloud.start(device);
      Log.i(
        'FlowHub',
        identity == null
            ? 'Cloud session waits for device registration'
            : 'Cloud session started as $identity',
      );
    } catch (e) {
      Log.w('FlowHub', 'Cloud session failed: $e');
    }
  }

  /// Saves [orders] as the live orders in the local order table, which also
  /// syncs the changed ones to Flow Manager. A failure is only logged: the
  /// next change saves again.
  Future<void> _saveOrders(List<Order> orders) => _orderStore
      .save(orders)
      .catchError((Object e) => Log.w('FlowHub', 'Order save failed: $e'));

  /// FlowUpdater's update.imminent check (leader only):
  /// 1. BUSY while any order is not DONE (NEW / BREW / CALL), or while the
  ///    manufacturing queue still holds work.
  /// 2. Otherwise save the live orders (all DONE) like
  ///    [rebootPreservingOrders] does, so they survive the update restart,
  ///    then answer ACK.
  Future<bool> _isBusyForUpdate() async {
    final int activeOrders =
        state.orders.where((o) => o.currentTab != OrderTab.done).length;
    if (activeOrders > 0 || _manufacturingQueue.isNotEmpty) {
      Log.i(
        'FlowHub',
        'Update deferred: $activeOrders active order(s), '
        '${_manufacturingQueue.length} queued manufacturing task(s)',
      );
      return true;
    }
    if (state.orders.isNotEmpty) {
      // await _saveLiveOrdersSnapshot(state.orders);
      await _saveOrders(state.orders);
    }
    Log.i(
      'FlowHub',
      'Update allowed: no active orders (${state.orders.length} DONE saved)',
    );
    return false;
  }

  /// Restores whatever [rebootPreservingOrders] last saved right before this
  /// process was killed, then clears the snapshot so an unrelated later
  /// restart (e.g. a crash, or the daily rollover) doesn't replay it again.
  /// A normal cold boot (not preceded by a manual Reboot) simply finds
  /// nothing to restore — [LoadLiveOrdersSnapshotUseCase] returns an empty
  /// list, so [state] is left at its already-empty initial value.
  ///
  /// The snapshot is no longer cleared after loading: live orders are now
  /// saved after every change (see [_persistLiveOrders]), so the file always
  /// holds the current orders. Only the daily rollover clears it.
  Future<void> _restoreLiveOrdersSnapshot() async {
    // final orders = (await _loadLiveOrdersSnapshot(null)).fold(
    //   (_) => const <Order>[],
    //   (r) => r,
    // );
    final List<Order> orders = await _orderStore.loadLive().catchError((
      Object e,
    ) {
      Log.e('FlowHub', 'Order restore failed: $e');
      return const <Order>[];
    });
    // The daily rollover only runs if the app is up at midnight. When the
    // device was off then (e.g. the battery ran out), drop the orders
    // received before today here instead, so the board starts the day
    // empty and today's restarted kiosk numbers don't collide with
    // yesterday's (a same-number order is ignored as a duplicate).
    // final DateTime now = DateTime.now();
    // final DateTime todayStart = DateTime(now.year, now.month, now.day);
    // final List<Order> todays = orders
    //     .where(
    //       (Order o) =>
    //           o.receivedAt == null || !o.receivedAt!.isBefore(todayStart),
    //     )
    //     .toList();
    // if (todays.length != orders.length) {
    //   Log.i(
    //     'FlowHub',
    //     'Dropped ${orders.length - todays.length} order(s) from before '
    //         'today (missed daily rollover)',
    //   );
    //   // Takes the dropped orders off the stored board (live = 0), same as
    //   // the rollover's clearLive; their sync rows are kept.
    //   await _orderStore.save(todays).catchError((Object e) {
    //     Log.e('FlowHub', 'Stale order cleanup failed: $e');
    //   });
    // }
    // Every saved order is kept now: the board is cleared at EOD (see
    // flowhub_cubit_sod_eod.dart), which also runs when the EOD signal was
    // missed (on the next day's SOD), and a restart in a 24-hour store must
    // not drop the orders in progress.
    final List<Order> todays = orders;
    _liveOrdersRestored = true;
    // if (orders.isNotEmpty) {
    //   emit(state.copyWith(orders: orders));
    // }
    if (todays.isNotEmpty) {
      emit(state.copyWith(orders: todays));
    }
    // await _clearLiveOrdersSnapshot(null);
  }

  /// Schedules a one-shot [rebootClearingOrders] for the next local
  /// midnight — a fresh process recomputes its own next midnight on launch,
  /// so there's no need to reschedule after it fires.
  // Replaced by EOD (see flowhub_cubit_sod_eod.dart).
  // void _scheduleDailyRollover() {
  //   final now = DateTime.now();
  //   final nextMidnight = DateTime(now.year, now.month, now.day + 1);
  //   _dailyRolloverTimer?.cancel();
  //   _dailyRolloverTimer = Timer(
  //     nextMidnight.difference(now),
  //     rebootClearingOrders,
  //   );
  // }

  /// Drawer "Reboot" button — resolves the stuck-print-queue problem (a
  /// printer error can leave `_awaitingDetachQueue`/`_pendingPrintJobs`
  /// permanently blocked, with no timeout) via a real process kill+relaunch
  /// rather than a soft in-memory reset, matching the operator's existing
  /// manual fix (force-quit and relaunch). Every current order (new, brew,
  /// call, and done) is preserved across the restart — only the daily
  /// rollover (see [rebootClearingOrders]) actually clears them, so they
  /// don't disappear just because the printer glitched.
  ///
  /// [becomingLeader]: a follower set to Leader on the Device Setting
  /// screen. A follower saves no orders of its own, so it saves the orders
  /// it mirrors from the leader now; it restores them as the new leader.
  // Future<void> rebootPreservingOrders() async {
  //   if (FlowHubIdentity.role == FlowHubRole.leader) {
  Future<void> rebootPreservingOrders({bool becomingLeader = false}) async {
    if (FlowHubIdentity.role == FlowHubRole.leader || becomingLeader) {
      // await _saveLiveOrdersSnapshot(state.orders);
      await _saveOrders(state.orders);
    }
    await _restartApp(null);
  }

  /// Automatic daily reset (see [_scheduleDailyRollover]) — unlike
  /// [rebootPreservingOrders], this discards every order regardless of
  /// status, so a board that's never otherwise cleared (manual Reboot always
  /// preserves orders) doesn't accumulate forever across the exhibition.
  Future<void> rebootClearingOrders() async {
    if (FlowHubIdentity.role == FlowHubRole.leader) {
      // Stop the pending save first, or it could write the orders back
      // right after they were cleared.
      _persistOrdersTimer?.cancel();
      _liveOrdersRestored = false;
      // await _clearLiveOrdersSnapshot(null);
      await _orderStore.clearLive();
    }
    await _restartApp(null);
  }

  /// Broadcasts the current full state to all followers — called from the
  /// [emit] override below, so every single state change (a new order, a
  /// printer status flip, a calibration toggle) gets synced automatically
  /// without every mutating method needing to remember to do it.
  void _broadcastLeaderUpdate() {
    final version = _nextLeaderUpdateVersion();
    // DONE orders go out once on leader/done; leader/update carries only
    // the unfinished ones plus the DONE count/digest.
    final ({int count, String digest}) done = _syncDoneOrders(
      state.orders.where((Order o) => o.isFinished).toList(),
    );
    unawaited(
      _publishLeaderUpdate(
        LeaderUpdateMessage(
          // No trailing version number here — it's already the `version`
          // field right below, verbatim (see _nextLeaderUpdateVersion). This
          // string is never read by anything (only Freezed's toJson/==), so
          // it's just a human-eyeballing label when looking at a raw payload.
          // "-follower-" names the channel this goes out on, same as
          // "-board-"/"-kiosk-" below.
          eventId: '${NetworkConstants.mqttDeviceId}-follower-update',
          version: version,
          // orders: state.orders,
          orders: state.orders.where((Order o) => !o.isFinished).toList(),
          doneCount: done.count,
          doneDigest: done.digest,
          isCalibrating: state.isCalibrating,
          calibrationHeight: state.calibrationHeight,
          isPrinterConnected: state.isPrinterConnected,
          isLabelAttached: state.isLabelAttached,
          isConnected: state.isConnected,
          isCayeConnected: state.isCayeConnected,
          sodInProgress: state.sodInProgress,
          knownDevices: _knownDevicesLoaded ? _knownDeviceIds : null,
          qrRouting: state.qrRouting.toJson(),
        ),
      ),
    );
    unawaited(
      _publishBoardUpdate(
        BoardUpdateMessage(
          eventId: '${NetworkConstants.mqttDeviceId}-board-update',
          version: version,
          // Boards never show DONE orders, only react to an order entering
          // DONE (pickup notice, PB.BB.0008), so only recently finished ones
          // are sent — the payload must stay under the broker limit.
          // Cancelled orders are left out: they just leave the board.
          // orders: state.orders.map(_toBoardOrder).toList(),
          orders: state.orders
              .where(_isOnBoard)
              .map(_toBoardOrder)
              .toList(),
        ),
      ),
    );
    // Same two numbers as the bottom summary bar's left side
    // (flowhub_main_screen.dart) — orders/cups not yet picked up.
    final activeOrders = state.orders.where((o) => o.currentTab != OrderTab.done);
    unawaited(
      _publishKioskUpdate(
        KioskUpdateMessage(
          eventId: '${NetworkConstants.mqttDeviceId}-kiosk-update',
          version: version,
          orders: activeOrders.length,
          waiting: activeOrders.fold<int>(0, (sum, o) => sum + o.totalCups),
        ),
      ),
    );
  }

  /// How long a finished order stays in `board/update` after entering DONE,
  /// so every board sees it enter DONE.
  static const Duration _boardDoneWindow = Duration(minutes: 2);

  /// Whether [order] goes into `board/update`: unfinished, or finished
  /// (not cancelled) within [_boardDoneWindow].
  bool _isOnBoard(Order order) {
    if (order.isCancelled) return false;
    // Past its DUMP time: off the board's Ready list, and not shown as
    // picked up once it is cleared.
    // if (order.isDumpDue || order.isDumped) return false;
    // A DUMP order whose cup was recalled (a late customer's remake) is
    // shown again.
    if (order.isDumpDueActive || order.isDumpActive) return false;
    if (order.currentTab != OrderTab.done) return true;
    final DateTime? enteredAt = order.stateEnteredAt;
    return enteredAt != null &&
        DateTime.now().difference(enteredAt) <= _boardDoneWindow;
  }

  /// Reduces a full internal [Order] down to what a display board actually
  /// needs — see the doc comment on [BoardUpdateMessage] for why this is a
  /// separate, leaner shape rather than the same one followers get.
  BoardOrder _toBoardOrder(Order order) => BoardOrder(
    // orderNo: order.orderNo,
    orderNo: order.displayNumber,
    tab: order.currentTab.name,
    totalCups: order.totalCups,
    lang: order.language,
    progress: order.aggregateProgress,
    items: [
      for (var i = 0; i < order.items.length; i++)
        BoardOrderItem(
          seq: i + 1,
          skuNo: order.items[i].skuNo,
          temp: order.items[i].temp,
          progress: order.items[i].progress,
          menuName: order.items[i].menuName,
          stage: order.items[i].stage.name,
          dispenserName: _firstDispenserName(order.items[i]),
        ),
    ],
  );

  /// First Nudof ingredient name (e.g. "Cold_Brew") from [item]'s recipe —
  /// the "[Dispenser]" token in the PB.BB.0002 bottom-bar template. Empty
  /// for Caye-only items (dispenserData is the 'N:0' no-op placeholder).
  String _firstDispenserName(SubItem item) {
    final data = _recipeDispenserFor(item).dispenserData;
    if (data.isEmpty || data == 'N:0') return '';
    return data.split(',').first.split(':').first;
  }

  /// Estimated Nudof/Caye seconds for [item]'s recipe — see
  /// GetRecipeTimingUseCase; always succeeds (falls back to the sheet's own
  /// default of 20/60s), so the Left branch here never actually triggers.
  RecipeTiming _recipeTimingFor(SubItem item) => _getRecipeTiming((
    skuNo: item.skuNo,
    temp: item.temp,
  )).fold((_) => (nudofSeconds: 20, cayeSeconds: 60), (r) => r);

  /// Interpolates `progress` for every sub-item currently in an active
  /// estimated-time phase (phaseStartedAt != null — see label-DETACH in
  /// [_handlePrinterStatus], which is the only place that starts one).
  /// Caye's real telemetry (0x24) updates its own items directly and never
  /// sets phaseStartedAt, so this never fights with it.
  void _tickGaugePhases() {
    final now = DateTime.now();
    bool changed = false;
    final updatedOrders = state.orders.map((o) {
      final items = o.items.map((item) {
        final startedAt = item.phaseStartedAt;
        if (startedAt == null) return item;
        final durationMs = item.phaseDurationSeconds * 1000;
        final fraction = durationMs <= 0
            ? 1.0
            : (now.difference(startedAt).inMilliseconds / durationMs).clamp(0.0, 1.0);
        final newProgress = item.phaseStartProgress +
            (item.phaseTargetProgress - item.phaseStartProgress) * fraction;
        if ((newProgress - item.progress).abs() < 0.001) return item;
        changed = true;
        return item.copyWith(progress: newProgress);
      }).toList();
      return o.copyWith(items: items);
    }).toList();
    if (changed) emit(state.copyWith(orders: updatedOrders));
  }

  /// Wall-clock-based, not a simple 0-based counter — a plain incrementing
  /// counter resets to 0 on every leader app restart, which would then get
  /// silently rejected forever by any follower that already applied a
  /// higher version from before the restart (the version-gate in
  /// [_handleLeaderUpdate] exists specifically to reject exactly that kind
  /// of "older" update). Real time only moves forward regardless of
  /// restarts, so this can't regress. Falls back to a plain increment on
  /// the rare chance two calls land in the same millisecond, to keep it
  /// strictly increasing either way.
  int _nextLeaderUpdateVersion() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _leaderUpdateVersion = now > _leaderUpdateVersion ? now : _leaderUpdateVersion + 1;
    return _leaderUpdateVersion;
  }

  /// Follower-side: replaces local state wholesale with the leader's latest
  /// broadcast — never computed locally, so there's a single source of
  /// truth. Ignores anything older than the last update already applied, so
  /// an out-of-order/redelivered message can't roll the UI back.
  void _handleLeaderUpdate(LeaderUpdateMessage message) {
    if (message.version <= _lastAppliedLeaderVersion) {
      Log.d(
        'FlowHub',
        'Ignoring stale leader update (version=${message.version}, last=$_lastAppliedLeaderVersion)',
      );
      return;
    }
    _lastAppliedLeaderVersion = message.version;
    Log.d(
      'FlowHub',
      'Applied leader update (version=${message.version}, ${message.orders.length} orders)',
    );
    _applyLeaderOrders(message);
    emit(
      state.copyWith(
        // orders: message.orders,
        orders: _followerOrders,
        isCalibrating: message.isCalibrating,
        calibrationHeight: message.calibrationHeight,
        isPrinterConnected: message.isPrinterConnected,
        isLabelAttached: message.isLabelAttached,
        isConnected: message.isConnected,
        isCayeConnected: message.isCayeConnected,
        sodInProgress: message.sodInProgress,
      ),
    );
    this._mirrorKnownDevices(message.knownDevices);
    this._mirrorQrRouting(message.qrRouting);
  }

  /// Follower-side: asks the leader to perform [syncType] (see the switch in
  /// [_handleFollowerSyncRequest] for the full list) instead of mutating
  /// local state directly — the actual change arrives back via the next
  /// leader broadcast.
  void _requestSync(String syncType, Map<String, dynamic> params) {
    _followerSyncSeq++;
    unawaited(
      _publishFollowerSync(
        FollowerSyncRequest(
          sync: syncType,
          eventId: '${NetworkConstants.mqttDeviceId}-$_followerSyncSeq',
          version: _followerSyncSeq,
          params: params,
        ),
      ),
    );
  }

  /// Leader-side: executes whatever a follower asked for, using this
  /// cubit's own (already-role-gated) methods — since this instance IS the
  /// leader, those methods run their real logic rather than requesting sync
  /// again.
  void _handleFollowerSyncRequest(FollowerSyncRequest request) {
    final params = request.params;
    if (_handleDumpSyncRequest(request.sync, params)) return;
    if (_handleRecallSyncRequest(request.sync, params)) return;
    if (this._handleKnownDeviceSyncRequest(request.sync, params)) return;
    if (this._handleQrRoutingSyncRequest(request.sync, params)) return;
    switch (request.sync) {
      case 'move_tab':
        final orderNo = params['orderNo']?.toString() ?? '';
        final targetTab = _orderTabByName(params['targetTab']?.toString() ?? '');
        if (orderNo.isNotEmpty && targetTab != null) {
          moveOrderToTab(orderNo, targetTab);
        }
      case 'calibration_start':
        final height = (params['height'] as num?)?.toDouble();
        if (height != null) {
          startCalibration(
            height,
            displayModel: params['displayModel']?.toString() ?? 'AIO_550A',
            edgeMarginMm:
                (params['edgeMarginMm'] as num?)?.toDouble() ?? 40.0,
            displayWidthMm: (params['displayWidthMm'] as num?)?.toDouble(),
            displayHeightMm: (params['displayHeightMm'] as num?)?.toDouble(),
          );
        }
      case 'print_order':
        final orderNo = params['orderNo']?.toString() ?? '';
        final order = _orderByNo(orderNo);
        if (order != null) printOrderLabels(order);
      case 'print_single':
        final orderNo = params['orderNo']?.toString() ?? '';
        final subItemIndex = (params['subItemIndex'] as num?)?.toInt();
        final order = _orderByNo(orderNo);
        if (order != null && subItemIndex != null) {
          printSingleLabel(order, subItemIndex);
        }
      case 'done_resync':
        _sendDoneResync();
      case 'cancel_order':
        final orderNo = params['orderNo']?.toString() ?? '';
        if (orderNo.isNotEmpty) unawaited(cancelOrder(orderNo));
      case 'cycle_item_status':
        final orderNo = params['orderNo']?.toString() ?? '';
        final subItemIndex = (params['subItemIndex'] as num?)?.toInt();
        if (orderNo.isNotEmpty && subItemIndex != null) {
          cycleItemStatus(orderNo, subItemIndex);
        }
      case 'caye_rinsing':
        unawaited(_sendRinsingCommand(NetworkConstants.cayeMachineIp));
      case 'caye_cleaning':
        final mode = (params['mode'] as num?)?.toInt() ?? 0;
        unawaited(
          _sendCleaningCommand((ip: NetworkConstants.cayeMachineIp, mode: mode)),
        );
      case 'caye_sync':
        unawaited(_sendTimeSync(NetworkConstants.cayeMachineIp));
      case 'caye_set_api_key':
        final apiKey = params['apiKey']?.toString() ?? '';
        if (apiKey.isNotEmpty) unawaited(_setCayeApiKey(apiKey));
      case 'caye_reboot':
        // No SendRestartCommandUseCase exists yet — nothing real to call
        // until a confirmed protocol value is found (matches the
        // direct-leader button's own no-op, see caye_management_screen.dart).
        break;
      case 'caye_shot_test':
        final count = (params['count'] as num?)?.toInt() ?? 10;
        final productKey = params['productKey']?.toString() ?? '2';
        startConsecutiveShotTest(count: count, productKey: productKey);
      case 'reconnect_printer':
        reconnectPrinter();
      default:
        Log.w('FlowHub', 'Unknown follower sync request: ${request.sync}');
    }
  }

  OrderTab? _orderTabByName(String name) {
    for (final tab in OrderTab.values) {
      if (tab.name == name) return tab;
    }
    return null;
  }

  Order? _orderByNo(String orderNo) {
    for (final order in state.orders) {
      if (order.orderNo == orderNo) return order;
    }
    return null;
  }

  /// Broadcasts to followers on every single state change (leader-only) —
  /// a single choke point so no mutating method needs to remember to sync.
  @override
  void emit(FlowHubState newState) {
    final List<Order> previousOrders = state.orders;
    final FlowHubState previous = state;
    super.emit(newState);
    this._registerConnectedDevices(previous, newState);
    if (FlowHubIdentity.role == FlowHubRole.leader) {
      _scheduleLeaderBroadcast();
      if (!identical(previousOrders, newState.orders)) {
        _schedulePersistLiveOrders();
      }
    }
  }

  /// Saves at most once per [_persistOrdersDelay]: the first order change
  /// starts the timer, later ones ride along. (A debounce never fired while
  /// the gauge tick changed orders twice a second, so nothing was saved or
  /// synced while a drink was brewing.)
  void _schedulePersistLiveOrders() {
    if (!_liveOrdersRestored) return;
    // _persistOrdersTimer?.cancel();
    if (_persistOrdersTimer?.isActive ?? false) return;
    _persistOrdersTimer = Timer(_persistOrdersDelay, _persistLiveOrders);
  }

  /// Saves the live orders to the local order table, so they survive a
  /// crash or restart; changed orders get a new version and are synced.
  void _persistLiveOrders() {
    if (isClosed || !_liveOrdersRestored) return;
    final List<Order> orders = state.orders;
    // unawaited(_saveLiveOrdersSnapshot(orders));
    unawaited(_saveOrders(orders));
  }

  /// Throttle-with-trailing-edge: publishes immediately if the last
  /// broadcast was more than [_broadcastMinInterval] ago, otherwise schedules
  /// exactly one more publish for the end of the current window (which reads
  /// whatever state is live when it fires, so nothing is lost — just
  /// coalesced).
  void _scheduleLeaderBroadcast() {
    final now = DateTime.now();
    final elapsed = _lastBroadcastAt == null
        ? _broadcastMinInterval
        : now.difference(_lastBroadcastAt!);
    if (elapsed >= _broadcastMinInterval) {
      _pendingBroadcastTimer?.cancel();
      _pendingBroadcastTimer = null;
      _lastBroadcastAt = now;
      _broadcastLeaderUpdate();
      return;
    }
    _pendingBroadcastTimer ??= Timer(_broadcastMinInterval - elapsed, () {
      _pendingBroadcastTimer = null;
      _lastBroadcastAt = DateTime.now();
      _broadcastLeaderUpdate();
    });
  }

  /// Adds a real kiosk order (beta/kiosk/order) to the NEW tab and starts
  /// printing its labels.
  void _handleKioskOrder(Order order) {
    this._sodForOrder(DateTime.now());
    _dropStaleKioskDuplicate(order.orderNo);
    if (state.orders.any((o) => o.orderNo == order.orderNo)) {
      Log.w('FlowHub', 'Kiosk order ${order.orderNo} already exists — ignoring duplicate');
      return;
    }
    final resolvedOrder = order.copyWith(
      items: order.items
          .map(_withEnglishMenuName)
          // One WLED guidance color per drink, assigned once here from the
          // shared rotation — see DrinkLedColors' own doc comment for why
          // this must be sequential, not random.
          .map((item) => item.copyWith(ledColorHex: DrinkLedColors.next()))
          .toList(),
    );
    emit(state.copyWith(orders: [...state.orders, resolvedOrder]));
    printOrderLabels(resolvedOrder);
    Log.d('FlowHub', 'Kiosk order ${order.orderNo} received (${order.items.length} items)');
  }

  /// Kiosk numbers restart every day, and the board is now cleared at EOD
  /// rather than at midnight (see flowhub_cubit_sod_eod.dart): a finished order with [orderNo] received on
  /// an earlier calendar day is yesterday's, so it leaves the board instead
  /// of making today's order a duplicate.
  void _dropStaleKioskDuplicate(String orderNo) {
    final DateTime now = DateTime.now();
    final DateTime todayStart = DateTime(now.year, now.month, now.day);
    final List<Order> stale = state.orders
        .where(
          (Order o) =>
              o.orderNo == orderNo &&
              o.isFinished &&
              o.receivedAt != null &&
              o.receivedAt!.isBefore(todayStart),
        )
        .toList();
    if (stale.isEmpty) return;
    emit(
      state.copyWith(
        orders: state.orders.where((Order o) => !stale.contains(o)).toList(),
      ),
    );
    Log.i('FlowHub', 'Kiosk $orderNo: yesterday\'s finished order taken off');
  }

  /// Replaces [item]'s `menuName` with the Menu List sheet's English name
  /// for its `skuNo` — the kiosk sends whatever language the customer's
  /// session was in, but FlowHub/labels are read by baristas, not
  /// customers, so they must always show English regardless of what the
  /// order itself arrived in. Falls back to the kiosk's own raw name only
  /// if the sheet has no matching SKU (e.g. not loaded yet), rather than
  /// showing nothing at all.
  SubItem _withEnglishMenuName(SubItem item) {
    final info = _getMenuInfoBySku(item.skuNo).fold((_) => null, (r) => r);
    if (info == null) return item;
    return item.copyWith(menuName: info.menuNameEN);
  }

  /// Marks the order picked-up (moves it to DONE) when pickup is confirmed;
  /// the pickup table that sent it is the order's pickedUpBy.
  // void _handlePickupComplete(({String orderNo, String menuName}) event) {
  void _handlePickupComplete(
    ({String orderNo, String menuName, String source}) event,
  ) {
    // The pickup table sends the display number (see publishOrderReady).
    final Order? target = _orderByDisplayNumber(event.orderNo);
    if (target == null) {
      Log.w('FlowHub', 'Pickup complete — order ${event.orderNo} not found');
      return;
    }
    final updatedOrders = state.orders.map((o) {
      // if (o.orderNo != event.orderNo) return o;
      if (o.orderNo != target.orderNo) return o;
      // return _restampIfTabChanged(o, _markPickedUp(o));
      // return _restampIfTabChanged(o, _markPickedUp(o, by: event.source));
      // Cups handed over by staff (dine-in, see _sendsToPickupTable) were
      // never on the table: they stay as they are.
      return _restampIfTabChanged(
        o,
        _markPickedUp(o, by: event.source, atPickupTable: true),
      );
    }).toList();
    emit(state.copyWith(orders: updatedOrders));
    Log.d('FlowHub', 'Pickup complete — order ${event.orderNo} moved to DONE');
  }

  /// The order a device means by [number] (pickup table, board): the order
  /// whose orderNo is [number], else the latest unfinished order showing it
  /// as its display number. A POS display number repeats (8-999 → 8-001),
  /// so an older order with the same number in DONE is passed over.
  Order? _orderByDisplayNumber(String number) {
    for (final Order o in state.orders) {
      if (o.orderNo == number) return o;
    }
    Order? latest;
    for (final Order o in state.orders) {
      if (o.displayNumber != number || o.isFinished) continue;
      final DateTime at = o.receivedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime latestAt =
          latest?.receivedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      if (latest == null || at.isAfter(latestAt)) latest = o;
    }
    return latest;
  }

  /// Routes one label printer event, in arrival order.
  void _handlePrinterEvent(LabelPrinterEvent event) {
    switch (event) {
      case LabelSensorEvent(:final bool attached):
        _handlePrinterStatus(attached);
      case LabelPrintedEvent():
        _handleLabelPrinted(event);
      case LabelPrinterFaultEvent():
        // Logged by the data source; nothing to resolve here. A label that
        // never prints gets no printed report, so it is never taken as
        // removed — the manual BREW move releases it.
        break;
    }
  }

  /// The printer finished printing and cutting [event]'s label.
  /// 1. The first report switches removal to the printed-based rule
  ///    ([_receiptIdSupported]).
  /// 2. It must be the head job's label: marks it printed, and resets
  ///    sawAttached so only states from now on count.
  /// 3. The in-flight label (print call not returned yet) is remembered in
  ///    [_earlyPrintedLabelId]; any other id (e.g. a label released by
  ///    hand) is ignored.
  void _handleLabelPrinted(LabelPrintedEvent event) {
    if (!_receiptIdSupported) {
      _receiptIdSupported = true;
      Log.i('Printer', 'Printer reports printed labels — removal now waits for it');
    }
    final int index =
        _awaitingDetachQueue.indexWhere((_LabelJob j) => j.labelId == event.labelId);
    if (index == 0) {
      final _LabelJob front = _awaitingDetachQueue.first;
      _awaitingDetachQueue[0] = front.copyWith(printed: true, sawAttached: false);
      Log.i(
        'Printer',
        'Label ${event.labelId} printed (${front.orderNo} #${front.subItemIndex + 1}) '
            '— waiting for removal',
      );
      return;
    }
    if (_isPrinting && _inFlightLabelId == event.labelId) {
      _earlyPrintedLabelId = event.labelId;
      Log.i('Printer', 'Label ${event.labelId} printed before its print call returned');
      return;
    }
    Log.w(
      'Printer',
      'Printed report for label ${event.labelId} ignored '
          '(${index == -1 ? 'not waiting — released or unknown' : 'not at the head'})',
    );
  }

  /// Updates label-attached state from the printer status stream, and — once
  /// a real ATTACHED→DETACHED sequence is observed for the head of
  /// [_awaitingDetachQueue] — starts BREW for that print job (FIFO, since the
  /// printer only holds one label at a time), then only NOW prints the next
  /// queued label. Printing the next label any earlier (e.g. right after the
  /// previous print command finishes, regardless of whether it's been peeled
  /// off yet) would let a single peel promote more than one sub-item to
  /// BREW, since the next label would already be sitting in
  /// [_awaitingDetachQueue] before the operator ever touched it.
  ///
  /// A DETACHED tick alone is NOT enough to resolve the queue: right after
  /// sending a print command, the label hasn't physically reached the
  /// printer's paper sensor yet, so the very next poll tick can still read
  /// DETACHED even though nothing has been peeled — that's "not out yet",
  /// not "removed". [job.sawAttached] gates this: only a DETACHED that comes
  /// AFTER a real ATTACHED was already observed for this job counts as an
  /// actual peel. Once printed, the physical cut reliably reaches the sensor
  /// as ATTACHED even for a near-instant peel (confirmed by hand-testing),
  /// so requiring that sequence doesn't reintroduce the original "peeled too
  /// fast to see any signal" problem this whole design exists to fix.
  ///
  /// While [_awaitingDetachQueue] is non-empty, native posts the printer's
  /// raw current status on every poll tick (not just on change — see
  /// [_processPrintQueue]'s call to [_setAwaitingDetach]), so an edge that
  /// occurred entirely between two polls — and was therefore never seen as a
  /// transition — still gets caught here on the very next tick, because this
  /// reads the real current state rather than waiting for a native-side
  /// edge. [state.isLabelAttached] is only emitted on an actual change so the
  /// repeated ticks don't spam broadcasts; the queue-resolution check below
  /// runs every tick regardless. Native goes back to edge-only reporting
  /// (below the noise floor) as soon as the queue empties again.
  ///
  /// With printed reports ([_receiptIdSupported]) the rule is instead:
  /// 1. Sensor states before the head label's [LabelPrintedEvent] are
  ///    ignored (the label is still printing).
  /// 2. After it: ATTACHED = the label is waiting at the exit; the next
  ///    DETACHED = removed.
  /// 3. DETACHED as the first state after it = already taken — peeled right
  ///    at the cut, or held while printing and pulled at the cut — the case
  ///    the old rule never resolved, since no ATTACHED was ever seen.
  void _handlePrinterStatus(bool attached) {
    if (attached != state.isLabelAttached) {
      emit(state.copyWith(isLabelAttached: attached));
    }
    if (_awaitingDetachQueue.isEmpty) return;
    final front = _awaitingDetachQueue.first;
    if (_receiptIdSupported) {
      if (!front.printed) return;
      if (attached) {
        if (!front.sawAttached) {
          _awaitingDetachQueue[0] = front.copyWith(sawAttached: true);
          Log.d('Printer', 'Label ${front.labelId} waiting at the exit');
        }
        return;
      }
      Log.i(
        'Printer',
        front.sawAttached
            ? 'Label ${front.labelId} removed (${front.orderNo} #${front.subItemIndex + 1})'
            : 'Label ${front.labelId} taken at the cut — never seen at the exit '
                '(${front.orderNo} #${front.subItemIndex + 1})',
      );
    } else {
      if (attached) {
        if (!front.sawAttached) {
          // _awaitingDetachQueue[0] = (
          //   orderNo: front.orderNo,
          //   subItemIndex: front.subItemIndex,
          //   sawAttached: true,
          // );
          _awaitingDetachQueue[0] = front.copyWith(sawAttached: true);
        }
        return;
      }
      if (!front.sawAttached) return; // Never actually attached yet — not a real peel, ignore.
    }
    final job = _awaitingDetachQueue.removeAt(0);
    if (_awaitingDetachQueue.isEmpty) {
      unawaited(_setAwaitingDetach(false));
    }
    // One label can cover two food items (see Order.labelGroups).
    final List<int> detachedGroup =
        _orderByNo(job.orderNo)?.labelGroupOf(job.subItemIndex) ?? <int>[job.subItemIndex];
    for (final int detachedIndex in detachedGroup) {
      _updateSubItemByIndex(
        job.orderNo,
        // job.subItemIndex,
        detachedIndex,
        (s) {
          // Nudof has no data channel at all, so its portion of the gauge is
          // the only one driven by a pure time estimate rather than a real
          // signal — starting the instant the label is detached, since that's
          // the earliest (and only) observable proxy for "Nudof dispensing has
          // begun." Caye-only items get nothing here; their progress stays at
          // 0 until the machine's own real telemetry arrives (see
          // _applyProgressToSubItem), matching Caye's ability to report an
          // actual start signal that Nudof simply doesn't have.
          final timing = _recipeTimingFor(s);
          final productionType = timing.productionType;
          final startsNudofPhase = productionType == ProductionType.nudofOnly ||
              productionType == ProductionType.combo;
          return s.copyWith(
            isExtracting: true,
            // Brewing starts when the label is detached (order sync).
            brewStartedAt: s.brewStartedAt ?? DateTime.now(),
            brewStartedBy: s.brewStartedBy ?? FlowHubIdentity.deviceId,
            // A remade cup (RECALL): its reprinted label's peel starts the
            // round's making (the cup's own times stay the first making).
            recalls: this._recallsWithRoundStarted(s, FlowHubIdentity.deviceId),
            currentStage: 'Label attached — awaiting scan',
            progress: startsNudofPhase ? 0.0 : s.progress,
            phaseStartedAt: startsNudofPhase ? DateTime.now() : s.phaseStartedAt,
            phaseStartProgress: startsNudofPhase ? 0.0 : s.phaseStartProgress,
            phaseTargetProgress: startsNudofPhase
                ? (productionType == ProductionType.nudofOnly ? 0.99 : 0.25)
                : s.phaseTargetProgress,
            phaseDurationSeconds: startsNudofPhase
                ? timing.nudofSeconds
                : s.phaseDurationSeconds,
            // Bottom-bar PB.BB.0002 trigger — Caye-only items get no stage
            // here at all (skipped, per the bottom-bar message design).
            stage: startsNudofPhase ? ProductionStage.nudofDispensing : s.stage,
          );
        },
        extraLog: 'Label detached',
      );
    }
    _startWledGuidanceForDetachedLabel(job.orderNo, job.subItemIndex);
    unawaited(this._processPrintQueue());
  }

  /// Starts this one drink's WLED guidance right after its label is detached
  /// — see _FlowHubCubitManufacturingExtension's 0x22 status=3 handling for the
  /// other end (Caye WLED back to idle). Purely a "go scan here" visual cue for
  /// staff — never sends any Caye brew command itself; that stays
  /// exclusively triggered by the Scanner Brew QR scan (_handleBarcodeScan
  /// in flowhub_cubit_barcode.dart), unchanged.
  ///
  /// A Nudof-using drink just blinks Nudof indefinitely here — no timer, no
  /// auto-handoff to Caye (that used to happen on a flat 10s placeholder,
  /// since removed; see _handleScanHandoffForWledGuidance for where the
  /// handoff now actually happens instead). A Caye-only drink blinks Caye
  /// directly, same as always.
  void _startWledGuidanceForDetachedLabel(String orderNo, int subItemIndex) {
    final orderIndex = state.orders.indexWhere((o) => o.orderNo == orderNo);
    if (orderIndex == -1) return;
    final order = state.orders[orderIndex];
    if (subItemIndex >= order.items.length) return;
    final subItem = order.items[subItemIndex];
    final colorHex = subItem.ledColorHex;
    if (colorHex == null) return; // No color assigned (e.g. a synthetic test order) — nothing to light.

    // _recipeDispenserFor (not _recipeTimingFor/productionType) on purpose —
    // productionType only looks at skuNo+temp, so an otherwise Caye-only
    // drink (e.g. an Americano) with a Nudof-dispensed OPTION added (vanilla/
    // caramel syrup) would be wrongly treated as not using Nudof at all.
    // dispenserData already factors in selectedOptions (it's the same value
    // baked into the printed label's QR for the real physical dispense), so
    // this stays consistent with what actually happens at the machine.
    final dispenserData = _recipeDispenserFor(subItem).dispenserData;
    final usesNudof = dispenserData.isNotEmpty && dispenserData != 'N:0';

    if (usesNudof) {
      // Claims the power-draw detector below for this item — see
      // _activeNudofItem's doc comment for why overwriting any previous
      // claim here (rather than queueing) is an accepted tradeoff for now.
      _activeNudofItem = (orderNo: orderNo, subItemIndex: subItemIndex);
      _isNudofDispensing = false;
    }

    final device = usesNudof ? WledDevice.nudof01 : WledDevice.caye01;
    _publishWledIdleThen(device, _wledBlinkColorCommand(colorHex));
  }

  /// Returns Nudof's guidance light to idle (solid black) the moment a real
  /// dispense-end is detected from the Shelly plug's own power draw — see [_activeNudofItem]
  /// for the claim/release lifecycle this drives. No consecutive-reading
  /// streak requirement: the Shelly plug only pushes a new MQTT reading "on
  /// significant change" (confirmed empirically — a second dispense started
  /// within ~5s of the first one ending sometimes produced no new reading at
  /// all), so a single dispense may only ever yield one elevated reading and
  /// one dropped-back reading, never two of either in a row.
  ///
  /// Deliberately NOT a timer-based fallback for a missed end-of-dispense
  /// signal — per direct request, _handleScanHandoffForWledGuidance's own
  /// unconditional Nudof-off call already guarantees the light turns off by
  /// the time Scanner Brew is scanned (which physically can't happen before
  /// Nudof is done with that cup), so that existing, always-correct event is
  /// reused as the safety net instead of guessing a timeout duration.
  ///
  /// Also the reason apower is only evaluated while [_activeNudofItem] is
  /// non-null: an order-less power draw change (end-of-day cleaning, machine
  /// maintenance, someone bumping the dispenser) would otherwise be
  /// misread as a real dispense.
  void _handleNudofPowerReading(NudofPowerReading reading) {
    final active = _activeNudofItem;
    if (active == null) {
      if (!_isNudofDispensing) _nudofBaseline = reading.apower;
      return;
    }

    final baseline = _nudofBaseline ??= reading.apower;
    if (!_isNudofDispensing) {
      if (reading.apower - baseline >= _nudofDispensingStartDeltaWatts) {
        _isNudofDispensing = true;
        Log.i(
          'FlowHub',
          'Nudof dispensing START detected for ${active.orderNo} seq ${active.subItemIndex + 1} '
          '(apower=${reading.apower}W, baseline=${baseline}W)',
        );
      } else {
        _nudofBaseline = reading.apower;
      }
    } else if (reading.apower - baseline <= _nudofDispensingEndDeltaWatts) {
      _isNudofDispensing = false;
      _activeNudofItem = null;
      Log.i(
        'FlowHub',
        'Nudof dispensing END detected for ${active.orderNo} seq ${active.subItemIndex + 1} '
        '(apower=${reading.apower}W, baseline=${baseline}W)',
      );
      unawaited(_publishWledApi(WledDevice.nudof01, _wledIdleCommand));
      // Announced once, so the Flow Log keeps this end instead of every
      // power reading.
      final int version = _nextLeaderUpdateVersion();
      unawaited(_publishNudofDispense(NudofDispenseMessage(
        eventId: '${NetworkConstants.mqttDeviceId}-nudof-dispense-$version',
        version: version,
        orderNo: active.orderNo,
        seq: active.subItemIndex + 1,
        apower: reading.apower,
        baseline: baseline,
      )));
    }
  }

  /// Publishes an explicit idle (solid black), then [command] — WLED doesn't
  /// always pick up a new `fx` cleanly via a single command while a segment
  /// is already on and mid-effect (observed directly: a second command sent
  /// while still blinking stayed on the old blink instead of switching).
  /// Used for every guidance-light transition except going back to idle
  /// itself, which is already exactly this step with nothing to follow it.
  void _publishWledIdleThen(WledDevice device, Map<String, dynamic> command) {
    unawaited(_publishWledApi(device, _wledIdleCommand));
    unawaited(_publishWledApi(device, command));
  }

  /// Hands the WLED guidance light off from Nudof to Caye the moment
  /// Scanner Brew is actually scanned — called from _startManufacturing
  /// (flowhub_cubit_barcode.dart), i.e. exactly when a real Caye brew command is
  /// about to be queued, not on the machine's own (slower, less certain)
  /// 0x22 status=1 telemetry. [dispenserData] is the value already parsed
  /// off the scanned label itself (same source the brew command's QR data
  /// came from at print time), so this agrees with
  /// _startWledGuidanceForDetachedLabel's own usesNudof check without
  /// re-deriving it. Caye-only items are already blinking Caye since
  /// label-detach and need nothing here.
  ///
  /// The unconditional Nudof-idle call below is left in place even though
  /// [_handleNudofPowerReading] normally returns Nudof to idle earlier (on
  /// the real detected dispense-end) — this scan can only happen once Nudof is
  /// physically done with this cup, so it doubles as the safety net for a
  /// missed power-based end-of-dispense signal (see that method's doc
  /// comment). If [_activeNudofItem] still points at this exact item here,
  /// that signal never arrived, so the claim is released here instead.
  void _handleScanHandoffForWledGuidance(
    Order order,
    int subItemIndex,
    String dispenserData,
  ) {
    if (subItemIndex < 0 || subItemIndex >= order.items.length) return;
    final usesNudof = dispenserData.isNotEmpty && dispenserData != 'N:0';
    if (!usesNudof) return;
    final colorHex = order.items[subItemIndex].ledColorHex;
    if (colorHex == null) return;
    final active = _activeNudofItem;
    if (active != null &&
        active.orderNo == order.orderNo &&
        active.subItemIndex == subItemIndex) {
      Log.w(
        'FlowHub',
        'Nudof dispensing END never detected for ${order.orderNo} seq ${subItemIndex + 1} '
        '— releasing on Scanner Brew scan instead',
      );
      _activeNudofItem = null;
      _isNudofDispensing = false;
    }
    unawaited(_publishWledApi(WledDevice.nudof01, _wledIdleCommand));
    _publishWledIdleThen(WledDevice.caye01, _wledBlinkColorCommand(colorHex));
  }

  /// Returns the Caye WLED to idle (solid black) once Caye reports brewing
  /// is physically done (0x22 status=3, non-extra-shot — see
  /// _FlowHubCubitManufacturingExtension's _applyProgressToSubItem).
  /// Unconditional, not per-color — there's only ever one drink lit on the
  /// Caye light at a time in practice, since the next one's Nudof hold can't
  /// hand off to Caye until this one's label has already been scanned and
  /// brewing started.
  void _stopWledGuidanceForCompletedBrew() {
    unawaited(_publishWledApi(WledDevice.caye01, _wledIdleCommand));
  }

  /// WLED's own JSON API shape for "stay powered, show solid black" — used
  /// instead of a real `on: false` now that toggling actual power off was
  /// found to be the likely cause of the Nudof unit's observed MQTT
  /// disconnects/brownout reboots: a full power-off followed later by a full
  /// power-on (back to ~full brightness) is a much bigger current swing than
  /// just changing color while already powered, and resending the same
  /// color command after the brownout is what "fixed" it each time — i.e.
  /// the power-up itself, not the color, was the actual problem. Solid black
  /// keeps the unit powered and responsive the whole time; nothing ever
  /// visibly lights up, but there's no off->on current spike to trigger a
  /// brownout in the first place. `fx: 0` (Solid) so a previous Blink effect
  /// doesn't keep alternating between two shades of "off".
  static const Map<String, dynamic> _wledIdleCommand = {
    'on': true,
    'transition': 4,
    'bri': 255,
    'seg': [
      {
        'col': [
          [0, 0, 0],
          [0, 0, 0],
        ],
        'fx': 0,
        'sx': 0,
        'ix': 0,
      },
    ],
  };

  /// "#RRGGBB" -> [r, g, b] ints, shared by every WLED color command below.
  List<int> _rgbFromHex(String hex) {
    final value = int.parse(hex.replaceFirst('#', ''), radix: 16);
    return [(value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF];
  }

  /// WLED's own JSON API shape for "turn on, full brightness, blink this
  /// color" — `fx: 1` is WLED's built-in "Blink" effect, which alternates
  /// between `col[0]` (primary) and `col[1]` (secondary) — NOT between
  /// primary and off, which is why secondary is pinned to black/off here
  /// rather than left unset. Leaving it unset means WLED keeps whichever
  /// secondary color was last on the segment, i.e. the PREVIOUS drink's
  /// color — observed directly: drink 2's blink alternated between its own
  /// (correct) color and drink 1's leftover color instead of blinking its
  /// own color on/off. `sx: 210` is that effect's speed (0-255 range —
  /// near-max but not pinned to 255). `ix: 128` (Intensity) is Blink's on/off
  /// duty cycle — set explicitly, not left to inherit whatever value the
  /// Chase effect last left on the segment (observed directly: Chase's low
  /// `ix` carried over and skewed Blink's duty cycle so far toward "on" that
  /// it didn't visibly blink at all). See IMqttDataSource.publishWledApi's
  /// doc comment.
  Map<String, dynamic> _wledBlinkColorCommand(String hex) {
    return {
      'on': true,
      // 4 == 400ms crossfade (WLED's `transition` unit is 100ms) — was a
      // hard 0 (instant jump), which forces the LED strip from fully off to
      // full brightness in a single frame. That instant current spike is
      // the suspected cause of the Nudof unit's observed MQTT disconnects/
      // brownout reboots on label-detach: WLED's own web UI changes the
      // same color/brightness fine because it rides its own default
      // (non-zero) transition instead. A short explicit value here softens
      // the current ramp without making the guidance cue feel sluggish.
      'transition': 4,
      'bri': 255,
      'seg': [
        {
          'col': [_rgbFromHex(hex), [0, 0, 0]],
          'fx': 1,
          'sx': 210,
          'ix': 128,
        },
      ],
    };
  }

  /// Marks every sub-item of [order] as picked up; [by] (the device that
  /// recorded it) is kept as the order's pickedUpBy unless one is set.
  // Order _markPickedUp(Order order) => order.copyWith(
  Order _markPickedUp(
    Order order, {
    required String by,
    bool atPickupTable = false,
  }) => order.copyWith(
    pickedUpBy: order.pickedUpBy ?? (by.isEmpty ? null : by),
    items: order.items
        .map(
          (i) => atPickupTable && !this._sendsToPickupTable(i)
              ? i
              : i.copyWith(
            status: OrderStatus.pickedUp,
            isExtracting: false,
            isError: false,
            progress: 1.0,
            // Stop any still-running estimated-time gauge timer — see the
            // same note on _handleQrComplete's copyWith.
            phaseStartedAt: null,
          ),
        )
        .toList(),
  );

  /// Staff cancel from the FlowHub screen (long press, or swiping a NEW
  /// order left). Follower: asks the leader. Leader: an order that is not
  /// live or already cancelled is left alone; otherwise it is cancelled
  /// like a POS cancel (see [_applyCancel]) by "FLOWHUB", a DONE order too.
  Future<void> cancelOrder(String orderNo) async {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('cancel_order', {'orderNo': orderNo});
      return;
    }
    final Order? order = _orderByNo(orderNo);
    // if (order == null || order.isCancelled || order.currentTab == OrderTab.done) {
    if (order == null || order.isCancelled) {
      return;
    }
    final String stage = await _applyCancel(order, by: 'FLOWHUB');
    Log.i('FlowHub', 'Order $orderNo cancelled on FlowHub at stage $stage');
  }

  /// Manually moves [orderNo] into [targetTab] (figmaImage/3_orderSlide-*.png
  /// — dragging an order left/right to an adjacent tab). Brew→Call runs the
  /// same real action the equivalent label scan would have — see
  /// [_advanceOneSubItem] — so this doubles as the manual fallback for a
  /// torn/misread label, not just a cosmetic override. New→Brew, backward
  /// moves, and jumps straight into Done stay a pure operator override on
  /// the FlowHub screen's own display state (see [_advanceOneSubItem] for why
  /// New→Brew deliberately never fires the real Caye command).
  void moveOrderToTab(String orderNo, OrderTab targetTab) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('move_tab', {'orderNo': orderNo, 'targetTab': targetTab.name});
      return;
    }
    final orderIndex = state.orders.indexWhere((o) => o.orderNo == orderNo);
    if (orderIndex == -1) return;
    final order = state.orders[orderIndex];
    // for (int i = 0; i < order.items.length; i++) {
    //   _advanceOneSubItem(order, i, order.items[i].tab, targetTab);
    // }
    // A forward move leaves cups already past the target where they are,
    // e.g. the picked-up cups of an order whose one cup is being remade
    // (RECALL) stay DONE when the order is moved to CALL.
    final bool forward = targetTab.index > order.currentTab.index;
    // for (int i = 0; i < order.items.length; i++) {
    //   final OrderTab itemTab = order.items[i].tab;
    //   if (forward && itemTab.index > targetTab.index) continue;
    //   _advanceOneSubItem(order, i, itemTab, targetTab);
    // }
    // Every cup moves first, then ORDER_READY goes out: each one then
    // counts the moved cups (none is still DONE), so the pickup table gets
    // the whole order's cell count from the first one.
    final List<(int, OrderTab)> toSend = <(int, OrderTab)>[];
    for (int i = 0; i < order.items.length; i++) {
      final OrderTab itemTab = order.items[i].tab;
      if (forward && itemTab.index > targetTab.index) continue;
      if (_advanceOneSubItem(order, i, itemTab, targetTab)) {
        toSend.add((i, itemTab));
      }
    }
    // A move into CALL by hand counts like a CALL scan of each moved cup on
    // the pickup table (its last one starts the 5s fill), from any tab.
    for (final (int i, OrderTab _) in toSend) {
      unawaited(this._autoSendOrderReady(orderNo, i));
    }
    _notifyIfDoneByHand(order);
    Log.d('FlowHub', 'Order $orderNo manually moved to ${targetTab.name}');
    // Moved forward out of NEW by hand: its labels may not all be out, but
    // none are needed now — drop them all and print the next order's. A
    // label can still be printed per cup from the expanded panel.
    if (order.currentTab == OrderTab.newOrder && targetTab.index > OrderTab.newOrder.index) {
      this._dropLabelJobs(orderNo, reason: 'order moved to ${targetTab.name} by hand');
    }
  }

  /// The field-set a sub-item needs to genuinely be classified as
  /// [targetTab] by [SubItemTabClassifier.tab] — shared by [moveOrderToTab]
  /// (whole-order override) and [cycleItemStatus] (single-item override).
  SubItem _subItemForTab(SubItem item, OrderTab targetTab) => switch (targetTab) {
    OrderTab.newOrder => item.copyWith(
      status: OrderStatus.pending,
      isExtracting: false,
      isError: false,
      progress: 0.0,
      currentStage: 'Pending',
      phaseStartedAt: null,
    ),
    OrderTab.brew => _subItemForBrewTab(item),
    // OrderTab.call => item.copyWith(
    // A remade cup (RECALL) moved to CALL by hand also ends its round.
    OrderTab.call => this._closeRecallRound(item, FlowHubIdentity.deviceId).copyWith(
      status: OrderStatus.ready,
      isExtracting: false,
      isError: false,
      progress: 1.0,
      currentStage: 'Complete',
      phaseStartedAt: null,
      brewCompletedAt: item.brewCompletedAt ?? DateTime.now(),
      brewCompletedBy: item.brewCompletedBy ?? FlowHubIdentity.deviceId,
    ),
    OrderTab.done => item.copyWith(
      status: OrderStatus.pickedUp,
      isExtracting: false,
      isError: false,
      progress: 1.0,
      phaseStartedAt: null,
    ),
  };

  /// Manually moving into Brew has no real detach/start signal to drive the
  /// gauge from, so — same as label-DETACH in [_handlePrinterStatus] — this
  /// starts the Nudof estimated-time phase itself for Nudof-only/combo
  /// items, since Nudof never has a real signal to wait for at all. Caye-
  /// only items still just wait for the real 0x22 status=1 signal (see
  /// _applyProgressToSubItem) — a manual move can't fake that, matching the
  /// same "real signal or nothing" rule a real DETACH would follow too.
  SubItem _subItemForBrewTab(SubItem item) {
    final timing = _recipeTimingFor(item);
    final productionType = timing.productionType;
    final startsNudofPhase = productionType == ProductionType.nudofOnly ||
        productionType == ProductionType.combo;
    return item.copyWith(
      status: OrderStatus.pending,
      isExtracting: true,
      isError: false,
      progress: 0.0,
      currentStage: 'Extracting',
      brewStartedAt: item.brewStartedAt ?? DateTime.now(),
      brewStartedBy: item.brewStartedBy ?? FlowHubIdentity.deviceId,
      phaseStartedAt: startsNudofPhase ? DateTime.now() : null,
      phaseStartProgress: startsNudofPhase ? 0.0 : item.phaseStartProgress,
      phaseTargetProgress: startsNudofPhase
          ? (productionType == ProductionType.nudofOnly ? 0.99 : 0.25)
          : item.phaseTargetProgress,
      phaseDurationSeconds: startsNudofPhase ? timing.nudofSeconds : item.phaseDurationSeconds,
    );
  }

  /// Manually advances a single sub-item's New→Brew→Call→Done status one
  /// step forward (figma: the per-item pill in the expanded order panel),
  /// for when automatic production tracking doesn't advance an item on its
  /// own. Brew→Call runs the same real action the equivalent label scan
  /// would have — see [_advanceOneSubItem] for why New→Brew doesn't.
  ///
  /// One-directional only — tapping Done's pill is a no-op, it does NOT
  /// wrap back around to New. Swipe (see [moveOrderToTab]) is the only way
  /// to move an item backward. Wrapping used to be allowed here, but a
  /// Done→New wrap-around (via a fast repeated tap) left a sub-item with a
  /// full real production history sitting in a "New" display state, and
  /// re-advancing THAT into Brew was the actual repro for a red-screen
  /// crash loop the operator hit — the exact throwing statement wasn't
  /// pinned down, but removing the only one-tap path into that state closes
  /// the reported reproduction.
  void cycleItemStatus(String orderNo, int subItemIndex) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('cycle_item_status', {
        'orderNo': orderNo,
        'subItemIndex': subItemIndex,
      });
      return;
    }
    final orderIndex = state.orders.indexWhere((o) => o.orderNo == orderNo);
    if (orderIndex == -1) return;
    final order = state.orders[orderIndex];
    if (subItemIndex < 0 || subItemIndex >= order.items.length) return;
    const cycle = [OrderTab.newOrder, OrderTab.brew, OrderTab.call, OrderTab.done];
    final fromTab = order.items[subItemIndex].tab;
    final fromIndex = cycle.indexOf(fromTab);
    if (fromIndex == cycle.length - 1) return; // Done — nothing further to advance to.
    final nextTab = cycle[fromIndex + 1];
    // _advanceOneSubItem(order, subItemIndex, fromTab, nextTab);
    // Food sharing one label (one bag) moves together, like its label scan.
    final List<int> group = order.labelGroupOf(subItemIndex);
    // for (final int index in group) {
    //   if (order.items[index].tab == fromTab) {
    //     _advanceOneSubItem(order, index, fromTab, nextTab);
    //   }
    // }
    final List<int> toSend = <int>[];
    for (final int index in group) {
      if (order.items[index].tab == fromTab &&
          _advanceOneSubItem(order, index, fromTab, nextTab)) {
        toSend.add(index);
      }
    }
    for (final int index in toSend) {
      unawaited(this._autoSendOrderReady(orderNo, index));
    }
    _notifyIfDoneByHand(order);
    // NEW→BREW by hand = its label came out but its removal was missed:
    // release it and print the next label.
    if (fromTab == OrderTab.newOrder) {
      this._dropLabelJobs(
        orderNo,
        // subItemIndex: subItemIndex,
        // Label jobs are keyed by the group's first item.
        subItemIndex: group.first,
        reason: 'cup moved to ${nextTab.name} by hand',
      );
    }
  }

  /// [before] (the order as it was) has just been moved by hand: when that
  /// made it DONE, the pickup table is told (ORDER_DONE) so its guide /
  /// grid goes away — a real pickup needs none, the table reported it.
  void _notifyIfDoneByHand(Order before) {
    if (before.isCancelled || before.currentTab == OrderTab.done) return;
    final Order? after = _orderByNo(before.orderNo);
    if (after == null || after.currentTab != OrderTab.done) return;
    Log.i('FlowHub', 'Order ${after.displayNumber} moved to DONE by hand — pickup table told');
    unawaited(_notifyOrderDone(after.displayNumber));
  }

  /// Moves [order]'s sub-item at [subItemIndex] from [fromTab] to [toTab] —
  /// shared by [moveOrderToTab] (whole-order swipe) and [cycleItemStatus]
  /// (single-item pill tap). A genuine forward step triggers the same real
  /// action the equivalent label scan would have, so a manual correction
  /// (torn/misread label, wrong tab tapped, etc.) ends up in exactly the
  /// state a real scan would have left it in — not just a different-looking
  /// tab:
  /// - New→Brew: display/tab state only via [_subItemForTab] (which already
  ///   starts the Nudof estimated-time gauge for Nudof-only/combo items, same
  ///   as a real label-DETACH would) — deliberately does NOT call
  ///   [_startManufacturing], unlike a real label scan. A real Caye command
  ///   is a physical, hard-to-undo action, and there are already several
  ///   other ways to trigger it for real (reprint the label and scan it
  ///   normally, use the separate QR reader, or operate the Caye machine
  ///   directly) — so this manual move only needs to fix up what the FlowHub
  ///   screen shows, not fire off the machine itself.
  /// - Brew→Call: the manual field override already matches
  ///   [_handleQrComplete]'s real field-set, so it stays as-is; this only
  ///   adds the real [_autoSendOrderReady] broadcast the pickup table needs
  ///   to draw its guide circle.
  /// Backward moves, and jumps into New/Done, stay a pure operator override
  /// (Done has no real action beyond the fields [_subItemForTab] already
  /// sets — see [_handlePickupComplete]/[_markPickedUp], which set the same
  /// ones; there's also no real-world analog for "un-scanning").
  // void _advanceOneSubItem(Order order, int subItemIndex, OrderTab fromTab, OrderTab toTab) {
  /// Returns whether the pickup table must get ORDER_READY for the cup; the
  /// caller sends it once all its cups have moved.
  bool _advanceOneSubItem(Order order, int subItemIndex, OrderTab fromTab, OrderTab toTab) {
    _updateSubItemByIndex(order.orderNo, subItemIndex, (s) => _subItemForTab(s, toTab));

    // if (toTab == OrderTab.call && toTab.index > fromTab.index) {
    // Into CALL by hand, forward from BREW or back from DONE: staff moved it
    // on purpose, so the cup goes (back) on the pickup table. Back out of
    // CALL to DONE, the pickup table is told by _notifyIfDoneByHand. A Call
    // scan of a CALL / DONE cup is not this path: it counts toward RECALL.
    // if (toTab == OrderTab.call && fromTab != OrderTab.call) {
    //   unawaited(this._autoSendOrderReady(order.orderNo, subItemIndex));
    // }
    return toTab == OrderTab.call && fromTab != OrderTab.call;
  }

  /// Re-stamps [newOrder]'s [Order.stateEnteredAt] to now if its tab
  /// classification changed relative to [oldOrder], so elapsed-time-in-tab
  /// and oldest-first sorting stay accurate across every transition. Also
  /// the single place that detects "this order just newly entered DONE" —
  /// every real (pickup signal) and manual (swipe/button) path to DONE
  /// funnels through here, so this fires exactly once per real completion
  /// regardless of which one it was, logging it to the durable order-history
  /// file (order state itself only ever lives in memory — see
  /// FlowHubState.initial()). Firing again for the same order (e.g. someone
  /// swipes it back to New and forward to Done a second time) is intentional
  /// — [Order.receivedAt] never changes after creation, so two log lines
  /// sharing the same receivedAt but different completedAt is exactly how a
  /// re-completed order shows up in the history file.
  Order _restampIfTabChanged(Order oldOrder, Order newOrder) {
    if (oldOrder.currentTab == newOrder.currentTab) return newOrder;
    // final restamped = newOrder.copyWith(stateEnteredAt: DateTime.now());
    final restamped = _applyDumpOnTabChange(
      oldOrder,
      newOrder.copyWith(stateEnteredAt: DateTime.now()),
    );
    if (restamped.currentTab == OrderTab.done) {
      unawaited(_appendOrderHistory(restamped));
    }
    return restamped;
  }

  /// Updates calibration state from the calibration status stream.
  void _handleCalibrationStatus(String status) {
    final calibrating = status == 'VALIDATION_MODE';
    emit(state.copyWith(isCalibrating: calibrating));
    Log.d('Calibration', 'Status: $status');
  }

  /// Applies [updater] to the sub-item at [subItemIndex] within the order matching [orderNo].
  /// Optionally prepends [extraLog] to the sub-item's log list if not already the latest entry.
  void _updateSubItemByIndex(
    String orderNo,
    int subItemIndex,
    SubItem Function(SubItem) updater, {
    String? extraLog,
  }) {
    final updatedOrders = state.orders.map((o) {
      if (o.orderNo != orderNo) return o;
      final items = List<SubItem>.from(o.items);
      if (subItemIndex < 0 || subItemIndex >= items.length) return o;

      SubItem updated = updater(items[subItemIndex]);
      if (extraLog != null) {
        final logs = List<String>.from(updated.logs);
        if (logs.isEmpty || logs.first != extraLog) logs.insert(0, extraLog);
        updated = updated.copyWith(logs: logs);
      }
      items[subItemIndex] = updated;
      return _restampIfTabChanged(o, o.copyWith(items: items));
    }).toList();
    emit(state.copyWith(orders: updatedOrders));
  }

  /// Sends a cancel command to the Caye machine and advances the manufacturing queue.
  /// 1. Validate that the queue head matches [orderNo]
  /// 2. Send cancel command to the machine
  /// 3. Reset sub-item UI state to idle
  /// 4. Stop accepting machine packets and advance the queue
  void cancelBrewing(String orderNo) {
    if (_manufacturingQueue.isEmpty) return;
    final task = _manufacturingQueue.first;
    if (task.orderNo != orderNo) return;
    unawaited(
      _sendCancelCommand((
        ip: task.machineIp,
        productKey: task.productKey,
        orderNo: task.machineOrderNo,
      )),
    );
    _updateSubItemByIndex(
      orderNo,
      task.subItemIndex,
      (s) => s.copyWith(isExtracting: false, isError: false),
      extraLog: 'Cancelled by user',
    );
    _acceptMachinePackets = false;
    _availabilityTimer?.cancel();
    this._advanceQueue();
  }

  /// Debug-only: enqueues [count] consecutive brew commands directly (not
  /// tied to any real order — the dummy orderNo below never matches
  /// anything in [state.orders], so [_updateSubItemByIndex] silently no-ops
  /// for these) — for stress-testing back-to-back Caye extractions (Caye
  /// Machine Control screen's test button). [productKey] defaults to '2',
  /// the machine's current espresso product code.
  ///
  /// Only the FIRST shot is marked [ManufacturingQueueItem.skipReadyDelay]
  /// (nothing was already in progress before it, so there's no reason to
  /// wait) — every shot after that keeps the normal 2s "place cup" wait
  /// between shots, same as a real brew queue.
  void startConsecutiveShotTest({int count = 10, String productKey = '2'}) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('caye_shot_test', {'count': count, 'productKey': productKey});
      return;
    }
    final ip = NetworkConstants.cayeMachineIp;
    final testId = DateTime.now().millisecondsSinceEpoch;
    for (int i = 0; i < count; i++) {
      _manufacturingQueue.add(ManufacturingQueueItem(
        machineIp: ip,
        productKey: productKey,
        machineOrderNo: 'SHOTTEST-$testId.${(i + 1).toString().padLeft(2, '0')}',
        orderNo: _shotTestOrderNo,
        subItemIndex: 0,
        isExtraShot: true,
        skipReadyDelay: i == 0,
      ));
    }
    emit(state.copyWith(
      manufacturingQueueLength: _manufacturingQueue.length,
      shotTestTotal: count,
      shotTestCompleted: 0,
      shotTestStartedAt: DateTime.now(),
      shotTestFinishedAt: null,
    ));
    Log.d('Caye',
        'Shot test: queued $count consecutive brew commands (productKey=$productKey, no ready-delay)');
    if (!_isMachineBusy) {
      _isMachineBusy = true;
      _availabilityTimer?.cancel();
      _availabilityTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) {
        this._checkNextTaskAvailability();
      });
      this._checkNextTaskAvailability();
    }
  }

  /// Bumps [FlowHubState.shotTestCompleted] and stamps [FlowHubState.shotTestFinishedAt]
  /// once the count reaches [FlowHubState.shotTestTotal] — called from
  /// [_applyProgressToSubItem] whenever a shot-test queue item finishes
  /// (success or error alike), so the Caye Machine Control screen's
  /// elapsed-time/shot-count display can react.
  void _recordShotTestCompletion() {
    final completed = state.shotTestCompleted + 1;
    final done = completed >= state.shotTestTotal;
    emit(state.copyWith(
      shotTestCompleted: completed,
      shotTestFinishedAt: done ? DateTime.now() : null,
    ));
  }

  /// Sends a START_CALIBRATION signal to the pickup table for height-sensor
  /// calibration, plus the table's physical geometry (display model + edge
  /// margin) so the ToF sensor can flatten depth beyond the table's real
  /// boundary instead of picking up step-edge noise there.
  void startCalibration(
    double height, {
    String displayModel = 'AIO_550A',
    double edgeMarginMm = 40.0,
    double? displayWidthMm,
    double? displayHeightMm,
  }) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('calibration_start', {
        'height': height,
        'displayModel': displayModel,
        'edgeMarginMm': edgeMarginMm,
        if (displayWidthMm != null) 'displayWidthMm': displayWidthMm,
        if (displayHeightMm != null) 'displayHeightMm': displayHeightMm,
      });
      return;
    }
    _startCalibration((
      height: height,
      displayModel: displayModel,
      edgeMarginMm: edgeMarginMm,
      displayWidthMm: displayWidthMm,
      displayHeightMm: displayHeightMm,
    ));
    emit(state.copyWith(isCalibrating: true, calibrationHeight: height.round()));
  }

  /// Resets the calibration state flag.
  void stopCalibration() => emit(state.copyWith(isCalibrating: false));

  /// Manually retries the label printer connection (Device Management
  /// screen's "off" Label Printer row, tapped) instead of waiting on
  /// whatever external event (e.g. powering the printer back on) might let
  /// it recover on its own — there's no automatic retry once the native
  /// side gives up. The printer is physically wired to the leader only, so
  /// a follower forwards the request instead of acting on a printer it was
  /// never connected to in the first place.
  void reconnectPrinter() {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('reconnect_printer', const {});
      return;
    }
    unawaited(_reconnectPrinter(null));
  }

  /// Manually retries the Caye machine connection (Device Management
  /// screen's "off" Caye Machine row, tapped) — same idea as
  /// [reconnectPrinter]. Caye's socket is lazily opened by whatever command
  /// is sent next (see CayeMachineDataSource._sendPacket), so there's no
  /// dedicated "just reconnect" call — sending the same lightweight
  /// time-sync command the 1-minute heartbeat already uses is enough to
  /// trigger it, with no side effect on the machine itself. Reuses the
  /// existing 'caye_sync' sync type — [_handleFollowerSyncRequest] already
  /// handles it the same way regardless of what triggered it.
  void reconnectCaye() {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('caye_sync', const {});
      return;
    }
    unawaited(_sendTimeSync(NetworkConstants.cayeMachineIp));
  }

  /// Forces an immediate reload of the Recipe/Menu/Option sheets (hamburger
  /// menu's "Recipe Sync" button) — for applying a just-edited sheet without
  /// waiting for the periodic 2-minute Version Info check.
  Future<void> syncRecipeData() async {
    (await _syncRecipeData(null)).fold(
      (e) => Log.e('FlowHub', 'Recipe sync failed: ${e.message}'),
      (_) => Log.d('FlowHub', 'Recipe sync complete'),
    );
  }

  /// Marks a sub-item as cooked and updates its UI state.
  /// 1. Call [_completeCooking] use case
  /// 2. On failure: emit error message, return false
  /// 3. On success: update sub-item to ready state, clear error
  Future<bool> completeCooking(Order order, SubItem subItem) async {
    // final result = await _completeCooking((order: order, subItem: subItem));
    final result = await _completeCooking(
        (order: order, subItem: subItem, reopened: false));
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (ok) {
        if (!ok) {
          emit(
            state.copyWith(errorMessage: 'Failed to mark cooking as complete.'),
          );
          return false;
        }
        final subItemIndex = order.items.indexOf(subItem);
        if (subItemIndex != -1) {
          _updateSubItemByIndex(
            order.orderNo,
            subItemIndex,
            (s) => s.copyWith(
              status: OrderStatus.ready,
              progress: 1.0,
              currentStage: 'Complete',
              brewCompletedAt: s.brewCompletedAt ?? DateTime.now(),
              brewCompletedBy: s.brewCompletedBy ?? FlowHubIdentity.deviceId,
            ),
          );
        }
        emit(state.copyWith(errorMessage: null));
        return true;
      },
    );
  }

  /// Looks up the Google Sheet-sourced menu reference data (hot/iced
  /// availability, thumbnail image) for a menu name, or null if not found.
  MenuInfo? menuInfoFor(String menuName) => menuName.isEmpty
      ? null
      : _getMenuInfo(menuName).fold((_) => null, (r) => r);

  /// Direct-viewable recipe illustration URL for [item] — the recipe
  /// popup's image, sourced from the "Recipe List" sheet's Recipe_Image
  /// column instead of a bundled asset. Null if the sheet has no matching
  /// row/value (the popup just shows no illustration in that case).
  String? recipeImageFor(SubItem item) => item.skuNo.isEmpty
      ? null
      : _getRecipeImage((skuNo: item.skuNo, temp: item.temp)).fold((_) => null, (r) => r);

  /// Recipe version string printed on the label (e.g. "0.90.0729.01") — from
  /// the "Recipe List" sheet's Version column. Null if the sheet has no
  /// matching row/value.
  String? recipeVersionFor(SubItem item) => item.skuNo.isEmpty
      ? null
      : _getRecipeVersion((skuNo: item.skuNo, temp: item.temp)).fold((_) => null, (r) => r);

  /// Base recipe ingredient/device labels (Caye + Nudof) for [item] — the
  /// order list's expanded per-item tags show these alongside the
  /// customer's actual added options ([ingredientsFor]).
  List<String> recipeIngredientLabelsFor(SubItem item) => item.skuNo.isEmpty
      ? const []
      : _getRecipeIngredientLabels((skuNo: item.skuNo, temp: item.temp))
          .fold((_) => const [], (r) => r);

  /// The recipe popup's ingredient pills — base recipe amounts combined with
  /// the order's actual selected options (see
  /// [GetRecipePopupIngredientsUseCase]'s doc comment for the combining
  /// rules). Falls back to the menu's plain default recipe (no SKU/options)
  /// for dev test orders with no real per-order data, same fallback
  /// [ingredientsFor] already uses.
  List<MenuIngredient> recipePopupIngredientsFor(SubItem item) {
    if (item.skuNo.isEmpty) return ingredientsFor(item.menuName, item.selectedOptions);
    return _getRecipePopupIngredients((
      skuNo: item.skuNo,
      menuNameEN: item.menuName,
      temp: item.temp,
      selectedOptions: item.selectedOptions,
    )).fold((_) => const [], (r) => r);
  }

  /// The printed label's [OPTION] section — no recipe data, just the
  /// customer's actual added-beyond-default options (see
  /// [GetLabelOptionsUseCase]'s doc comment for the exact format).
  List<MenuIngredient> labelOptionsFor(String menuName, List<SelectedOption> selectedOptions) =>
      menuName.isEmpty
          ? const []
          : _getLabelOptions((menuNameEN: menuName, selectedOptions: selectedOptions))
              .fold((_) => const [], (r) => r);

  /// Resolves ingredients for display (order-row tags, recipe popup, printed
  /// label). When [selectedOptions] is non-empty (a real kiosk order),
  /// resolves only the customer's actual customizations beyond the recipe
  /// default (see [resolveSelectedOptions]'s doc comment); otherwise falls
  /// back to the menu's static default recipe (dev test orders, which have
  /// no real per-order data).
  List<MenuIngredient> ingredientsFor(
    String menuName, [
    List<SelectedOption> selectedOptions = const [],
  ]) {
    if (selectedOptions.isNotEmpty) {
      return _resolveMenuOptions((menuNameEN: menuName, options: selectedOptions))
          .fold((_) => const [], (r) => r);
    }
    return menuName.isEmpty
        ? const []
        : _getMenuIngredients(menuName).fold((_) => const [], (r) => r);
  }

  /// Marks the order as picked up, moving it into the DONE tab.
  /// 1. Call [_completePickup] use case
  /// 2. On failure: emit error message, return false
  /// 3. On success: mark order picked-up in state, clear error
  Future<bool> completePickup(Order order) async {
    final result = await _completePickup(order);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (ok) {
        if (!ok) {
          emit(
            state.copyWith(errorMessage: 'Failed to mark pickup as complete.'),
          );
          return false;
        }
        final updatedOrders = state.orders.map((o) {
          if (o.orderNo != order.orderNo) return o;
          // return _restampIfTabChanged(o, _markPickedUp(o));
          return _restampIfTabChanged(
            o,
            _markPickedUp(o, by: FlowHubIdentity.deviceId),
          );
        }).toList();
        emit(state.copyWith(orders: updatedOrders, errorMessage: null));
        return true;
      },
    );
  }

  /// No longer used for the printed QR (it carries the full orderNo again);
  /// kept so a scan of an older label (letters stripped) still matches.
  ///
  /// Strips any leading letters from [orderNo] for the printed QR only (the
  /// real orderNo — shown as text on the label, used everywhere else —
  /// is untouched). Diagnostic experiment: the physical scanner drops a
  /// fixed number of leading characters from every scan regardless of
  /// content, and order IDs recently gained a leading letter (e.g. "A9528"
  /// vs. the previously all-digit "9528") — testing whether that leading
  /// letter is a factor. [_handleBarcodeScan]/[_handleQrComplete] match
  /// scanned orders against this stripped form too, so real orderNo lookups
  /// still succeed.
  String _qrOrderNo(String orderNo) => orderNo.replaceFirst(RegExp(r'^[A-Za-z]+'), '');

  /// Real Caye pkey + Nudof dispenser string for [item]'s recipe — see
  /// GetRecipeDispenserUseCase; always succeeds (falls back to the sheet's
  /// own safe no-op values), so the Left branch here never actually triggers.
  /// A manual item (POS `manual`, or an UNMAPPED SKU) gets no recipe: its
  /// label QR carries nothing for the dispenser (`N:0`) or Caye (pkey 0).
  // RecipeDispenser _recipeDispenserFor(SubItem item) => item.manual
  // Food has no recipe either.
  RecipeDispenser _recipeDispenserFor(SubItem item) => item.manual || item.isFood
      ? (cayePkey: '0', dispenserData: 'N:0')
      : _getRecipeDispenser((
    skuNo: item.skuNo,
    temp: item.temp,
    selectedOptions: item.selectedOptions,
  )).fold((_) => (cayePkey: '0', dispenserData: 'N:0'), (r) => r);

  /// Builds (or reuses the in-flight) print job for one sub-item of [order].
  ManufacturingQueueItem _buildPrintJob(Order order, int index, String totSeq) {
    final seq = (index + 1).toString().padLeft(2, '0');
    return _manufacturingQueue.firstWhere(
      (q) => q.orderNo == order.orderNo && q.subItemIndex == index,
      orElse: () {
        final dispenser = _recipeDispenserFor(order.items[index]);
        final pKey = dispenser.cayePkey;
        return ManufacturingQueueItem(
          machineIp: NetworkConstants.cayeMachineIp,
          productKey: pKey,
          machineOrderNo: '${order.orderNo}.$seq',
          orderNo: order.orderNo,
          subItemIndex: index,
          // Full orderNo in the label QR (see _startManufacturing).
          // qrData: '${dispenser.dispenserData}|${_qrOrderNo(order.orderNo)}.$seq.$totSeq,pkey:$pKey',
          qrData: '${dispenser.dispenserData}|${order.orderNo}.$seq.$totSeq,pkey:$pKey',
        );
      },
    );
  }

  /// Enqueues print jobs for every sub-item in [order] and starts the print queue.
  void printOrderLabels(Order order) {
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('print_order', {'orderNo': order.orderNo});
      return;
    }
    final totSeq = order.items.length.toString().padLeft(2, '0');
    // for (int i = 0; i < order.items.length; i++) {
    //   _pendingPrintJobs.add(_buildPrintJob(order, i, totSeq));
    // }
    // One label per group: two food items share one (see Order.labelGroups).
    for (final List<int> group in order.labelGroups) {
      _pendingPrintJobs.add(_buildPrintJob(order, group.first, totSeq));
    }
    unawaited(this._processPrintQueue());
  }

  /// Enqueues a print job for just one sub-item — the expanded panel's
  /// per-item QR button, as opposed to [printOrderLabels]' whole-order print.
  void printSingleLabel(Order order, int subItemIndex) {
    if (subItemIndex < 0 || subItemIndex >= order.items.length) return;
    if (FlowHubIdentity.role == FlowHubRole.follower) {
      _requestSync('print_single', {
        'orderNo': order.orderNo,
        'subItemIndex': subItemIndex,
      });
      return;
    }
    final totSeq = order.items.length.toString().padLeft(2, '0');
    // _pendingPrintJobs.add(_buildPrintJob(order, subItemIndex, totSeq));
    // A food item reprints the label it shares with its pair.
    _pendingPrintJobs.add(
        _buildPrintJob(order, order.labelGroupOf(subItemIndex).first, totSeq));
    unawaited(this._processPrintQueue());
  }

  /// Cancels all stream subscriptions and releases machine/printer resources.
  /// Called from [FlowHubMainScreen.dispose] when the screen exits.
  @override
  Future<void> close() async {
    await _connectionSubscription?.cancel();
    await _barcodeScanSubscription?.cancel();
    await _qrCompleteSubscription?.cancel();
    await _pickupCompleteSubscription?.cancel();
    await _kioskOrderSubscription?.cancel();
    await _posOrderSubscription?.cancel();
    await _posCancelAlertController.close();
    await _sodEodSignalSubscription?.cancel();
    await _knownDeviceHeartbeatSubscription?.cancel();
    await _knownDevicesSubscription?.cancel();
    await _qrRoutingSubscription?.cancel();
    await _machineProgressSubscription?.cancel();
    await _printerStatusSubscription?.cancel();
    await _printerConnectionSubscription?.cancel();
    await _cayeConnectionSubscription?.cancel();
    await _nudofOnlineSubscription?.cancel();
    await _wledOnlineSubscription?.cancel();
    await _nudofPowerSubscription?.cancel();
    await _calibrationStatusSubscription?.cancel();
    await _leaderUpdateSubscription?.cancel();
    await _doneOrdersSubscription?.cancel();
    _doneCheckTimer?.cancel();
    await _followerSyncRequestSubscription?.cancel();
    await _deviceInfoChangedSubscription?.cancel();
    // Back to the default answer (ACK) once this cubit can no longer judge.
    _setUpdateBusyCheck(null);
    _availabilityTimer?.cancel();
    _gaugeTickTimer?.cancel();
    _pendingBroadcastTimer?.cancel();
    _dailyRolloverTimer?.cancel();
    _dumpCheckTimer?.cancel();
    for (final Timer timer in _recallScanTimers.values) {
      timer.cancel();
    }
    _recallScanTimers.clear();
    _printerRetryTimer?.cancel();
    _persistOrdersTimer?.cancel();
    _disposeMachine(null);
    _disposePrinter(null);
    _disconnectOrderSocket();
    return super.close();
  }
}

/// A printed label waiting to be removed — see
/// [FlowHubCubit._awaitingDetachQueue].
typedef _LabelJob = ({
  String orderNo,
  int subItemIndex,
  int labelId,
  bool printed,
  bool sawAttached,
});

extension on _LabelJob {
  _LabelJob copyWith({bool? printed, bool? sawAttached}) => (
    orderNo: orderNo,
    subItemIndex: subItemIndex,
    labelId: labelId,
    printed: printed ?? this.printed,
    sawAttached: sawAttached ?? this.sawAttached,
  );
}

import 'dart:async';
import 'dart:convert';

import 'package:flowhub/core/constants/local_subnet_resolver.dart';
import 'package:flowhub/core/constants/network.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:injectable/injectable.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// One message seen on the store broker.
typedef MqttTapMessage = ({
  String topic,
  String text,
  bool retained,
  DateTime receivedAt,
});

/// Listens to all of the store's MQTT traffic (`beta/#`) for the Flow Log.
///
/// Its own connection (client ID `<device id>-log`), apart from
/// [MqttDataSource]: adding `beta/#` there could deliver the order topics
/// twice, and this one also hears the hub's own publishes.
abstract interface class IMqttLogTapDataSource {
  Stream<MqttTapMessage> get messages;

  /// Connects and subscribes; retries until it gets through.
  Future<void> start();
}

@LazySingleton(as: IMqttLogTapDataSource)
class MqttLogTapDataSource implements IMqttLogTapDataSource {
  static const String _tag = 'MqttLogTap';
  static const String _topicAll = 'beta/#';
  static const Duration _retryInterval = Duration(seconds: 10);

  /// Same as the hub's own store connection.
  static const int _keepAliveSeconds = 15;
  static const int _noResponseSeconds = 15;

  final StreamController<MqttTapMessage> _controller =
      StreamController<MqttTapMessage>.broadcast();
  MqttServerClient? _client;
  Timer? _retryTimer;
  bool _started = false;

  @override
  Stream<MqttTapMessage> get messages => _controller.stream;

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _connect();
  }

  /// 1. Waits for the store subnet, then connects with a clean session.
  /// 2. Subscribes `beta/#` (again after every auto-reconnect).
  /// 3. Retries every [_retryInterval] when the first connect fails.
  Future<void> _connect() async {
    _retryTimer?.cancel();
    _client?.disconnect();
    await LocalSubnetResolver.ready;
    final String clientId = '${NetworkConstants.mqttDeviceId}-log';
    final MqttServerClient client = MqttServerClient(
      NetworkConstants.mqttBrokerHost,
      clientId,
    );
    client.port = NetworkConstants.mqttBrokerPort;
    client.keepAlivePeriod = _keepAliveSeconds;
    client.disconnectOnNoResponsePeriod = _noResponseSeconds;
    client.autoReconnect = true;
    client.logging(on: false);
    client.onConnected = () => Log.i(_tag, 'Connected as $clientId');
    client.onAutoReconnect = () => Log.w(_tag, 'Connection lost — reconnecting');
    client.onAutoReconnected = () => Log.i(_tag, 'Reconnected');
    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .authenticateAs(
          NetworkConstants.mqttUsername,
          NetworkConstants.mqttPassword,
        );
    _client = client;
    try {
      await client.connect();
    } catch (e) {
      Log.e(_tag, 'Connect error: $e — retrying in ${_retryInterval.inSeconds}s');
      client.disconnect();
      _scheduleRetry();
      return;
    }
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      Log.e(_tag, 'Connect failed: ${client.connectionStatus}');
      client.disconnect();
      _scheduleRetry();
      return;
    }
    client.subscribe(_topicAll, MqttQos.atLeastOnce);
    client.updates?.listen(_handleUpdates);
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(_retryInterval, () => unawaited(_connect()));
  }

  void _handleUpdates(List<MqttReceivedMessage<MqttMessage>> events) {
    final DateTime now = DateTime.now();
    for (final MqttReceivedMessage<MqttMessage> event in events) {
      final MqttMessage message = event.payload;
      if (message is! MqttPublishMessage) continue;
      _controller.add((
        topic: event.topic,
        text: const Utf8Decoder(
          allowMalformed: true,
        ).convert(message.payload.message),
        retained: message.header?.retain ?? false,
        receivedAt: now,
      ));
    }
  }
}

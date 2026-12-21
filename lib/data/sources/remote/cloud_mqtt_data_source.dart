import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flowhub/core/constants/cloud_constants.dart';
import 'package:flowhub/core/utils/cloud_format.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:flowhub/core/utils/mqtt_tls.dart';
import 'package:flowhub/domain/entities/cloud/cloud_identity.dart';
import 'package:injectable/injectable.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// One message received from the cloud broker.
typedef CloudMqttMessage = ({String topic, Map<String, dynamic> json});

/// The single MQTT connection to the Flow Cloud broker.
///
/// Separate from [IMqttDataSource] (the store's local broker): different
/// broker, credentials and client ID, and a persistent QoS 1 session so the
/// broker queues cloud → Hub messages while the Hub is offline.
abstract interface class ICloudMqttDataSource {
  /// Connection state changes (`true` = connected).
  Stream<bool> get connectionStream;

  /// Current connection state.
  bool get isConnected;

  /// Every JSON message received on a subscribed topic.
  Stream<CloudMqttMessage> get messages;

  /// Every message [publish] handed to the broker (the Flow Log records the
  /// POS order acks from it).
  Stream<CloudMqttMessage> get sent;

  /// The identity of the current session; `null` before [connect].
  CloudIdentity? get identity;

  /// Fires each time [connect] switches to a new identity.
  Stream<CloudIdentity> get identityStream;

  /// Connects as [identity] (MQTT client ID = hub ID). Reconnects when the
  /// identity changed; a no-op when already connected as [identity].
  Future<void> connect(CloudIdentity identity);

  /// Subscribes to [topic] at QoS 1, now if connected and again on every
  /// reconnect.
  void subscribe(String topic);

  /// Publishes [payload] as JSON at QoS 1, retained when [retain].
  /// Returns `false` when not connected (the caller keeps it for a resend).
  // bool publish(String topic, Map<String, dynamic> payload);
  bool publish(
    String topic,
    Map<String, dynamic> payload, {
    bool retain = false,
  });
}

@Singleton(as: ICloudMqttDataSource)
class CloudMqttDataSource implements ICloudMqttDataSource {
  static const String _tag = 'CloudMqtt';
  static const Duration _retryInterval = Duration(seconds: 10);
  /// Ping every 15 s; no answer within another 15 s drops the connection
  /// and auto-reconnect takes over, so a dead link (e.g. the internet cut)
  /// is noticed in about 30 s. Same as the store broker; provisional.
  static const int _keepAliveSeconds = 15;
  static const int _noResponseSeconds = 15;

  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();
  final StreamController<CloudMqttMessage> _messageController =
      StreamController<CloudMqttMessage>.broadcast();
  final StreamController<CloudIdentity> _identityController =
      StreamController<CloudIdentity>.broadcast();
  final StreamController<CloudMqttMessage> _sentController =
      StreamController<CloudMqttMessage>.broadcast();
  final Set<String> _subscriptions = <String>{};
  CloudIdentity? _identity;

  MqttServerClient? _client;
  String? _clientId;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updates;
  Timer? _retryTimer;

  @override
  Stream<bool> get connectionStream => _connectionController.stream;

  @override
  bool get isConnected =>
      _client?.connectionStatus?.state == MqttConnectionState.connected;

  @override
  Stream<CloudMqttMessage> get messages => _messageController.stream;

  @override
  Stream<CloudMqttMessage> get sent => _sentController.stream;

  @override
  CloudIdentity? get identity => _identity;

  @override
  Stream<CloudIdentity> get identityStream => _identityController.stream;

  /// 1. No-op when the broker is not configured, or already connected as
  ///    [identity].
  /// 2. Drops the old client (also under the same identity, so two clients
  ///    never share one client ID), and announces a changed identity on
  ///    [identityStream] (topic owners re-subscribe from it).
  /// 3. Connects (over TLS on port 8883, see [MqttTls]) with a persistent
  ///    session (no clean start) and auto reconnect; a failed first attempt retries every [_retryInterval].
  /// 4. Subscribes every registered topic and starts routing messages.
  @override
  Future<void> connect(CloudIdentity identity) async {
    final String clientId = identity.hubId;
    if (_identity != identity) {
      _identity = identity;
      _identityController.add(identity);
    }
    if (!CloudConstants.isMqttConfigured) {
      Log.w(_tag, 'CLOUD_MQTT_HOST not set — cloud connection disabled');
      return;
    }
    // Loaded before the old client is dropped: from there on, dropping it and
    // creating the new one must not be split by another wait.
    final SecurityContext? tls = MqttTls.isSecurePort(CloudConstants.mqttPort)
        ? await MqttTls.load()
        : null;
    if (_clientId == clientId && isConnected) return;
    _retryTimer?.cancel();
    // if (_clientId != clientId) {
    //   await _updates?.cancel();
    //   _updates = null;
    //   _client?.disconnect();
    //   _client = null;
    // }
    // Always drop the old client: one left auto-reconnecting under the same
    // client ID kicks the new one off the broker, and back, without end.
    await _updates?.cancel();
    _updates = null;
    _client?.disconnect();
    _client = null;
    _clientId = clientId;

    final MqttServerClient client = MqttServerClient(
      CloudConstants.mqttHost,
      clientId,
    );
    client.port = CloudConstants.mqttPort;
    if (tls != null) {
      client.secure = true;
      client.securityContext = tls;
    }
    client.keepAlivePeriod = _keepAliveSeconds;
    client.disconnectOnNoResponsePeriod = _noResponseSeconds;
    client.autoReconnect = true;
    client.resubscribeOnAutoReconnect = false;
    client.logging(on: false);
    // A dropped client's late callbacks must not report the current one's
    // connection.
    bool isCurrent() => identical(_client, client);
    client.onConnected = () {
      if (!isCurrent()) return;
      Log.i(_tag, 'Connected (${CloudConstants.mqttHost}) as $clientId');
      _publishStatus(client, identity, online: true);
      _connectionController.add(true);
    };
    client.onDisconnected = () {
      if (!isCurrent()) return;
      Log.w(_tag, 'Disconnected');
      _connectionController.add(false);
    };
    // Auto-reconnect does not call onDisconnected, so the connection is
    // reported lost here (order sync counts the downtime from this).
    client.onAutoReconnect = () {
      if (!isCurrent()) return;
      Log.w(_tag, 'Connection lost — auto-reconnecting');
      _connectionController.add(false);
    };
    client.onAutoReconnected = () {
      if (!isCurrent()) return;
      Log.i(_tag, 'Auto-reconnected');
      _publishStatus(client, identity, online: true);
      _subscribeAll(client);
      _connectionController.add(true);
    };
    // client.connectionMessage = MqttConnectMessage()
    //     .withClientIdentifier(clientId)
    //     .authenticateAs(
    //       CloudConstants.mqttUsername,
    //       CloudConstants.mqttPassword,
    //     );
    // Last Will: the broker marks this Hub OFFLINE (retained) on its own
    // when the connection drops uncleanly (power cut, network loss), so the
    // cloud sees a leader go down without waiting for it.
    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(
          CloudConstants.mqttUsername,
          CloudConstants.mqttPassword,
        )
        .withWillTopic(_statusTopic(identity))
        .withWillMessage(jsonEncode(_statusPayload(identity, online: false)))
        .withWillQos(MqttQos.atLeastOnce)
        .withWillRetain();
    // Persistent session (no startClean()): the broker keeps the QoS 1
    // subscriptions and queues every message while the Hub is offline.
    _client = client;

    try {
      await client.connect();
    } catch (e) {
      Log.e(_tag, 'Connect error: $e — retrying in ${_retryInterval.inSeconds}s');
      client.disconnect();
      _scheduleRetry();
      return;
    }
    if (!isConnected) {
      Log.e(_tag, 'Connect failed: ${client.connectionStatus}');
      client.disconnect();
      _scheduleRetry();
      return;
    }
    _subscribeAll(client);
    await _updates?.cancel();
    _updates = client.updates?.listen(_handleUpdates);
  }

  @override
  void subscribe(String topic) {
    if (!_subscriptions.add(topic)) return;
    final MqttServerClient? client = _client;
    if (client != null && isConnected) {
      client.subscribe(topic, MqttQos.atLeastOnce);
    }
  }

  @override
  // bool publish(String topic, Map<String, dynamic> payload) {
  bool publish(
    String topic,
    Map<String, dynamic> payload, {
    bool retain = false,
  }) {
    final MqttServerClient? client = _client;
    if (client == null || !isConnected) return false;
    final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder()
      ..addUTF8String(jsonEncode(payload));
    // client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
    client.publishMessage(
      topic,
      MqttQos.atLeastOnce,
      builder.payload!,
      retain: retain,
    );
    _sentController.add((topic: topic, json: payload));
    return true;
  }

  static String _statusTopic(CloudIdentity identity) =>
      '${identity.hubTopicPrefix}/status';

  /// `occurredAt` only when ONLINE: the OFFLINE one is the Last Will, built
  /// at connect time, so its time would be wrong.
  static Map<String, dynamic> _statusPayload(
    CloudIdentity identity, {
    required bool online,
  }) =>
      <String, dynamic>{
        'schemaVersion': 1,
        'storeId': identity.storeId,
        'hubId': identity.hubId,
        'status': online ? 'ONLINE' : 'OFFLINE',
        if (online) 'occurredAt': CloudFormat.timestamp(DateTime.now()),
      };

  /// Retained ONLINE on every (re)connect, replacing the Last Will's OFFLINE.
  void _publishStatus(
    MqttServerClient client,
    CloudIdentity identity, {
    required bool online,
  }) {
    final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder()
      ..addUTF8String(jsonEncode(_statusPayload(identity, online: online)));
    client.publishMessage(
      _statusTopic(identity),
      MqttQos.atLeastOnce,
      builder.payload!,
      retain: true,
    );
  }

  void _subscribeAll(MqttServerClient client) {
    for (final String topic in _subscriptions) {
      client.subscribe(topic, MqttQos.atLeastOnce);
    }
  }

  void _scheduleRetry() {
    final CloudIdentity? identity = _identity;
    if (identity == null) return;
    _retryTimer?.cancel();
    _retryTimer = Timer(_retryInterval, () => unawaited(connect(identity)));
  }

  /// Decodes each publish as UTF-8 JSON and emits it on [messages]; a payload
  /// that is not a JSON object is logged and dropped.
  void _handleUpdates(List<MqttReceivedMessage<MqttMessage>> events) {
    for (final MqttReceivedMessage<MqttMessage> event in events) {
      final MqttMessage message = event.payload;
      if (message is! MqttPublishMessage) continue;
      final String text = const Utf8Decoder(allowMalformed: true)
          .convert(message.payload.message);
      try {
        final Object? decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) {
          _messageController.add((topic: event.topic, json: decoded));
        } else {
          Log.w(_tag, 'Non-object payload on ${event.topic}: $text');
        }
      } catch (e) {
        Log.w(_tag, 'Bad JSON on ${event.topic}: $e');
      }
    }
  }
}

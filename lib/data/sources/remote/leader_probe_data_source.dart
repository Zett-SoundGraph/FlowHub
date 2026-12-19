import 'dart:async';
import 'dart:math';

import 'package:flowhub/core/constants/flowhub_identity.dart';
import 'package:flowhub/core/constants/local_subnet_resolver.dart';
import 'package:flowhub/core/constants/network.dart';
import 'package:flowhub/core/utils/log.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// Looks, once at app start, for a leader FlowHub that is already running.
///
/// Used before this Hub starts as the leader: if a follower was promoted
/// while this one was down, starting as the leader too would give the store
/// two leaders (fighting over the `flowhub-leader` client ID on the local
/// broker, and both reporting LEADER to Flow Cloud). Uses its own short-lived
/// client ID, so it never kicks the running leader off the broker.
class LeaderProbeDataSource {
  static const String _tag = 'LeaderProbe';
  static const Duration _subnetTimeout = Duration(seconds: 5);
  static const int _connectTimeoutMs = 4000;

  /// One missed 5 s heartbeat plus margin.
  static const Duration _listen = Duration(seconds: 6);

  /// Whether a live (not retained) leader heartbeat arrives within [_listen].
  /// `false` when the broker can't be reached: nothing to defer to then.
  Future<bool> isLeaderOnline() async {
    try {
      await LocalSubnetResolver.ready.timeout(_subnetTimeout);
    } on TimeoutException {
      Log.w(_tag, 'Subnet not resolved — using the fallback broker address');
    }
    final String clientId =
        'flowhub-probe-${Random().nextInt(1 << 32).toRadixString(16)}';
    final MqttServerClient client =
        MqttServerClient(NetworkConstants.mqttBrokerHost, clientId)
          ..port = NetworkConstants.mqttBrokerPort
          ..keepAlivePeriod = 10
          ..connectTimeoutPeriod = _connectTimeoutMs
          ..logging(on: false);
    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(
          NetworkConstants.mqttUsername,
          NetworkConstants.mqttPassword,
        )
        .startClean();
    try {
      await client.connect();
    } catch (e) {
      Log.w(_tag, 'Broker not reachable ($e) — no leader check');
      client.disconnect();
      return false;
    }
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      client.disconnect();
      return false;
    }
    final Completer<bool> seen = Completer<bool>();
    final StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? sub =
        client.updates?.listen((List<MqttReceivedMessage<MqttMessage>> events) {
      for (final MqttReceivedMessage<MqttMessage> event in events) {
        final MqttMessage message = event.payload;
        // A retained heartbeat is replayed even for a leader that is gone.
        if (message is MqttPublishMessage &&
            !(message.header?.retain ?? false) &&
            !seen.isCompleted) {
          seen.complete(true);
        }
      }
    });
    client.subscribe(
      'beta/system/heartbeat/${FlowHubIdentity.leaderDeviceId}',
      MqttQos.atMostOnce,
    );
    final bool online = await seen.future.timeout(_listen, onTimeout: () => false);
    await sub?.cancel();
    client.disconnect();
    Log.i(_tag, online ? 'Another leader is online' : 'No other leader online');
    return online;
  }
}

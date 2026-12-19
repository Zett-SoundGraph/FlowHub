import 'dart:async';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:flowhub/core/constants/index.dart';
import 'package:flowhub/core/di/di.config.dart';
import 'package:flowhub/core/di/service_locator.dart';
import 'package:flowhub/core/env/env.dart';
import 'package:flowhub/data/network/common_interceptor.dart';
import 'package:flowhub/data/network/rest_client.dart';
import 'package:flowhub/data/platform/flow_updater_service.dart';
import 'package:flowhub/data/sources/local/hub_role_data_source.dart';
import 'package:flowhub/data/sources/remote/leader_probe_data_source.dart';
import 'package:flowhub/domain/repositories/menu_repository.dart';

export 'package:flowhub/core/di/service_locator.dart';

@InjectableInit(
  initializerName: r'$initGetIt',
  preferRelativeImports: true,
  asExtension: false,
)
Future<void> setupLocator(Env env) async {
  // Starts background subnet detection (see LocalSubnetResolver) — not
  // awaited: NetworkConstants.cayeMachineIp/mqttBrokerHost/labelPrinterIp
  // fall back to the currently-deployed site's subnet until this resolves,
  // so nothing here needs to block on it (each of those connections already
  // retries on its own and picks up the corrected value automatically).
  LocalSubnetResolver.resolve();

  // Resolves whether this build is the leader or a follower unit from its
  // own IP — must happen before anything reads NetworkConstants.mqttDeviceId
  // (MQTT doesn't connect until FlowHubCubit initializes post-runApp, but
  // resolving it this early keeps the identity settled before DI wiring).
  // await FlowHubIdentity.resolve();
  // The role saved on the Device Setting screen comes first; registered by
  // hand (like FlowUpdaterService) since it is needed before the graph.
  final IHubRoleDataSource hubRoleDataSource = HubRoleDataSource();
  getIt.registerSingleton<IHubRoleDataSource>(hubRoleDataSource);
  await FlowHubIdentity.resolve(savedRole: await hubRoleDataSource.readRole());
  // A leader that was down while a follower got promoted steps down here,
  // before it connects as `flowhub-leader` (adds up to ~6 s to a leader's
  // start; followers skip it).
  if (FlowHubIdentity.role == FlowHubRole.leader &&
      await LeaderProbeDataSource().isLeaderOnline()) {
    try {
      await hubRoleDataSource.saveRole(FlowHubRole.follower);
      // Sent to FlowManager (/clone/hub-role) by HubRoleRepository once the
      // device ID is known; never LEADER here, or the cloud would make this
      // Hub the leader again.
      await hubRoleDataSource.savePendingReport(FlowHubRole.follower);
    } catch (_) {
      // Still runs as a follower this time; checked again at the next start.
    }
    await FlowHubIdentity.resolve(savedRole: FlowHubRole.follower);
    FlowHubIdentity.steppedDownAtStart = true;
  }

  Dio dio = Dio();
  dio.interceptors.add(CommonInterceptor());
  dio.options
    ..connectTimeout = (NetworkConstants.connectionTimeout)
    ..receiveTimeout = (NetworkConstants.receiveTimeout)
    ..sendTimeout = (NetworkConstants.sendTimeout)
    ..headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    }
    ..followRedirects = false;

  getIt.registerSingleton<Dio>(dio);
  getIt.registerSingleton<RestClient>(RestClient(dio, baseUrl: env.apiUrl));
  getIt.registerSingleton<Env>(env);
  // One FlowUpdater link for the whole app (see FlowUpdaterService). Registered
  // by hand, like FlowKioskApp, before the generated graph that depends on it.
  getIt.registerSingleton<FlowUpdaterService>(FlowUpdaterService());
  $initGetIt(getIt);

  // MenuRepository loads menu/option data over the network (Google Sheet
  // CSV fetches) — deliberately NOT awaited here. Unlike the old bundled
  // recipe.csv (instant local read), this can take up to several times
  // NetworkConstants' 60s timeout if the device has no route to the
  // internet, which would otherwise block the splash screen from ever
  // reaching runApp(). It loads in the background instead; the UI already
  // tolerates menu lookups returning null/empty until it finishes.
  unawaited(getIt<MenuRepository>().load());
}

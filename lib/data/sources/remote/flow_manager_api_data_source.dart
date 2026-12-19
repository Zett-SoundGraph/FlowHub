import 'package:dio/dio.dart';
import 'package:flowhub/core/constants/cloud_constants.dart';
import 'package:flowhub/core/constants/network.dart';
import 'package:flowhub/domain/exception/base_exception.dart';
import 'package:injectable/injectable.dart';

/// FlowManager's device REST API (`/api/v2/rest/...`, `x-api-key` auth).
///
/// Its own [Dio], not the shared RestClient: a different base URL and auth
/// header. Every call returns the `data` object of FlowManager's
/// `{status, retCode, retMsg, data}` envelope.
abstract interface class IFlowManagerApiDataSource {
  /// `GET /api/v2/rest/device/state?storeId=`
  Future<Map<String, dynamic>> getDeviceState(String storeId);

  /// `GET /api/v2/rest/store/version/builds?storeId=&deviceId=`
  Future<Map<String, dynamic>> getDeviceBuilds(String storeId, String deviceId);

  /// `POST /api/v2/rest/store/version/update` with
  /// `{devices:[{deviceId, versionId?}]}` (no versionId: the device gets its
  /// latest build).
  Future<Map<String, dynamic>> requestUpdate(
    List<({String deviceId, int? versionId})> devices,
  );

  /// `POST /api/v2/rest/order/sync`: up to 100 order messages (each exactly
  /// the MQTT order message). Returns `results`, one per message in request
  /// order. A failure throws [BaseException]; a
  /// [BaseException.serverException] carries the HTTP status (-1 when
  /// there was no response).
  Future<List<Map<String, dynamic>>> syncOrders({
    required String storeId,
    required String hubId,
    required String reason,
    required List<Map<String, dynamic>> orders,
  });

  /// `PUT /api/v2/rest/clone/hub-role?id=` with `{hubRole}` (`LEADER` /
  /// `FOLLOWER`). Returns the role FlowManager now holds for the Hub, or
  /// `null` for `status: noData` (unknown CloneID). Errors throw like
  /// [syncOrders] (400: bad hubRole, 409: not a FLOW_HUB or no store).
  Future<String?> putHubRole({
    required String cloneId,
    required String hubRole,
  });
}

@Singleton(as: IFlowManagerApiDataSource)
class FlowManagerApiDataSource implements IFlowManagerApiDataSource {
  FlowManagerApiDataSource()
    : _dio = Dio(
        BaseOptions(
          baseUrl: CloudConstants.apiUrl,
          connectTimeout: NetworkConstants.connectionTimeout,
          receiveTimeout: NetworkConstants.receiveTimeout,
          sendTimeout: NetworkConstants.sendTimeout,
          headers: <String, dynamic>{'x-api-key': CloudConstants.apiKey},
        ),
      );

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> getDeviceState(String storeId) => _data(
    _dio.get<Map<String, dynamic>>(
      '/api/v2/rest/device/state',
      queryParameters: <String, dynamic>{'storeId': storeId},
    ),
  );

  @override
  Future<Map<String, dynamic>> getDeviceBuilds(
    String storeId,
    String deviceId,
  ) => _data(
    _dio.get<Map<String, dynamic>>(
      '/api/v2/rest/store/version/builds',
      queryParameters: <String, dynamic>{
        'storeId': storeId,
        'deviceId': deviceId,
      },
    ),
  );

  @override
  Future<Map<String, dynamic>> requestUpdate(
    List<({String deviceId, int? versionId})> devices,
  ) => _data(
    _dio.post<Map<String, dynamic>>(
      '/api/v2/rest/store/version/update',
      data: <String, dynamic>{
        'devices': <Map<String, dynamic>>[
          for (final d in devices)
            <String, dynamic>{
              'deviceId': d.deviceId,
              if (d.versionId != null) 'versionId': d.versionId,
            },
        ],
      },
    ),
  );

  @override
  Future<List<Map<String, dynamic>>> syncOrders({
    required String storeId,
    required String hubId,
    required String reason,
    required List<Map<String, dynamic>> orders,
  }) async {
    final Map<String, dynamic> data = await _data(
      _dio.post<Map<String, dynamic>>(
        '/api/v2/rest/order/sync',
        data: <String, dynamic>{
          'storeId': storeId,
          'hubId': hubId,
          'reason': reason,
          'orders': orders,
        },
      ),
    );
    final Object? results = data['results'];
    return results is List
        ? results.whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];
  }

  @override
  Future<String?> putHubRole({
    required String cloneId,
    required String hubRole,
  }) async {
    final Map<String, dynamic>? data = await _dataOrNull(
      () => _dio.put<Map<String, dynamic>>(
        '/api/v2/rest/clone/hub-role',
        queryParameters: <String, dynamic>{'id': cloneId},
        data: <String, dynamic>{'hubRole': hubRole},
      ),
    );
    return data?['hubRole']?.toString();
  }

  /// Like [_data], but `null` for FlowManager's `status: noData` instead of
  /// an error. Takes the request as a callback, so nothing is sent while the
  /// API is not configured.
  Future<Map<String, dynamic>?> _dataOrNull(
    Future<Response<Map<String, dynamic>>> Function() send,
  ) async {
    if (!CloudConstants.isApiConfigured) {
      throw const BaseException(
        message: 'FLOW_MANAGER_API_URL / FLOW_MANAGER_API_KEY not set',
      );
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await send();
    } on DioException catch (e) {
      return _data(Future<Response<Map<String, dynamic>>>.error(e));
    }
    if (response.data?['status'] == 'noData') return null;
    return _data(Future<Response<Map<String, dynamic>>>.value(response));
  }

  /// 1. Fails fast when the API URL or key is not configured.
  /// 2. Unwraps `data`; a non-success envelope or HTTP error becomes a
  ///    [BaseException.serverException] with FlowManager's message.
  Future<Map<String, dynamic>> _data(
    Future<Response<Map<String, dynamic>>> request,
  ) async {
    if (!CloudConstants.isApiConfigured) {
      throw const BaseException(
        message: 'FLOW_MANAGER_API_URL / FLOW_MANAGER_API_KEY not set',
      );
    }
    try {
      final Response<Map<String, dynamic>> response = await request;
      final Map<String, dynamic> body =
          response.data ?? <String, dynamic>{};
      final Object? data = body['data'];
      if (data is Map<String, dynamic>) return data;
      throw BaseException.serverException(
        statusCode: response.statusCode ?? -1,
        message: body['retMsg']?.toString() ?? 'Empty response',
      );
    } on DioException catch (e) {
      final Object? body = e.response?.data;
      final String message = body is Map
          ? body['retMsg']?.toString() ?? e.message ?? ''
          : e.message ?? '';
      throw BaseException.serverException(
        statusCode: e.response?.statusCode ?? -1,
        message: message,
      );
    }
  }
}

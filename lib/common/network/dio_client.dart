import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'network_status.dart';

class DioClient {
  static const baseUrl = 'https://www.ebi.ac.uk/chembl/api/data/';

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      ),
    );

    // Browser HTTP cache must not disguise Offline as a successful API call.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (isNetworkOffline) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
          } else {
            handler.next(options);
          }
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          responseBody: false,
          logPrint: (message) => debugPrint(message.toString()),
        ),
      );
    }

    return dio;
  }
}

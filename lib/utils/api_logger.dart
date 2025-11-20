/**
 * Created by TARUN PAL
 */

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiLogger extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('API Request: ${options.method} ${options.uri}');
      if (options.queryParameters.isNotEmpty) {
        options.queryParameters.forEach((key, value) {
          if (key == 'api_key') {
            print('  $key: ${_maskApiKey(value.toString())}');
          } else {
            print('  $key: $value');
          }
        });
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('API Response: ${response.statusCode} ${response.requestOptions.uri}');
      if (response.data is Map) {
        final data = response.data as Map;
        if (data.containsKey('results') && data['results'] is List) {
          print('  Results: ${(data['results'] as List).length}');
        }
      }
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('API Error: ${err.type} - ${err.message}');
      print('  URL: ${err.requestOptions.uri}');
      if (err.response != null) {
        print('  Status: ${err.response?.statusCode}');
      }
    }
    super.onError(err, handler);
  }

  String _maskApiKey(String apiKey) {
    if (apiKey.length <= 8) return '***';
    return '${apiKey.substring(0, 4)}...${apiKey.substring(apiKey.length - 4)}';
  }
}


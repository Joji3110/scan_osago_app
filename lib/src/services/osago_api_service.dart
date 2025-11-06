import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:scan_osago_anpr/src/screens/osago_scan/models/osago_response.dart';
import 'package:scan_osago_anpr/src/services/network_exception.dart';

abstract class OsagoApiService {
  Future<OsagoResponse> checkOsago(String plate);
}

class OsagoApiServiceImpl implements OsagoApiService {
  late final Dio _dio;
  final Map<String, DateTime> _lastRequestTime = {};

  static const String _baseUrl = 'https://oa.kg/api';
  static const Duration _timeout = Duration(seconds: 5);
  static const Duration _minRequestInterval = Duration(seconds: 2);

  OsagoApiServiceImpl() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        sendTimeout: _timeout,
        validateStatus: (status) => status != null && status < 500,
        followRedirects: true,
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          error: true,
        ),
      );
    }
  }

  @override
  Future<OsagoResponse> checkOsago(String plate) async {
    final lastRequest = _lastRequestTime[plate];
    if (lastRequest != null) {
      final diff = DateTime.now().difference(lastRequest);
      if (diff < _minRequestInterval) {
        if (kDebugMode) {
          print('⏱Слишком частый запрос для $plate. Осталось: ${_minRequestInterval.inSeconds - diff.inSeconds}с');
        }
        throw Exception('Подождите ${_minRequestInterval.inSeconds - diff.inSeconds}с');
      }
    }
    _lastRequestTime[plate] = DateTime.now();

    try {
      final response = await _makeRequestWithRetry(plate);
      return _parseResponse(response);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Ошибка API: ${e.type} - ${e.message}');
      }
      throw _handleDioError(e);
    } catch (e) {
      if (kDebugMode) {
        print('Неизвестная ошибка: $e');
      }
      rethrow;
    }
  }

  Future<Response> _makeRequestWithRetry(String plate) async {
    try {
      return await _dio.get('/osago/$plate');
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        if (kDebugMode) {
          print('🔄 Повторная попытка для $plate...');
        }
        await Future.delayed(const Duration(milliseconds: 500));
        return await _dio.get('/osago/$plate');
      }
      rethrow;
    }
  }

  OsagoResponse _parseResponse(Response response) {
    if (response.statusCode == 200) {
      final data = response.data;

      if (kDebugMode) {
        print('Ответ API: $data');
      }

      if (data is Map<String, dynamic>) {
        return OsagoResponse.fromJson(data);
      } else {
        throw Exception('Неверный формат ответа');
      }
    } else if (response.statusCode == 404) {
      throw Exception('Номер не найден в базе');
    } else {
      throw Exception('Ошибка сервера: ${response.statusCode}');
    }
  }

  bool _isNetworkError(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('Время ожидания истекло');
      case DioExceptionType.connectionError:
        return NetworkException('Нет подключения к интернету');
      case DioExceptionType.badResponse:
        if(e.response?.statusCode == 404) {
          return Exception('Номер не найден в базе');
        }
        return Exception('Ошибка сервера: ${e.response?.statusCode}');
      default:
        return Exception('Ошибка сети: ${e.message}');
    }
  }
}

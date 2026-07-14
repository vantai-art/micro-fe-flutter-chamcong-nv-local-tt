import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class ApiClient {
  static final _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  static Future<void> init() async {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException e, handler) {
        final msg = e.response?.data is Map
            ? (e.response!.data['message'] ?? e.response!.data.toString())
            : e.message ?? 'Lỗi kết nối';
        handler.reject(DioException(
          requestOptions: e.requestOptions,
          error: msg,
          response: e.response,
          type: e.type,
        ));
      },
    ));
  }

  static Future<dynamic> get(String path) async {
    try {
      final res = await _dio.get(path);
      return res.data;
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message);
    }
  }

  static Future<dynamic> post(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.post(path, data: data);
      return res.data;
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message);
    }
  }

  static Future<dynamic> put(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put(path, data: data);
      return res.data;
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message);
    }
  }
}

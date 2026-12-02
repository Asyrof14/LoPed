import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Token disimpan di secure storage (Keystore/Keychain).
class TokenStore {
  final _s = const FlutterSecureStorage();
  Future<String?> read() => _s.read(key: 'token');
  Future<void> write(String t) => _s.write(key: 'token', value: t);
  Future<int?> readUserId() async =>
      int.tryParse(await _s.read(key: 'uid') ?? '');
  Future<void> writeUserId(int id) => _s.write(key: 'uid', value: '$id');
  Future<void> clear() async {
    await _s.delete(key: 'token');
    await _s.delete(key: 'uid');
  }
}

/// Error terstruktur dari backend: {success:false, code, message, errors:{field:[..]}}
class ApiException implements Exception {
  ApiException({
    this.status,
    this.code = 'ERROR',
    required this.message,
    this.fieldErrors = const {},
  });
  final int? status; // null = gagal jaringan (tidak ada respons)
  final String code;
  final String message;
  final Map<String, String> fieldErrors;

  bool get isNetwork => status == null;
  @override
  String toString() => 'ApiException($status, $code, $message)';
}

class ApiClient {
  /// Ubah dengan: flutter run --dart-define=API_URL=http://192.168.1.5:8000/api/v1
  /// 10.0.2.2 = localhost komputer dari emulator Android.
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  ApiClient(this.tokens) {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/json'},
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, h) async {
        final t = await tokens.read();
        if (t != null) o.headers['Authorization'] = 'Bearer $t';
        h.next(o);
      },
      onError: (e, h) async {
        // Penanganan 401: hapus token lalu beri tahu AuthState.
        if (e.response?.statusCode == 401 &&
            !e.requestOptions.path.contains('/auth/login')) {
          await tokens.clear();
          onUnauthorized?.call();
        }
        h.next(e);
      },
    ));
  }

  final TokenStore tokens;
  late final Dio dio;
  void Function()? onUnauthorized;

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    try {
      final r = await dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, headers: headers),
      );
      return r.data;
    } on DioException catch (e) {
      throw _toApi(e);
    }
  }

  ApiException _toApi(DioException e) {
    final res = e.response;
    if (res == null) {
      return ApiException(message: 'Tidak dapat terhubung ke server.');
    }
    var code = 'ERROR';
    var msg = 'Terjadi kesalahan (${res.statusCode}).';
    final fe = <String, String>{};
    final d = res.data;
    if (d is Map) {
      code = d['code']?.toString() ?? code;
      msg = d['message']?.toString() ?? msg;
      final errs = d['errors'];
      if (errs is Map) {
        errs.forEach((k, v) {
          fe[k.toString()] =
              (v is List && v.isNotEmpty) ? v.first.toString() : v.toString();
        });
      }
    }
    return ApiException(
        status: res.statusCode, code: code, message: msg, fieldErrors: fe);
  }
}

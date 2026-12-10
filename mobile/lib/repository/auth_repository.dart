import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_client.dart';

class AuthRepository {
  AuthRepository(this._api, this._tokens);
  final ApiClient _api;
  final TokenStore _tokens;

  static const _idKey = 'auth_user_id';
  static const _namaKey = 'auth_user_nama';
  static const _emailKey = 'auth_user_email';

  Future<bool> hasToken() async => (await _tokens.read()) != null;

  Future<int?> userId() async =>
      (await SharedPreferences.getInstance()).getInt(_idKey);

  Future<String?> userNama() async =>
      (await SharedPreferences.getInstance()).getString(_namaKey);

  Future<String?> userEmail() async =>
      (await SharedPreferences.getInstance()).getString(_emailKey);

  Future<int> login(String email, String password) async {
    final res = await _api.request('POST', '/auth/login', body: {
      'email': email,
      'password': password,
    });
    final data = res['data'] as Map<String, dynamic>;
    await _tokens.write(data['token'] as String);
    final user = data['user'] as Map<String, dynamic>;
    final id = user['id'] as int;
    await _saveUserInfo(
      id,
      user['nama']?.toString(),
      user['email']?.toString(),
    );
    return id;
  }

  Future<int> register({
    required String nama,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await _api.request('POST', '/auth/register', body: {
      'nama': nama,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    final data = res['data'] as Map<String, dynamic>;
    await _tokens.write(data['token'] as String);
    final user = data['user'] as Map<String, dynamic>;
    final id = user['id'] as int;
    await _saveUserInfo(
      id,
      user['nama']?.toString(),
      user['email']?.toString(),
    );
    return id;
  }

  Future<void> checkSession() async {
    final res = await _api.request('GET', '/pendaftaran');
    final data = res['data'];
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map && first['peserta'] is Map) {
        final p = first['peserta'] as Map;
        final id = p['id'] as int?;
        if (id != null) {
          await _saveUserInfo(
            id,
            p['nama']?.toString(),
            p['email']?.toString(),
          );
        }
      }
    }
  }

  Future<void> logout() async {
    try {
      await _api.request('POST', '/auth/logout');
    } on ApiException {
      // tetap hapus token lokal walau offline
    }
    await clearSession();
  }

  Future<void> clearSession() async {
    await _tokens.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_idKey);
    await prefs.remove(_namaKey);
    await prefs.remove(_emailKey);
  }

  Future<void> _saveUserInfo(int id, String? nama, String? email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_idKey, id);
    if (nama != null) await prefs.setString(_namaKey, nama);
    if (email != null) await prefs.setString(_emailKey, email);
  }
}
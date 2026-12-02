import '../api/api_client.dart';

class AuthRepository {
  AuthRepository(this._api, this._tokens);
  final ApiClient _api;
  final TokenStore _tokens;

  Future<bool> hasToken() async => (await _tokens.read()) != null;
  Future<int?> userId() => _tokens.readUserId();
  Future<void> clearSession() => _tokens.clear();

  /// Mengembalikan id user yang login (dipakai untuk memisahkan "lomba saya").
  Future<int> login(String email, String password) async {
    final r = await _api.request('POST', '/auth/login',
        body: {'email': email, 'password': password});
    final data = r['data'];
    final id = data['user']['id'] as int;
    await _tokens.write(data['token'] as String);
    await _tokens.writeUserId(id);
    return id;
  }

  /// Registrasi akun baru lalu otomatis menyimpan token & userId.
  Future<int> register({
    required String nama,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final r = await _api.request('POST', '/auth/register', body: {
      'nama': nama,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    final data = r['data'];
    final id = data['user']['id'] as int;
    await _tokens.write(data['token'] as String);
    await _tokens.writeUserId(id);
    return id;
  }

  /// Backend belum punya /auth/me, jadi /kategori dipakai sebagai cek token.
  Future<void> checkSession() => _api.request('GET', '/kategori');

  Future<void> logout() async {
    try {
      await _api.request('POST', '/auth/logout');
    } catch (_) {}
    await _tokens.clear();
  }
}
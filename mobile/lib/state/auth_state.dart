import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../repository/auth_repository.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthState extends ChangeNotifier {
  AuthState(this._repo, ApiClient api, {required this.onLogout}) {
    api.onUnauthorized = _expired;
  }
  final AuthRepository _repo;
  final Future<void> Function() onLogout;

  AuthStatus status = AuthStatus.unknown;
  bool loading = false;
  String? error;
  String? notice;
  int? userId;
  String? userNama;
  String? userEmail;
  Map<String, String> fieldErrors = {};

  void clearErrors() {
    error = null;
    fieldErrors = {};
    notifyListeners();
  }

  Future<void> restore() async {
    if (!await _repo.hasToken()) {
      status = AuthStatus.loggedOut;
      notifyListeners();
      return;
    }
    userId = await _repo.userId();
    userNama = await _repo.userNama();
    userEmail = await _repo.userEmail();
    if (userId == null) {
      await _repo.clearSession();
      status = AuthStatus.loggedOut;
      notifyListeners();
      return;
    }
    try {
      await _repo.checkSession();
      userNama = await _repo.userNama();
      userEmail = await _repo.userEmail();
      status = AuthStatus.loggedIn;
    } on ApiException catch (e) {
      status = e.status == 401 ? AuthStatus.loggedOut : AuthStatus.loggedIn;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    loading = true;
    error = null;
    fieldErrors = {};
    notifyListeners();
    try {
      userId = await _repo.login(email.trim(), password);
      userNama = await _repo.userNama();
      userEmail = await _repo.userEmail();
      status = AuthStatus.loggedIn;
      notice = null;
    } on ApiException catch (e) {
      fieldErrors = e.fieldErrors;
      error = e.fieldErrors.isEmpty ? e.message : null;
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String nama,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    loading = true;
    error = null;
    fieldErrors = {};
    notifyListeners();
    var success = false;
    try {
      userId = await _repo.register(
        nama: nama.trim(),
        email: email.trim(),
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      userNama = await _repo.userNama();
      userEmail = await _repo.userEmail();
      status = AuthStatus.loggedIn;
      notice = null;
      success = true;
    } on ApiException catch (e) {
      fieldErrors = e.fieldErrors;
      error = e.fieldErrors.isEmpty ? e.message : null;
    }
    loading = false;
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    await _repo.logout();
    await onLogout();
    userId = null;
    userNama = null;
    userEmail = null;
    notice = null;
    status = AuthStatus.loggedOut;
    notifyListeners();
  }

  void _expired() {
    if (status == AuthStatus.loggedOut) return;
    status = AuthStatus.loggedOut;
    notice = 'Sesi berakhir. Silakan masuk lagi.';
    notifyListeners();
  }
}
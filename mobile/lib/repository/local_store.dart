import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  LocalStore(this._p);
  final SharedPreferences _p;

  dynamic getJson(String k) {
    final s = _p.getString(k);
    return s == null ? null : jsonDecode(s);
  }

  Future<void> setJson(String k, Object v) => _p.setString(k, jsonEncode(v));
  Future<void> clear() => _p.clear();
}

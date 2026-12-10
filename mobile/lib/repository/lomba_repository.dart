import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../api/api_client.dart';
import '../models/lomba.dart';
import '../models/notifikasi.dart';
import '../models/pendaftaran.dart';
import 'local_store.dart';

enum WriteOutcome { done, queued }

class SyncReport {
  SyncReport(this.ok, this.errors);
  final int ok;
  final List<String> errors;
}

/// Baca: cache saat offline. Tulis: antrean + Idempotency-Key saat offline.
class LombaRepository extends ChangeNotifier {
  LombaRepository(this._api, this._store);
  final ApiClient _api;
  final LocalStore _store;
  final _uuid = const Uuid();

  List<Map<String, dynamic>> _queue = [];
  Set<int> _registered = {};
  bool _syncing = false;

  int get pendingCount => _queue.length;
  bool isRegistered(int lombaId) => _registered.contains(lombaId);
  bool hasPendingDaftar(int lombaId) =>
      _queue.any((q) => q['path'] == '/lomba/$lombaId/pendaftaran');

  Future<void> loadLocal() async {
    final q = _store.getJson('queue');
    _queue = q is List
        ? q.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : [];
    final r = _store.getJson('registered');
    _registered = r is List ? r.map((e) => e as int).toSet() : {};
    notifyListeners();
  }

  Future<void> reset() async {
    await _store.clear();
    _queue = [];
    _registered = {};
    notifyListeners();
  }

  // ---------------- BACA (dengan cache) ----------------
  Future<({List<Lomba> items, bool fromCache})> list() async {
    try {
      final res = await _api.request('GET', '/lomba', query: {'per_page': 50});
      final raw = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      await _store.setJson('lomba_list', raw);
      return (items: raw.map(Lomba.fromJson).toList(), fromCache: false);
    } on ApiException catch (e) {
      final c = _store.getJson('lomba_list');
      if (!e.isNetwork || c == null) rethrow;
      return (
        items: (c as List)
            .map((x) => Lomba.fromJson(Map<String, dynamic>.from(x as Map)))
            .toList(),
        fromCache: true
      );
    }
  }

  Future<({Lomba item, bool fromCache})> detail(int id) async {
    try {
      final res = await _api.request('GET', '/lomba/$id');
      final raw = Map<String, dynamic>.from(res['data'] as Map);
      await _store.setJson('lomba_$id', raw);
      return (item: Lomba.fromJson(raw), fromCache: false);
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      dynamic c = _store.getJson('lomba_$id');
      final l = _store.getJson('lomba_list');
      if (c == null && l is List) {
        for (final x in l) {
          if ((x as Map)['id'] == id) c = x;
        }
      }
      if (c == null) rethrow;
      return (
        item: Lomba.fromJson(Map<String, dynamic>.from(c as Map)),
        fromCache: true
      );
    }
  }

  /// Pendaftaran milik saya. Sekaligus menjadi sumber kebenaran "sudah terdaftar".
  Future<({List<Pendaftaran> items, bool fromCache})> pendaftaranSaya() async {
    try {
      final res = await _api.request('GET', '/pendaftaran');
      final raw = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      await _store.setJson('pendaftaran_list', raw);
      final items = raw.map(Pendaftaran.fromJson).toList();
      _registered = items.where((p) => p.aktif).map((p) => p.lomba.id).toSet();
      await _store.setJson('registered', _registered.toList());
      notifyListeners();
      return (items: items, fromCache: false);
    } on ApiException catch (e) {
      final c = _store.getJson('pendaftaran_list');
      if (!e.isNetwork || c == null) rethrow;
      return (
        items: (c as List)
            .map((x) => Pendaftaran.fromJson(Map<String, dynamic>.from(x as Map)))
            .toList(),
        fromCache: true
      );
    }
  }

  Future<List<Kategori>> kategori() async {
    try {
      final res = await _api.request('GET', '/kategori');
      final raw = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      await _store.setJson('kategori', raw);
      return raw.map(Kategori.fromJson).toList();
    } on ApiException catch (e) {
      final c = _store.getJson('kategori');
      if (!e.isNetwork || c == null) rethrow;
      return (c as List)
          .map((x) => Kategori.fromJson(Map<String, dynamic>.from(x as Map)))
          .toList();
    }
  }

  // ---------------- TULIS (antrean offline) ----------------
  Future<WriteOutcome> buatLomba(Map<String, dynamic> body) => _write(
        '/lomba',
        body,
        'Buat lomba "${body['judul'] ?? ''}"',
      );

  Future<WriteOutcome> daftar(int lombaId, String? catatan) async {
    try {
      final o = await _write(
        '/lomba/$lombaId/pendaftaran',
        {if (catatan != null) 'catatan': catatan},
        'Daftar lomba #$lombaId',
      );
      if (o == WriteOutcome.done) await _markRegistered(lombaId);
      return o;
    } on ApiException catch (e) {
      if (e.code == 'PENDAFTARAN_GANDA') await _markRegistered(lombaId);
      rethrow;
    }
  }

  Future<WriteOutcome> _write(
      String path, Map<String, dynamic> body, String label) async {
    // Kunci dibuat SEKALI per operasi; dipakai ulang saat dikirim dari antrean.
    final item = {'key': _uuid.v4(), 'path': path, 'body': body, 'label': label};
    try {
      await _send(item);
      return WriteOutcome.done;
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      _queue.add(item);
      await _persistQueue();
      notifyListeners();
      return WriteOutcome.queued;
    }
  }

  Future<void> _send(Map<String, dynamic> item) => _api.request(
        'POST',
        item['path'] as String,
        body: item['body'],
        headers: {'Idempotency-Key': item['key'] as String},
      );

  Future<SyncReport> sync() async {
    if (_syncing || _queue.isEmpty) return SyncReport(0, []);
    _syncing = true;
    var ok = 0;
    final errors = <String>[];
    try {
      while (_queue.isNotEmpty) {
        final item = _queue.first;
        final path = item['path'] as String;
        try {
          await _send(item);
          ok++;
          await _markRegisteredFromPath(path);
        } on ApiException catch (e) {
          if (e.isNetwork || e.status == 401) break; // coba lagi nanti
          if (e.code == 'PENDAFTARAN_GANDA') {
            ok++; // sudah terdaftar = tujuan tercapai
            await _markRegisteredFromPath(path);
          } else {
            errors.add('${item['label']}: ${e.message}');
          }
        }
        _queue.removeAt(0);
        await _persistQueue();
      }
    } finally {
      _syncing = false;
      notifyListeners();
    }
    return SyncReport(ok, errors);
  }

  Future<void> _persistQueue() => _store.setJson('queue', _queue);

  Future<void> _markRegisteredFromPath(String path) async {
    final m = RegExp(r'^/lomba/(\d+)/pendaftaran$').firstMatch(path);
    if (m != null) await _markRegistered(int.parse(m.group(1)!));
  }

  Future<void> _markRegistered(int id) async {
    _registered.add(id);
    await _store.setJson('registered', _registered.toList());
    notifyListeners();
  }

  // Tambahkan method ini di dalam class LombaRepository (di bawah method daftar)
  Future<void> batalkanPendaftaran(int pendaftaranId, int lombaId) async {
    await _api.request('DELETE', '/pendaftaran/$pendaftaranId');
    _registered.remove(lombaId);
    await _store.setJson('registered', _registered.toList());
    notifyListeners();
  }

  /// Daftar peserta terdaftar pada lomba milik sendiri.
  Future<List<Pendaftaran>> pesertaLomba(int lombaId) async {
    final res = await _api.request('GET', '/lomba/$lombaId/pendaftaran');
    final raw = (res['data'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return raw.map(Pendaftaran.fromJson).toList();
  }

  /// Unggah sertifikat peserta oleh pembuat lomba.
  Future<Pendaftaran> uploadSertifikat(int pendaftaranId, XFile file) async {
    final bytes = await file.readAsBytes();
    final formData = FormData.fromMap({
      'sertifikat': MultipartFile.fromBytes(bytes, filename: file.name),
    });
    final res = await _api.request(
      'POST',
      '/pendaftaran/$pendaftaranId/sertifikat',
      body: formData,
    );
    return Pendaftaran.fromJson(Map<String, dynamic>.from(res['data'] as Map));
  }

  /// Ambil daftar notifikasi pengguna yang sedang login.
  Future<({int unreadCount, List<NotifikasiItem> items})> notifikasi() async {
    final res = await _api.request('GET', '/notifikasi');
    final data = Map<String, dynamic>.from(res['data'] as Map);
    final rawItems = (data['items'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return (
      unreadCount: (data['unread_count'] as int?) ?? 0,
      items: rawItems.map(NotifikasiItem.fromJson).toList(),
    );
  }

  Future<void> bacaNotifikasi(int notifikasiId) async {
    await _api.request('PATCH', '/notifikasi/$notifikasiId/baca');
  }

  Future<void> bacaSemuaNotifikasi() async {
    await _api.request('PATCH', '/notifikasi/baca-semua');
  }
}

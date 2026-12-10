import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../models/notifikasi.dart';
import '../repository/lomba_repository.dart';

class NotifikasiState extends ChangeNotifier {
  NotifikasiState(this._repo);

  final LombaRepository _repo;

  List<NotifikasiItem> items = [];
  int unreadCount = 0;
  bool loading = false;
  String? error;

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      notifyListeners();
    }
    try {
      final res = await _repo.notifikasi();
      items = res.items;
      unreadCount = res.unreadCount;
      error = null;
    } on ApiException catch (e) {
      if (!silent) error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> markAsRead(int id) async {
    final idx = items.indexWhere((e) => e.id == id);
    if (idx == -1 || items[idx].sudahDibaca) return;

    items = [
      for (var i = 0; i < items.length; i++)
        i == idx ? items[i].copyWith(sudahDibaca: true) : items[i],
    ];
    unreadCount = unreadCount > 0 ? unreadCount - 1 : 0;
    notifyListeners();

    try {
      await _repo.bacaNotifikasi(id);
    } on ApiException {
      // Abaikan jika gagal jaringan saat navigasi
    }
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;
    items = [for (final item in items) item.copyWith(sudahDibaca: true)];
    unreadCount = 0;
    notifyListeners();

    try {
      await _repo.bacaSemuaNotifikasi();
    } on ApiException {
      // Abaikan jika gagal jaringan
    }
  }

  void reset() {
    items = [];
    unreadCount = 0;
    loading = false;
    error = null;
    notifyListeners();
  }
}

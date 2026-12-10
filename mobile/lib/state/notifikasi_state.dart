import 'package:flutter/foundation.dart';
import '../models/notifikasi.dart';
import '../repository/lomba_repository.dart';

class NotifikasiState extends ChangeNotifier {
  NotifikasiState(this._repo);
  final LombaRepository _repo;

  List<NotifikasiItem> items = [];
  bool loading = false;

  int get unreadCount => items.where((n) => !n.dibaca).length;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      items = await _repo.notifikasiSaya();
    } catch (_) {
      // Abaikan jika offline / endpoint belum siap
    }
    loading = false;
    notifyListeners();
  }

  void clear() {
    items = [];
    notifyListeners();
  }

  Future<void> markAsRead(int id) async {
    final idx = items.indexWhere((n) => n.id == id);
    if (idx != -1 && !items[idx].dibaca) {
      final old = items[idx];
      items[idx] = NotifikasiItem(
        id: old.id,
        lombaId: old.lombaId,
        judul: old.judul,
        pesan: old.pesan,
        dibaca: true,
        createdAt: old.createdAt,
      );
      notifyListeners();
    }
    try {
      await _repo.tandaiNotifikasiDibaca(id);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;
    items = [
      for (final old in items)
        NotifikasiItem(
          id: old.id,
          lombaId: old.lombaId,
          judul: old.judul,
          pesan: old.pesan,
          dibaca: true,
          createdAt: old.createdAt,
        ),
    ];
    notifyListeners();
    try {
      await _repo.tandaiSemuaNotifikasiDibaca();
    } catch (_) {}
  }
}
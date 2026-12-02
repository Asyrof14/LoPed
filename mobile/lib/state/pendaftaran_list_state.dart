import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../models/pendaftaran.dart';
import '../models/ui_state.dart';
import '../repository/lomba_repository.dart';

class PendaftaranListState extends ChangeNotifier {
  PendaftaranListState(this._repo);
  final LombaRepository _repo;

  UiState<List<Pendaftaran>> state = const UiLoading();
  final Set<int> cancellingIds = {};

  Future<void> load({bool refresh = false}) async {
    if (!refresh || state is! UiData) {
      state = const UiLoading();
      notifyListeners();
    }
    try {
      final r = await _repo.pendaftaranSaya();
      state = r.items.isEmpty
          ? const UiEmpty()
          : UiData(r.items, fromCache: r.fromCache);
    } on ApiException catch (e) {
      if (state is! UiData) state = UiError(e.message);
    }
    notifyListeners();
  }

  /// Mengembalikan pesan untuk ditampilkan di SnackBar.
  Future<String> batalkan(Pendaftaran p) async {
    cancellingIds.add(p.id);
    notifyListeners();
    String msg;
    try {
      await _repo.batalkanPendaftaran(p.id, p.lomba.id);
      msg = 'Pendaftaran "${p.lomba.judul}" berhasil dibatalkan.';
      await load(refresh: true);
    } on ApiException catch (e) {
      msg = e.message;
    } finally {
      cancellingIds.remove(p.id);
      notifyListeners();
    }
    return msg;
  }
}
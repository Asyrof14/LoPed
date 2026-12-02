import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../models/lomba.dart';
import '../models/ui_state.dart';
import '../repository/lomba_repository.dart';

class LombaDetailState extends ChangeNotifier {
  LombaDetailState(this._repo, this.id, {this.onChanged}) {
    _hadPending = _repo.hasPendingDaftar(id);
    _repo.addListener(_onRepo);
  }
  final LombaRepository _repo;
  final int id;
  final VoidCallback? onChanged; // beri tahu tab lain setelah mendaftar

  UiState<Lomba> state = const UiLoading();
  bool submitting = false;
  String? catatanError;
  bool _hadPending = false;
  bool _disposed = false;

  // Saat antrean pendaftaran selesai disinkronkan, muat ulang detail.
  void _onRepo() {
    final p = _repo.hasPendingDaftar(id);
    if (_hadPending && !p) load(refresh: true);
    _hadPending = p;
  }

  Future<void> load({bool refresh = false}) async {
    if (!refresh || state is! UiData) {
      state = const UiLoading();
      notifyListeners();
    }
    try {
      final r = await _repo.detail(id);
      state = UiData(r.item, fromCache: r.fromCache);
    } on ApiException catch (e) {
      if (state is! UiData) state = UiError(e.message);
    }
    notifyListeners();
  }

  /// Mengembalikan pesan untuk snackbar.
  Future<String> daftar(String catatan) async {
    submitting = true;
    catatanError = null;
    notifyListeners();
    String msg;
    try {
      final c = catatan.trim();
      final o = await _repo.daftar(id, c.isEmpty ? null : c);
      if (o == WriteOutcome.done) {
        msg = 'Berhasil mendaftar.';
        await load(refresh: true);
        onChanged?.call();
      } else {
        msg = 'Sedang offline. Pendaftaran masuk antrean dan dikirim saat online.';
      }
    } on ApiException catch (e) {
      msg = e.message;
      catatanError = e.fieldErrors['catatan'];
    }
    submitting = false;
    notifyListeners();
    return msg;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_onRepo);
    super.dispose();
  }
}

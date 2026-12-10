import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../api/api_client.dart';
import '../models/pendaftaran.dart';
import '../models/ui_state.dart';
import '../repository/lomba_repository.dart';

class LombaPesertaState extends ChangeNotifier {
  LombaPesertaState(this._repo, this.lombaId);

  final LombaRepository _repo;
  final int lombaId;

  UiState<List<Pendaftaran>> state = const UiLoading();
  final Set<int> uploadingIds = {};
  bool _disposed = false;

  Future<void> load({bool refresh = false}) async {
    if (!refresh || state is! UiData) {
      state = const UiLoading();
      notifyListeners();
    }
    try {
      final items = await _repo.pesertaLomba(lombaId);
      state = items.isEmpty ? const UiEmpty() : UiData(items);
    } on ApiException catch (e) {
      if (state is! UiData) state = UiError(e.message);
    }
    notifyListeners();
  }

  Future<String> uploadSertifikat(Pendaftaran p, XFile file) async {
    uploadingIds.add(p.id);
    notifyListeners();
    String msg;
    try {
      final updated = await _repo.uploadSertifikat(p.id, file);
      if (state is UiData<List<Pendaftaran>>) {
        final list = (state as UiData<List<Pendaftaran>>).data;
        final next = list.map((e) => e.id == p.id ? updated : e).toList();
        state = UiData(next);
      }
      msg = 'Sertifikat untuk ${p.pesertaNama} berhasil diunggah.';
    } on ApiException catch (e) {
      msg = e.fieldErrors['sertifikat'] ?? e.message;
    }
    uploadingIds.remove(p.id);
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
    super.dispose();
  }
}

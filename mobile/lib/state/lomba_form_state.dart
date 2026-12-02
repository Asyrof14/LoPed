import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../models/lomba.dart';
import '../repository/lomba_repository.dart';

class LombaFormState extends ChangeNotifier {
  LombaFormState(this._repo);
  final LombaRepository _repo;

  List<Kategori> kategori = [];
  String? kategoriError;
  bool submitting = false;
  String? generalError;
  Map<String, String> fieldErrors = {}; // dari 422

  Future<void> loadKategori() async {
    try {
      kategori = await _repo.kategori();
      kategoriError = null;
    } on ApiException catch (e) {
      kategoriError = e.message;
    }
    notifyListeners();
  }

  /// null = gagal (error tampil di form). Selain itu hasil penulisan.
  Future<WriteOutcome?> submit(Map<String, dynamic> body) async {
    submitting = true;
    generalError = null;
    fieldErrors = {};
    notifyListeners();
    try {
      final o = await _repo.buatLomba(body);
      submitting = false;
      notifyListeners();
      return o;
    } on ApiException catch (e) {
      fieldErrors = e.fieldErrors; // 422 -> per field
      generalError = e.fieldErrors.isEmpty ? e.message : null; // 409/403/dll
    }
    submitting = false;
    notifyListeners();
    return null;
  }
}

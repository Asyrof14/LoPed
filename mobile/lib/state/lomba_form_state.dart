import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../api/api_client.dart';
import '../api/cloudinary_service.dart';
import '../models/lomba.dart';
import '../repository/lomba_repository.dart';

class LombaFormState extends ChangeNotifier {
  LombaFormState(this._repo, {CloudinaryService? cloudinary})
      : _cloudinary = cloudinary ?? CloudinaryService();

  final LombaRepository _repo;
  final CloudinaryService _cloudinary;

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
  Future<WriteOutcome?> submit(
    Map<String, dynamic> body, {
    List<XFile> images = const [],
  }) async {
    submitting = true;
    generalError = null;
    fieldErrors = {};
    notifyListeners();
    try {
      final imageUrls = await _cloudinary.uploadMultiple(images);
      final payload = {
        ...body,
        'gambar': imageUrls,
      };
      final o = await _repo.buatLomba(payload);
      submitting = false;
      notifyListeners();
      return o;
    } on DioException {
      generalError = 'Gagal mengunggah gambar. Pastikan koneksi internet aktif.';
    } on ApiException catch (e) {
      fieldErrors = e.fieldErrors; // 422 -> per field
      generalError = e.fieldErrors.isEmpty ? e.message : null; // 409/403/dll
    }
    submitting = false;
    notifyListeners();
    return null;
  }
}
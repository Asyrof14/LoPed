import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String _cloudName = 'wfhi0z7z';
  static const String _uploadPreset = 'loped_preset';

  final Dio _dio = Dio();

  /// Mengunggah satu file gambar dan mengembalikan secure_url dari Cloudinary.
  Future<String> uploadImage(XFile file) async {
    final bytes = await file.readAsBytes();
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: file.name),
      'upload_preset': _uploadPreset,
    });

    final response = await _dio.post(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      data: formData,
    );

    return response.data['secure_url'] as String;
  }

  /// Mengunggah banyak gambar sekaligus secara paralel.
  Future<List<String>> uploadMultiple(List<XFile> files) async {
    if (files.isEmpty) return [];
    return Future.wait(files.map(uploadImage));
  }
}
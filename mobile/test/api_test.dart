// Tes integrasi klien -> backend LoPed (butuh backend berjalan + seeder).
//
// Jalankan:
//   flutter test test_integrasi/api_test.dart
//   (opsional) API_URL=http://localhost:8000/api/v1 flutter test test_integrasi/api_test.dart
//   (opsional, setelah middleware Idempotency-Key dipasang) IDEMPOTENCY=1 ...
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final baseUrl =
    Platform.environment['API_URL'] ?? 'http://localhost:8000/api/v1';

final dio = Dio(BaseOptions(
  baseUrl: baseUrl,
  headers: {'Accept': 'application/json'},
  validateStatus: (_) => true, // kita periksa status sendiri
));

Options auth(String token, {Map<String, String>? extra}) => Options(
    headers: {'Authorization': 'Bearer $token', ...?extra});

String day(int offset) => DateTime.now()
    .add(Duration(days: offset))
    .toIso8601String()
    .substring(0, 10);

Future<String> login(String email) async {
  final r = await dio.post('/auth/login',
      data: {'email': email, 'password': 'password123'});
  expect(r.statusCode, 200, reason: 'login $email gagal: ${r.data}');
  return r.data['data']['token'] as String;
}

void main() {
  late String t1, t3, t4;
  late int kategoriId;
  int? lombaTanpaKuota, lombaKuota1;

  setUpAll(() async {
    t1 = await login('user1@lomba.test');
    t3 = await login('user3@lomba.test');
    t4 = await login('user4@lomba.test');
    final k = await dio.get('/kategori', options: auth(t1));
    kategoriId = (k.data['data'] as List).first['id'] as int;
  });

  Map<String, dynamic> lombaBody({int? kuota, String judul = 'Lomba Uji Klien'}) => {
        'judul': '$judul ${DateTime.now().microsecondsSinceEpoch}',
        'deskripsi': 'Dibuat oleh tes integrasi.',
        'kategori_id': kategoriId,
        'tanggal_buka': day(-1),
        'tanggal_tutup': day(7),
        'kuota': kuota,
        'status': 'terbit',
      };

  test('01 login sukses mengembalikan token Bearer', () async {
    final r = await dio.post('/auth/login',
        data: {'email': 'user1@lomba.test', 'password': 'password123'});
    expect(r.statusCode, 200);
    expect(r.data['data']['token_type'], 'Bearer');
    expect((r.data['data']['token'] as String).isNotEmpty, isTrue);
  });

  test('02 login kata sandi salah -> 401 UNAUTHENTICATED', () async {
    final r = await dio.post('/auth/login',
        data: {'email': 'user1@lomba.test', 'password': 'salah-total'});
    expect(r.statusCode, 401);
    expect(r.data['code'], 'UNAUTHENTICATED');
  });

  test('03 login tanpa email -> 422 dengan errors.email', () async {
    final r = await dio.post('/auth/login', data: {'password': 'x'});
    expect(r.statusCode, 422);
    expect(r.data['errors']['email'], isNotEmpty);
  });

  test('04 GET /lomba tanpa token -> 401', () async {
    final r = await dio.get('/lomba');
    expect(r.statusCode, 401);
  });

  test('05 GET /lomba dengan token -> 200 + daftar', () async {
    final r = await dio.get('/lomba', options: auth(t1));
    expect(r.statusCode, 200);
    expect(r.data['data'], isA<List>());
    expect((r.data['data'] as List), isNotEmpty);
  });

  test('06 GET /lomba/999999 -> 404 NOT_FOUND', () async {
    final r = await dio.get('/lomba/999999', options: auth(t1));
    expect(r.statusCode, 404);
    expect(r.data['code'], 'NOT_FOUND');
  });

  test('07 POST /lomba valid -> 201 dan bisa dibaca lewat detail', () async {
    final r = await dio.post('/lomba', data: lombaBody(), options: auth(t1));
    expect(r.statusCode, 201, reason: '${r.data}');
    lombaTanpaKuota = r.data['data']['id'] as int;
    final d = await dio.get('/lomba/$lombaTanpaKuota', options: auth(t1));
    expect(d.statusCode, 200);
    expect(d.data['data']['id'], lombaTanpaKuota);
  });

  test('08 POST /lomba tanggal_tutup < tanggal_buka -> 422 errors.tanggal_tutup',
      () async {
    final body = lombaBody()
      ..['tanggal_buka'] = day(5)
      ..['tanggal_tutup'] = day(1);
    final r = await dio.post('/lomba', data: body, options: auth(t1));
    expect(r.statusCode, 422);
    expect(r.data['code'], 'VALIDATION_ERROR');
    expect(r.data['errors']['tanggal_tutup'], isNotEmpty);
  });

  test('09 daftar lalu daftar lagi -> 201 lalu 409 PENDAFTARAN_GANDA', () async {
    final a = await dio.post('/lomba/$lombaTanpaKuota/pendaftaran',
        data: {'catatan': 'tes'}, options: auth(t3));
    expect(a.statusCode, 201, reason: '${a.data}');
    final b = await dio.post('/lomba/$lombaTanpaKuota/pendaftaran',
        data: {}, options: auth(t3));
    expect(b.statusCode, 409);
    expect(b.data['code'], 'PENDAFTARAN_GANDA');
  });

  test('10 kuota 1 penuh -> pendaftar kedua 409 KUOTA_PENUH', () async {
    final c = await dio.post('/lomba',
        data: lombaBody(kuota: 1, judul: 'Lomba Kuota Satu'),
        options: auth(t1));
    expect(c.statusCode, 201, reason: '${c.data}');
    lombaKuota1 = c.data['data']['id'] as int;

    final a = await dio.post('/lomba/$lombaKuota1/pendaftaran',
        data: {}, options: auth(t3));
    expect(a.statusCode, 201);
    final b = await dio.post('/lomba/$lombaKuota1/pendaftaran',
        data: {}, options: auth(t4));
    expect(b.statusCode, 409);
    expect(b.data['code'], 'KUOTA_PENUH');
  });

  test('11 pendaftaran lomba yang tidak ada -> 404', () async {
    final r = await dio.post('/lomba/999999/pendaftaran',
        data: {}, options: auth(t3));
    expect(r.statusCode, 404);
  });

  test('13 GET /pendaftaran memuat lomba yang saya daftari', () async {
    final r = await dio.get('/pendaftaran', options: auth(t3));
    expect(r.statusCode, 200);
    final ids = (r.data['data'] as List).map((p) => p['lomba']['id']).toList();
    expect(ids, contains(lombaTanpaKuota));
    expect((r.data['data'] as List).first['status'], isNotEmpty);
  });

  test('14 lomba hasil posting memuat pemosting.id milik saya', () async {
    final r = await dio.get('/lomba/$lombaTanpaKuota', options: auth(t1));
    expect(r.statusCode, 200);
    expect(r.data['data']['pemosting']['id'], isA<int>());
  });

  test('15 penyelenggara daftar ke lomba sendiri -> 409 PENDAFTARAN_SENDIRI',
      () async {
    final r = await dio.post('/lomba/$lombaTanpaKuota/pendaftaran',
        data: {}, options: auth(t1));
    expect(r.statusCode, 409);
    expect(r.data['code'], 'PENDAFTARAN_SENDIRI');
  },
      skip: Platform.environment['SELF_REG_PATCH'] == '1'
          ? false
          : 'butuh patch backend_larang_daftar_sendiri.patch (set SELF_REG_PATCH=1)');

  test('12 Idempotency-Key sama -> hanya satu lomba terbuat', () async {
    final key = 'tes-${DateTime.now().microsecondsSinceEpoch}';
    final body = lombaBody(judul: 'Lomba Idempoten');
    final a = await dio.post('/lomba',
        data: body, options: auth(t1, extra: {'Idempotency-Key': key}));
    final b = await dio.post('/lomba',
        data: body, options: auth(t1, extra: {'Idempotency-Key': key}));
    expect(a.statusCode, 201);
    expect(b.data['data']['id'], a.data['data']['id']);
  },
      skip: Platform.environment['IDEMPOTENCY'] == '1'
          ? false
          : 'butuh middleware Idempotency-Key di backend (set IDEMPOTENCY=1)');
}

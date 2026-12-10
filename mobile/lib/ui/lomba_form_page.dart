import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../repository/lomba_repository.dart';
import '../state/lomba_form_state.dart';

class LombaFormPage extends StatelessWidget {
  const LombaFormPage({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) => LombaFormState(c.read<LombaRepository>())..loadKategori(),
        child: const _FormBody(),
      );
}

class _FormBody extends StatefulWidget {
  const _FormBody();
  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  final _buka = TextEditingController();
  final _tutup = TextEditingController();
  final _kuota = TextEditingController();
  final _picker = ImagePicker();

  int? _kategoriId;
  final List<XFile> _selectedImages = [];
  final List<Uint8List> _imagePreviews = [];

  @override
  void dispose() {
    for (final c in [_judul, _deskripsi, _buka, _tutup, _kuota]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty) return;

    final sisaSlot = 5 - _selectedImages.length;
    final diambil = picked.take(sisaSlot).toList();
    final bytesList = await Future.wait(diambil.map((f) => f.readAsBytes()));

    setState(() {
      _selectedImages.addAll(diambil);
      _imagePreviews.addAll(bytesList);
    });
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      _imagePreviews.removeAt(index);
    });
  }

  Future<void> _pickDateTime(TextEditingController c) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d == null || !mounted) return;

    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return;

    final dt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');

    c.text = '$yyyy-$mm-$dd $hh:$min';
  }

  Future<void> _submit() async {
    final form = context.read<LombaFormState>();
    final kuotaText = _kuota.text.trim();
    final outcome = await form.submit(
      {
        'judul': _judul.text,
        'deskripsi': _deskripsi.text,
        'kategori_id': _kategoriId,
        'tanggal_buka': _buka.text,
        'tanggal_tutup': _tutup.text,
        'kuota': kuotaText.isEmpty ? null : (int.tryParse(kuotaText) ?? kuotaText),
        'status': 'terbit',
      },
      images: _selectedImages,
    );
    if (outcome == null || !mounted) return;
    Navigator.pop(
      context,
      outcome == WriteOutcome.done
          ? 'Lomba berhasil dibuat.'
          : 'Sedang offline. Lomba masuk antrean dan dikirim saat online.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<LombaFormState>();
    final e = f.fieldErrors;

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Lomba')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _judul,
            decoration: InputDecoration(labelText: 'Judul', errorText: e['judul']),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _deskripsi,
            maxLines: 3,
            decoration:
                InputDecoration(labelText: 'Deskripsi', errorText: e['deskripsi']),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _kategoriId,
            items: [
              for (final k in f.kategori)
                DropdownMenuItem(value: k.id, child: Text(k.nama)),
            ],
            onChanged: (v) => setState(() => _kategoriId = v),
            decoration: InputDecoration(
              labelText: 'Kategori',
              errorText: e['kategori_id'] ?? f.kategoriError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _buka,
            readOnly: true,
            onTap: () => _pickDateTime(_buka),
            decoration: InputDecoration(
                labelText: 'Tanggal buka', errorText: e['tanggal_buka']),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tutup,
            readOnly: true,
            onTap: () => _pickDateTime(_tutup),
            decoration: InputDecoration(
                labelText: 'Tanggal tutup', errorText: e['tanggal_tutup']),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _kuota,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
                labelText: 'Kuota (kosongkan = tanpa batas)',
                errorText: e['kuota']),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: (f.submitting || _selectedImages.length >= 5)
                    ? null
                    : _pickImages,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text('Tambah Poster (${_selectedImages.length}/5)'),
              ),
            ],
          ),
          if (e['gambar'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(e['gambar']!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.error, fontSize: 12)),
            ),
          if (_imagePreviews.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _imagePreviews.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        _imagePreviews[i],
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: f.submitting ? null : () => _removeImage(i),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(4),
                          child: const Icon(Icons.close,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (f.generalError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(f.generalError!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: f.submitting ? null : _submit,
            child: f.submitting
                ? const SizedBox(
                    height: 18, width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Simpan lomba'),
          ),
        ],
      ),
    );
  }
}
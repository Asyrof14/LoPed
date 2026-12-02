import 'package:flutter/material.dart';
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
  int? _kategoriId;

  @override
  void dispose() {
    for (final c in [_judul, _deskripsi, _buka, _tutup, _kuota]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController c) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d != null) c.text = d.toIso8601String().substring(0, 10);
  }

  Future<void> _submit() async {
    final form = context.read<LombaFormState>();
    final kuotaText = _kuota.text.trim();
    final outcome = await form.submit({
      'judul': _judul.text,
      'deskripsi': _deskripsi.text,
      'kategori_id': _kategoriId,
      'tanggal_buka': _buka.text,
      'tanggal_tutup': _tutup.text,
      'kuota': kuotaText.isEmpty ? null : (int.tryParse(kuotaText) ?? kuotaText),
      'status': 'terbit',
    });
    if (outcome == null || !mounted) return; // galat tampil di field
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
            onTap: () => _pickDate(_buka),
            decoration: InputDecoration(
                labelText: 'Tanggal buka', errorText: e['tanggal_buka']),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tutup,
            readOnly: true,
            onTap: () => _pickDate(_tutup),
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

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/pendaftaran.dart';
import '../models/ui_state.dart';
import '../repository/lomba_repository.dart';
import '../state/lomba_peserta_state.dart';
import '../state/sync_state.dart';

class LombaPesertaSection extends StatelessWidget {
  const LombaPesertaSection({super.key, required this.lombaId});
  final int lombaId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LombaPesertaState(c.read<LombaRepository>(), lombaId)..load(),
      child: const _PesertaSectionBody(),
    );
  }
}

class _PesertaSectionBody extends StatelessWidget {
  const _PesertaSectionBody();

  Future<void> _pickAndUpload(
    BuildContext context,
    LombaPesertaState st,
    Pendaftaran p,
  ) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null || !context.mounted) return;
    final msg = await st.uploadSertifikat(p, file);
    showSnack(msg);
  }

  void _previewSertifikat(BuildContext context, Pendaftaran p) {
    final url = p.sertifikatUrl;
    if (url == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sertifikat — ${p.pesertaNama}'),
        content: SizedBox(
          width: 420,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText('Berkas sertifikat:\n$url'),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<LombaPesertaState>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Participant',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Muat ulang peserta',
              icon: const Icon(Icons.refresh, size: 20),
              onPressed: () => st.load(refresh: true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        switch (st.state) {
          UiLoading() => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          UiError(:final message) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(message, style: const TextStyle(color: Colors.red)),
                  ),
                  TextButton(
                    onPressed: () => st.load(refresh: true),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          UiEmpty() => Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('Belum ada peserta yang mendaftar lomba ini.'),
            ),
          UiData(:final data) => Column(
              children: [
                for (final p in data) _buildParticipantCard(context, st, p),
              ],
            ),
        },
      ],
    );
  }

  Widget _buildParticipantCard(
    BuildContext context,
    LombaPesertaState st,
    Pendaftaran p,
  ) {
    final uploading = st.uploadingIds.contains(p.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade400, width: 1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.grey.shade300,
            child: Icon(Icons.person, size: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.pesertaNama,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (p.sertifikatUrl != null) ...[
                  const SizedBox(height: 3),
                  InkWell(
                    onTap: () => _previewSertifikat(context, p),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_outlined,
                            size: 14, color: Colors.teal.shade700),
                        const SizedBox(width: 4),
                        Text(
                          'Sertifikat terunggah (Lihat)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.teal.shade700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Certificate:',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: uploading ? null : () => _pickAndUpload(context, st, p),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: BorderSide(color: Colors.grey.shade400),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: uploading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_outlined, size: 16),
            label: Text(
              p.sertifikatUrl == null ? 'Upload' : 'Ganti',
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

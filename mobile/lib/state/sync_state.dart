import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../repository/lomba_repository.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

void showSnack(String msg) => messengerKey.currentState
  ?..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(msg)));

/// Sinkronisasi antrean tulis saat koneksi kembali atau dipicu manual.
class SyncState extends ChangeNotifier {
  SyncState(this._repo) {
    _repo.addListener(notifyListeners);
    _sub = Connectivity().onConnectivityChanged.listen((r) {
      if (!r.contains(ConnectivityResult.none)) syncNow();
    });
  }
  final LombaRepository _repo;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  Future<void> Function()? onSynced;
  bool syncing = false;
  int get pending => _repo.pendingCount;

  Future<void> syncNow() async {
    if (syncing || _repo.pendingCount == 0) return;
    syncing = true;
    notifyListeners();
    final r = await _repo.sync();
    syncing = false;
    notifyListeners();
    if (r.ok > 0) showSnack('${r.ok} operasi berhasil disinkronkan.');
    for (final e in r.errors) {
      showSnack('Gagal sinkron: $e');
    }
    if (r.ok > 0 || r.errors.isNotEmpty) await onSynced?.call();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _repo.removeListener(notifyListeners);
    super.dispose();
  }
}

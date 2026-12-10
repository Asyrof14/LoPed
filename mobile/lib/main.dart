import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api/api_client.dart';
import 'repository/auth_repository.dart';
import 'repository/local_store.dart';
import 'repository/lomba_repository.dart';
import 'state/auth_state.dart';
import 'state/lomba_list_state.dart';
import 'state/notifikasi_state.dart';
import 'state/pendaftaran_list_state.dart';
import 'state/sync_state.dart';
import 'ui/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient(TokenStore());
  final lombaRepo = LombaRepository(api, LocalStore(prefs));
  await lombaRepo.loadLocal();

  final auth = AuthState(AuthRepository(api, api.tokens),
      api, onLogout: lombaRepo.reset)
    ..restore();
  final list = LombaListState(lombaRepo);
  final pend = PendaftaranListState(lombaRepo);
  final notif = NotifikasiState(lombaRepo);
  final sync = SyncState(lombaRepo)
    ..onSynced = () async {
      await list.load(refresh: true);
      await pend.load(refresh: true);
    };

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: lombaRepo),
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: list),
      ChangeNotifierProvider.value(value: pend),
      ChangeNotifierProvider.value(value: notif),
      ChangeNotifierProvider.value(value: sync),
    ],
    child: const LoPedApp(),
  ));
}

class LoPedApp extends StatelessWidget {
  const LoPedApp({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthState>().status;
    return MaterialApp(
      title: 'LoPed',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorSchemeSeed: const Color(0xFFF5A623),
        useMaterial3: true,
      ),
      home: status == AuthStatus.unknown
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : const HomeShell(),
    );
  }
}
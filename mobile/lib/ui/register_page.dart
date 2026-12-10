import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/lomba_list_state.dart';
import '../state/notifikasi_state.dart';
import '../state/pendaftaran_list_state.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _konfirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_nama, _email, _pass, _konfirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final a = context.read<AuthState>();
    final ok = await a.register(
      nama: _nama.text.trim(),
      email: _email.text.trim(),
      password: _pass.text,
      passwordConfirmation: _konfirm.text,
    );
    if (!mounted) return;

    if (ok && a.status == AuthStatus.loggedIn) {
      context.read<LombaListState>().load(refresh: true);
      context.read<PendaftaranListState>().load(refresh: true);
      context.read<NotifikasiState>().load();
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    }
  }

  InputDecoration _pillDecoration(String hint, {String? errorText}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
      errorText: errorText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.black45, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.black, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.red, width: 1.4),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 14, bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AuthState>();
    const accent = Color(0xFFE89B2D);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 20, color: Colors.black87),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 4, 26, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Sign Up',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Buat akun baru untuk mengikuti dan membuat lomba di LoPed',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 26),

                        _fieldLabel('Name'),
                        TextField(
                          controller: _nama,
                          decoration: _pillDecoration(
                            'Nama Lengkap',
                            errorText: a.fieldErrors['nama'],
                          ),
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Email'),
                        TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _pillDecoration(
                            'nama@email.com',
                            errorText: a.fieldErrors['email'],
                          ),
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Password'),
                        TextField(
                          controller: _pass,
                          obscureText: true,
                          decoration: _pillDecoration(
                            'Minimal 8 karakter',
                            errorText: a.fieldErrors['password'],
                          ),
                        ),
                        const SizedBox(height: 16),

                        _fieldLabel('Confirm Password'),
                        TextField(
                          controller: _konfirm,
                          obscureText: true,
                          onSubmitted: (_) =>
                              a.loading ? null : _handleRegister(),
                          decoration: _pillDecoration(
                            'Ulangi password',
                            errorText: a.fieldErrors['password_confirmation'],
                          ),
                        ),

                        if (a.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Text(
                              a.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 13),
                            ),
                          ),

                        const SizedBox(height: 26),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: a.loading ? null : _handleRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: a.loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.black87))
                                : const Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Sudah punya akun? ',
                              style: TextStyle(
                                  fontSize: 13.5, color: Colors.black54),
                            ),
                            GestureDetector(
                              onTap: a.loading
                                  ? null
                                  : () {
                                      a.clearErrors();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => const LoginPage()),
                                      );
                                    },
                              child: const Text(
                                'Sign In',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                  decoration: TextDecoration.underline,
                                  decorationColor: accent,
                                  decorationThickness: 2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
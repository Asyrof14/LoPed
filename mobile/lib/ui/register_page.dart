import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _passConfirm = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _pass.dispose();
    _passConfirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthState>();
    final ok = await auth.register(
      nama: _nama.text,
      email: _email.text,
      password: _pass.text,
      passwordConfirmation: _passConfirm.text,
    );
    if (ok && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AuthState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun LoPed')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nama lengkap',
              errorText: a.fieldErrors['nama'],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              errorText: a.fieldErrors['email'],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            obscureText: _obscurePass,
            decoration: InputDecoration(
              labelText: 'Kata sandi',
              errorText: a.fieldErrors['password'],
              suffixIcon: IconButton(
                icon: Icon(
                    _obscurePass ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscurePass = !_obscurePass),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passConfirm,
            obscureText: _obscureConfirm,
            decoration: InputDecoration(
              labelText: 'Konfirmasi kata sandi',
              errorText: a.fieldErrors['password_confirmation'],
              suffixIcon: IconButton(
                icon: Icon(
                    _obscureConfirm ? Icons.visibility_off : Icons.visibility),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
          if (a.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(a.error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: a.loading ? null : _submit,
            child: a.loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Daftar'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: a.loading
                ? null
                : () {
                    a.clearErrors();
                    Navigator.pop(context);
                  },
            child: const Text('Sudah punya akun? Masuk'),
          ),
        ],
      ),
    );
  }
}
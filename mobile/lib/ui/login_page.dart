import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController(text: 'user1@lomba.test');
  final _pass = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AuthState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk ke LoPed')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (a.notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(a.notice!, style: const TextStyle(color: Colors.orange)),
            ),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
                labelText: 'Email', errorText: a.fieldErrors['email']),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            obscureText: true,
            decoration: InputDecoration(
                labelText: 'Kata sandi', errorText: a.fieldErrors['password']),
          ),
          if (a.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(a.error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: a.loading ? null : () => a.login(_email.text, _pass.text),
            child: a.loading
                ? const SizedBox(
                    height: 18, width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Masuk'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: a.loading
                ? null
                : () {
                    a.clearErrors();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    );
                  },
            child: const Text('Belum punya akun? Daftar'),
          ),
        ],
      ),
    );
  }
}
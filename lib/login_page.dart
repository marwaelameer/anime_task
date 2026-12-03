import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _message;
  bool _busy = false;

  Future<void> _submit({required bool signup}) async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() { _busy = true; _message = null; });
    final username = _username.text.trim();
    final password = _password.text;
    if (signup) {
      final result = await AuthService.instance.signUp(username, password);
      if (!mounted) return;
      setState(() { _busy = false; _message = result; });
      if (result == 'Account created') context.go('/home');
    } else {
      final ok = await AuthService.instance.login(username, password);
      if (!mounted) return;
      setState(() { _busy = false; _message = ok ? null : 'Wrong username or password'; });
      if (ok) context.go('/home');
    }
  }

  @override
  void dispose() { _username.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MyAnime Login')),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Form(
      key: _formKey,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.movie, size: 72),
        TextFormField(controller: _username, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()), validator: (value) => value == null || value.trim().isEmpty ? 'Username cannot be empty' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()), validator: (value) => value == null || value.length < 6 ? 'Password must be at least 6 characters' : null),
        if (_message != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_message!, style: TextStyle(color: _message == 'Account created' ? Colors.green : Theme.of(context).colorScheme.error))),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: FilledButton(onPressed: _busy ? null : () => _submit(signup: false), child: const Text('Log in'))),
          const SizedBox(width: 12),
          Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _submit(signup: true), child: const Text('Sign up'))),
        ]),
        if (_busy) const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
      ]),
    )))),
  );
}

import 'package:material_ui/material_ui.dart';

import 'session_view_model.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.session});
  final SessionViewModel session;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(Future<void> Function(String, String) action) {
    if (_form.currentState!.validate()) action(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return Scaffold(
      appBar: AppBar(title: const Text('Diário de Plantas')),
      body: ListenableBuilder(
        listenable: session,
        builder: (context, _) => Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.local_florist, size: 72, color: Colors.green),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-mail'),
                validator: (v) =>
                    (v ?? '').contains('@') ? null : 'Informe um e-mail válido',
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('password'),
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Senha'),
                validator: (v) =>
                    (v ?? '').length >= 6 ? null : 'Mínimo de 6 caracteres',
              ),
              if (session.error case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('signIn'),
                onPressed: session.busy ? null : () => _submit(session.signIn),
                child: Text(session.busy ? 'Aguarde...' : 'Entrar'),
              ),
              TextButton(
                key: const Key('register'),
                onPressed: session.busy
                    ? null
                    : () => _submit(session.register),
                child: const Text('Criar conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

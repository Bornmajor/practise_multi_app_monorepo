import 'package:auth/auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// SHARED by all three apps. It never knows WHICH app it runs in:
/// - the shell passes an [AuthRepository] already set up for its role,
/// - the shell decides what happens [onSignedIn].
///
/// This feature has no data/ or domain/ code of its own – sign-in logic lives
/// in the shared `auth` package. Empty layers are fine.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.auth,
    required this.onSignedIn,
    this.initialEmail = '',
    this.initialPassword = '',
  });

  final AuthRepository auth;
  final VoidCallback onSignedIn;

  /// Dev convenience: the shell may pre-fill a practice account.
  final String initialEmail;
  final String initialPassword;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final _email = TextEditingController(text: widget.initialEmail);
  late final _password = TextEditingController(text: widget.initialPassword);
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.auth.signIn(_email.text, _password.text);
    if (!mounted) return;
    switch (result) {
      case Success():
        widget.onSignedIn();
      case Failure(:final message):
        setState(() {
          _loading = false;
          _error = message;
        });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sign in')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Icon(Icons.lock_outline, size: 64, color: context.appColors.primary),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${widget.auth.appRole.name[0].toUpperCase()}'
          '${widget.auth.appRole.name.substring(1)} account',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _submit(),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.appColors.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else
          AppPrimaryButton(label: 'Sign in', onPressed: _submit),
      ],
    ),
  );
}

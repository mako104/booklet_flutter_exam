import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validators.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().signIn(_email.text, _password.text);
    }
  }

  Future<void> _forgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => ResetPasswordDialog(initialEmail: _email.text),
    );
    if (email != null && mounted) context.read<AuthCubit>().resetPassword(email);
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: AuthMessageListener(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AuthLogo(),
                    const SizedBox(height: 16),
                    Text(context.tr('login_title'), style: tt.headlineMedium),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: context.tr('email'),
                        hintText: 'example@mail.com',
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      validator: (v) => translateError(context, Validators.email(v)),
                    ),
                    const SizedBox(height: 12),
                    PasswordField(
                      controller: _password,
                      label: context.tr('password'),
                      validator: (v) => translateError(context, Validators.password(v)),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 24),
                    BlocBuilder<AuthCubit, AuthState>(
                      buildWhen: (a, b) => a.busy != b.busy,
                      builder: (context, state) => SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: state.busy ? null : _submit,
                          child: state.busy
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(context.tr('login_button')),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const RegisterScreen())),
                      child: Text(context.tr('create_account')),
                    ),
                    TextButton(onPressed: _forgotPassword, child: Text(context.tr('forgot_password'))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

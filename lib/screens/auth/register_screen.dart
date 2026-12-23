import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validators.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _nickname = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _nickname.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().register(_email.text, _password.text, _nickname.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return BlocListener<AuthCubit, AuthState>(
      // После успешной регистрации AuthGate показывает главный экран: закрываем форму.
      listenWhen: (a, b) => a.status != b.status && b.status == AuthStatus.authenticated,
      listener: (context, state) => Navigator.of(context).popUntil((r) => r.isFirst),
      child: Scaffold(
        appBar: AppBar(title: Text(context.tr('register_title'))),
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
                      Text(context.tr('register_title'), style: tt.headlineMedium),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nickname,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: context.tr('nickname'),
                          hintText: context.tr('nickname_hint'),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (v) => translateError(context, Validators.required(v)),
                      ),
                      const SizedBox(height: 12),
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
                      ),
                      const SizedBox(height: 12),
                      PasswordField(
                        controller: _confirm,
                        label: context.tr('confirm_password'),
                        validator: (v) =>
                            translateError(context, Validators.confirmPassword(v, _password.text)),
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
                                : Text(context.tr('register_button')),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(context.tr('have_account')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

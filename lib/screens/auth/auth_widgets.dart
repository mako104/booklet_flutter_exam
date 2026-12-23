import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validators.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/state_views.dart';

/// Переводит ключ ошибки валидатора (или null) в локализованный текст.
String? translateError(BuildContext context, String? key) {
  if (key == null) return null;
  return context.tr(key, args: {'min': '0'});
}

class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset('assets/images/bookleticon.png', width: 96, height: 96, fit: BoxFit.cover),
      );
}

/// Поле пароля с кнопкой «показать/скрыть».
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _obscure,
        validator: widget.validator,
        onFieldSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      );
}

/// Показывает ошибки и информационные сообщения AuthCubit в SnackBar.
class AuthMessageListener extends StatelessWidget {
  const AuthMessageListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<AuthCubit, AuthState>(
        listenWhen: (a, b) => b.errorKey != null || b.infoKey != null,
        listener: (context, state) {
          if (state.errorKey != null) showSnack(context, state.errorKey!, error: true);
          if (state.infoKey != null) showSnack(context, state.infoKey!);
        },
        child: child,
      );
}

/// Диалог восстановления пароля: возвращает введённый email.
class ResetPasswordDialog extends StatefulWidget {
  const ResetPasswordDialog({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(context.tr('reset_title')),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('reset_hint')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: context.tr('email'), hintText: 'example@mail.com'),
                validator: (v) => translateError(context, Validators.email(v)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('cancel'))),
          TextButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) Navigator.of(context).pop(_email.text.trim());
            },
            child: Text(context.tr('send')),
          ),
        ],
      );
}

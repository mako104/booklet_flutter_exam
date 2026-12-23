import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../auth/login_screen.dart';
import 'home_shell.dart';

/// Корневой экран: по состоянию сессии Firebase показывает вход или главный экран.
/// Сессия сохраняется SDK, поэтому после перезапуска пользователь остаётся авторизованным.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) => switch (state.status) {
        AuthStatus.unknown => const _Splash(),
        AuthStatus.authenticated => const HomeShell(),
        AuthStatus.unauthenticated => const LoginScreen(),
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset('assets/images/bookleticon.png', width: 96, height: 96),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      );
}

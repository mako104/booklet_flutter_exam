import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_theme.dart';
import 'cubit/auth/auth_cubit.dart';
import 'cubit/auth/auth_state.dart';
import 'cubit/catalog/catalog_cubit.dart';
import 'cubit/goals/goals_cubit.dart';
import 'cubit/library/library_cubit.dart';
import 'cubit/nav/nav_cubit.dart';
import 'cubit/profile/profile_cubit.dart';
import 'cubit/settings/settings_cubit.dart';
import 'l10n/app_localizations.dart';
import 'repositories/books_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/goals_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/home/auth_gate.dart';
import 'services/api/dio_client.dart';
import 'services/api/open_library_api.dart';
import 'services/auth_service.dart';
import 'services/messaging_service.dart';
import 'services/preferences_service.dart';

/// Корень зависимостей приложения (ручное внедрение: сервисы -> репозитории -> Cubit-ы).
class AppDependencies {
  AppDependencies(SharedPreferences sharedPreferences) {
    final prefs = PreferencesService(sharedPreferences);
    final users = FirestoreUserRepository();
    final books = FirestoreBooksRepository();
    final goals = FirestoreGoalsRepository();
    final catalog = ApiCatalogRepository(OpenLibraryApi(createDio()));

    settings = SettingsCubit(prefs);
    auth = AuthCubit(FirebaseAuthService(FirebaseAuth.instance), users);
    nav = NavCubit();
    library = LibraryCubit(books, prefs);
    this.goals = GoalsCubit(goals, books);
    profile = ProfileCubit(users);
    this.catalog = CatalogCubit(catalog);
    messaging = MessagingService(users: users, messengerKey: messengerKey, navigatorKey: navigatorKey, nav: nav);
  }

  final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  late final SettingsCubit settings;
  late final AuthCubit auth;
  late final NavCubit nav;
  late final LibraryCubit library;
  late final GoalsCubit goals;
  late final ProfileCubit profile;
  late final CatalogCubit catalog;
  late final MessagingService messaging;
}

class BookletApp extends StatefulWidget {
  const BookletApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<BookletApp> createState() => _BookletAppState();
}

class _BookletAppState extends State<BookletApp> {
  AppDependencies get deps => widget.deps;

  @override
  void initState() {
    super.initState();
    // Сессия Firebase могла определиться ещё до построения дерева виджетов:
    // BlocListener такое состояние не увидит, поэтому применяем текущее вручную.
    _applyAuth(deps.auth.state);
  }

  void _applyAuth(AuthState state) {
    final user = state.user;
    if (state.status == AuthStatus.authenticated && user != null) {
      deps.library.bind(user.uid);
      deps.goals.bind(user.uid);
      deps.profile.bind(user.uid, user.email);
      deps.messaging.start(user.uid);
    } else if (state.status == AuthStatus.unauthenticated) {
      deps.library.unbind();
      deps.goals.unbind();
      deps.profile.unbind();
      deps.messaging.stop();
      deps.nav.select(0);
      deps.catalog.search('');
      deps.navigatorKey.currentState?.popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<MessagingService>.value(
      value: deps.messaging,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: deps.settings),
          BlocProvider<AuthCubit>.value(value: deps.auth),
          BlocProvider<NavCubit>.value(value: deps.nav),
          BlocProvider<LibraryCubit>.value(value: deps.library),
          BlocProvider<GoalsCubit>.value(value: deps.goals),
          BlocProvider<ProfileCubit>.value(value: deps.profile),
          BlocProvider<CatalogCubit>.value(value: deps.catalog),
        ],
        child: BlocListener<AuthCubit, AuthState>(
          // Привязка данных к пользователю: вход -> подписка на Firestore и FCM, выход -> отписка.
          listenWhen: (a, b) => a.status != b.status || a.user?.uid != b.user?.uid,
          listener: (context, state) => _applyAuth(state),
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) => MaterialApp(
              title: 'Booklet',
              debugShowCheckedModeBanner: false,
              navigatorKey: deps.navigatorKey,
              scaffoldMessengerKey: deps.messengerKey,
              theme: buildTheme(dark: false),
              darkTheme: buildTheme(dark: true),
              themeMode: settings.isDark ? ThemeMode.dark : ThemeMode.light,
              locale: settings.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const AuthGate(),
            ),
          ),
        ),
      ),
    );
  }
}

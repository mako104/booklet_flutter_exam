import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../cubit/nav/nav_cubit.dart';
import '../firebase_options.dart';
import '../l10n/app_localizations.dart';
import '../repositories/user_repository.dart';

/// Обработчик push-уведомлений в фоне/при закрытом приложении (отдельный isolate).
/// Системное уведомление показывает сама ОС (notification-сообщения FCM).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('FCM (background): ${message.messageId} ${message.notification?.title}');
}

/// Firebase Cloud Messaging: разрешение, токен, foreground / background / реакция на нажатие.
class MessagingService {
  MessagingService({
    required this.users,
    required this.messengerKey,
    required this.navigatorKey,
    required this.nav,
  });

  final UserRepository users;
  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final GlobalKey<NavigatorState> navigatorKey;
  final NavCubit nav;

  /// Текущий FCM-токен устройства (показывается в профиле для тестовой отправки).
  final ValueNotifier<String?> token = ValueNotifier<String?>(null);
  final ValueNotifier<bool> permissionGranted = ValueNotifier<bool>(false);

  String? _uid;
  bool _listening = false;
  bool _initialHandled = false;
  Timer? _bannerTimer;
  final List<StreamSubscription<dynamic>> _subs = [];

  /// Вызывается после входа пользователя.
  Future<void> start(String uid) async {
    _uid = uid;
    final fm = FirebaseMessaging.instance;
    try {
      final settings = await fm.requestPermission();
      permissionGranted.value = settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      final t = await fm.getToken();
      if (t != null) await _onToken(t);
    } catch (e) {
      debugPrint('FCM start error: $e');
    }
    if (!_listening) {
      _listening = true;
      _subs.add(fm.onTokenRefresh.listen(_onToken));
      _subs.add(FirebaseMessaging.onMessage.listen(_showForegroundBanner));
      _subs.add(FirebaseMessaging.onMessageOpenedApp.listen(_handleTap));
    }
    if (!_initialHandled) {
      _initialHandled = true;
      try {
        final initial = await fm.getInitialMessage();
        if (initial != null) {
          Future<void>.delayed(const Duration(milliseconds: 700), () => _handleTap(initial));
        }
      } catch (e) {
        debugPrint('FCM initial message error: $e');
      }
    }
  }

  /// Вызывается при выходе из аккаунта.
  void stop() {
    _uid = null;
    token.value = null;
    _bannerTimer?.cancel();
    messengerKey.currentState?.clearMaterialBanners();
  }

  Future<void> _onToken(String t) async {
    token.value = t;
    final uid = _uid;
    if (uid == null) return;
    try {
      await users.saveFcmToken(uid, t);
    } catch (e) {
      debugPrint('FCM token save error: $e');
    }
  }

  String _text(RemoteMessage m, bool title) {
    final n = m.notification;
    final fromNotification = title ? n?.title : n?.body;
    return fromNotification ?? (m.data[title ? 'title' : 'body'] as String?) ?? '';
  }

  /// Приложение открыто: показываем баннер внутри приложения.
  void _showForegroundBanner(RemoteMessage m) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    final ctx = navigatorKey.currentContext;
    final l = ctx != null ? AppLocalizations.of(ctx) : AppLocalizations(const Locale('en'));
    final title = _text(m, true);
    final body = _text(m, false);
    messenger
      ..clearMaterialBanners()
      ..showMaterialBanner(
        MaterialBanner(
          leading: const Icon(Icons.notifications_active),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty) Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (body.isNotEmpty) Text(body),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                messenger.hideCurrentMaterialBanner();
                _handleTap(m);
              },
              child: Text(l.tr('open')),
            ),
            TextButton(onPressed: messenger.hideCurrentMaterialBanner, child: Text(l.tr('ok'))),
          ],
        ),
      );
    _bannerTimer?.cancel();
    _bannerTimer = Timer(const Duration(seconds: 8), messenger.hideCurrentMaterialBanner);
  }

  /// Нажатие на уведомление: переход на вкладку из data['tab'] и диалог с текстом.
  void _handleTap(RemoteMessage m) {
    nav.selectByName(m.data['tab'] as String?);
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    final l = AppLocalizations.of(ctx);
    final title = _text(m, true);
    final body = _text(m, false);
    showDialog<void>(
      context: ctx,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.notifications),
        title: Text(title.isEmpty ? l.tr('notification') : title),
        content: Text(body),
        actions: [TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(l.tr('ok')))],
      ),
    );
  }

  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _bannerTimer?.cancel();
  }
}

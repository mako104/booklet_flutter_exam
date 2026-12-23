import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/library/library_cubit.dart';
import '../../cubit/profile/profile_cubit.dart';
import '../../cubit/settings/settings_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../services/messaging_service.dart';
import '../../widgets/state_views.dart';
import 'edit_profile_screen.dart';

/// Вкладка 4 — профиль: данные пользователя, статистика, язык, тема, FCM-токен, выход.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile_title'))),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          switch (state.status) {
            case ProfileStatus.loading:
              return const LoadingView();
            case ProfileStatus.failure:
              return ErrorView(messageKey: state.errorKey, onRetry: context.read<ProfileCubit>().retry);
            case ProfileStatus.loaded:
              return _Content(state: state);
          }
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final user = state.user!;
    final name = user.nickname.isEmpty ? context.tr('guest') : user.nickname;
    final books = context.watch<LibraryCubit>().state.books;
    final favorites = books.where((b) => b.isFavorite).length;
    final finished = books.where((b) => b.status == ReadingStatus.completed).length;
    final settings = context.watch<SettingsCubit>().state;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: cs.primary,
            child: Text(
              name.characters.first.toUpperCase(),
              style: tt.displaySmall?.copyWith(color: cs.onPrimary),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(name, style: tt.headlineSmall, textAlign: TextAlign.center),
        if (user.bio.isNotEmpty)
          Text(user.bio, style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(icon: Icons.email_outlined, label: context.tr('email'), value: user.email),
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.category_outlined,
                  label: context.tr('favorite_genre'),
                  value: user.favoriteGenre.isEmpty ? context.tr('not_specified') : user.favoriteGenre,
                ),
                const SizedBox(height: 10),
                _InfoRow(icon: Icons.library_books_outlined, label: context.tr('stat_books'), value: '${books.length}'),
                const SizedBox(height: 10),
                _InfoRow(icon: Icons.favorite_outline, label: context.tr('stat_favorites'), value: '$favorites'),
                const SizedBox(height: 10),
                _InfoRow(icon: Icons.check_circle_outline, label: context.tr('stat_finished'), value: '$finished'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const EditProfileScreen())),
          icon: const Icon(Icons.edit),
          label: Text(context.tr('edit_profile')),
        ),
        const SizedBox(height: 20),
        Text(context.tr('settings'), style: tt.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('language'), style: tt.titleSmall),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 'kk', label: Text('Қазақша')),
                      ButtonSegment(value: 'ru', label: Text('Русский')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {settings.locale.languageCode},
                    onSelectionChanged: (s) => context.read<SettingsCubit>().setLanguage(s.first),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('dark_theme')),
                  secondary: Icon(settings.isDark ? Icons.dark_mode : Icons.light_mode),
                  value: settings.isDark,
                  onChanged: context.read<SettingsCubit>().setDark,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const _NotificationsCard(),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _confirmSignOut(context),
          icon: const Icon(Icons.logout),
          label: Text(context.tr('sign_out')),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('sign_out')),
        content: Text(c.tr('sign_out_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(c.tr('cancel'))),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(c.tr('sign_out'))),
        ],
      ),
    );
    if (ok == true) auth.signOut();
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: cs.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: TextStyle(color: cs.onSurfaceVariant))),
        Flexible(child: Text(value, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

/// Состояние push-уведомлений: разрешение и FCM-токен (копируется для тестовой отправки).
class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard();

  @override
  Widget build(BuildContext context) {
    final messaging = context.read<MessagingService>();
    final tt = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('notifications'), style: tt.titleSmall),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: messaging.permissionGranted,
              builder: (context, granted, _) => Row(
                children: [
                  Icon(granted ? Icons.notifications_active : Icons.notifications_off,
                      color: granted ? Colors.green : Theme.of(context).colorScheme.error),
                  const SizedBox(width: 8),
                  Text(context.tr(granted ? 'push_allowed' : 'push_denied')),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<String?>(
              valueListenable: messaging.token,
              builder: (context, token, _) => token == null
                  ? Text(context.tr('token_loading'), style: tt.bodySmall)
                  : Row(
                      children: [
                        Expanded(
                          child: Text(token, maxLines: 2, overflow: TextOverflow.ellipsis, style: tt.bodySmall),
                        ),
                        IconButton(
                          tooltip: context.tr('copy_token'),
                          icon: const Icon(Icons.copy),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: token));
                            if (context.mounted) showSnack(context, 'token_copied');
                          },
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

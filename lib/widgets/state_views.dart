import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

/// Пустое состояние (нет данных / нет результатов).
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.titleKey, this.subtitleKey, this.action});

  final IconData icon;
  final String titleKey;
  final String? subtitleKey;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: cs.onSurfaceVariant.withValues(alpha: 0.6)),
            const SizedBox(height: 16),
            Text(context.tr(titleKey), style: tt.titleMedium, textAlign: TextAlign.center),
            if (subtitleKey != null) ...[
              const SizedBox(height: 8),
              Text(context.tr(subtitleKey!),
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant), textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Состояние ошибки с кнопкой «Повторить».
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.messageKey, required this.onRetry});

  final String? messageKey;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 72, color: cs.error),
            const SizedBox(height: 16),
            Text(context.tr(messageKey ?? 'err_unknown'), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('retry')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Показ SnackBar с локализованным текстом.
void showSnack(BuildContext context, String key, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(context.tr(key)),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
}

import 'package:flutter/material.dart';

import 'core/app_theme.dart';

/// Каркас приложения (на этапе инициализации проекта). Полноценная точка входа
/// с Firebase, BLoC и навигацией появляется в коммите «wiring».
void main() {
  runApp(const BookletPlaceholder());
}

class BookletPlaceholder extends StatelessWidget {
  const BookletPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Booklet',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark: false),
      darkTheme: buildTheme(dark: true),
      home: const Scaffold(body: Center(child: Text('Booklet'))),
    );
  }
}

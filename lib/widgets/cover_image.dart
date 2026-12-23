import 'package:flutter/material.dart';

/// Обложка книги по URL с заглушкой (нет обложки / ошибка загрузки).
class CoverImage extends StatelessWidget {
  const CoverImage({super.key, required this.url, this.width, this.height, this.radius = 8});

  final String? url;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primary.withValues(alpha: 0.85), cs.secondary.withValues(alpha: 0.6)],
        ),
      ),
      child: Icon(Icons.menu_book, color: cs.onPrimary.withValues(alpha: 0.9), size: (width ?? 60) * 0.45),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: url == null || url!.isEmpty
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
                loadingBuilder: (context, child, progress) => progress == null ? child : placeholder,
              ),
      ),
    );
  }
}

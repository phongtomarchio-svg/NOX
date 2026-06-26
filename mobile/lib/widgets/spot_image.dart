import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/category.dart';

/// Immagine di uno spot con fallback a gradiente (se manca l'URL o non carica)
/// e fade-in dolce al caricamento. Mostra l'emoji della categoria nel fallback.
class SpotImage extends StatelessWidget {
  final String? url;
  final SpotCategory category;
  final double? height;
  const SpotImage({super.key, this.url, required this.category, this.height});

  Widget _fallback() => Container(
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primary, AppTheme.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(child: Text(category.emoji, style: const TextStyle(fontSize: 40))),
      );

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return _fallback();
    return Image.network(
      url!,
      height: height,
      fit: BoxFit.cover,
      width: double.infinity,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
      headers: const {
        'Referer': 'https://xceed.me/',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      },
      errorBuilder: (_, __, ___) => _fallback(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.surface, AppTheme.surfaceHi, AppTheme.surface],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
            ),
          ),
        );
      },
    );
  }
}

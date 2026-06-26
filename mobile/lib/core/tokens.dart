import 'package:flutter/material.dart';
import 'theme.dart';

/// Design token centralizzati: scala spaziature 8px, radius, ombre, durate.
/// Look "soft depth" (Linear/Stripe): ombre tenui e diffuse, niente nero pieno.
class Sp {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class R {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 26;
  static const double pill = 999;

  static BorderRadius get rsm => BorderRadius.circular(sm);
  static BorderRadius get rmd => BorderRadius.circular(md);
  static BorderRadius get rlg => BorderRadius.circular(lg);
  static BorderRadius get rxl => BorderRadius.circular(xl);
}

class Shadows {
  // Ombra tenue per card su sfondo chiaro (tinta navy, mai nero).
  static List<BoxShadow> get soft => [
        BoxShadow(color: AppTheme.navy.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6)),
        BoxShadow(color: AppTheme.navy.withValues(alpha: 0.03), blurRadius: 3, offset: const Offset(0, 1)),
      ];

  // Ombra media per elementi sollevati (carosello, bottoni flottanti).
  static List<BoxShadow> get medium => [
        BoxShadow(color: AppTheme.navy.withValues(alpha: 0.12), blurRadius: 28, offset: const Offset(0, 14)),
        BoxShadow(color: AppTheme.navy.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2)),
      ];

  // Alone colorato sotto un elemento brand (gradiente).
  static List<BoxShadow> colored(Color c) => [
        BoxShadow(color: c.withValues(alpha: 0.32), blurRadius: 20, offset: const Offset(0, 10)),
      ];
}

/// Decorazioni pronte e coerenti.
class Decos {
  /// Card standard: superficie chiara, radius, bordo hairline, ombra soft.
  static BoxDecoration card({double radius = R.lg, Color? color}) => BoxDecoration(
        color: color ?? AppTheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppTheme.navy.withValues(alpha: 0.06)),
        boxShadow: Shadows.soft,
      );
}

/// Durate e curve standard per le animazioni.
class Motion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 440);
  static const Curve curve = Curves.easeOutCubic;
}

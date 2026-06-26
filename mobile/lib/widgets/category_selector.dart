import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../models/category.dart';

/// Selettore orizzontale di categorie con pillole animate (gradient quando attiva).
class CategorySelector extends StatelessWidget {
  final SpotCategory selected;
  final ValueChanged<SpotCategory> onSelected;
  const CategorySelector({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: SpotCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final c = SpotCategory.values[i];
          final active = c == selected;
          return GestureDetector(
            onTap: () => onSelected(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: active
                    ? const LinearGradient(colors: [AppTheme.primary, AppTheme.accent])
                    : null,
                color: active ? null : AppTheme.surface,
                borderRadius: R.rxl,
                border: active ? null : Border.all(color: AppTheme.navy.withValues(alpha: 0.06)),
                boxShadow: active ? Shadows.colored(AppTheme.primary) : Shadows.soft,
              ),
              child: Row(
                children: [
                  Icon(c.icon, size: 16, color: active ? Colors.white : AppTheme.textMuted),
                  const SizedBox(width: 7),
                  Text(c.label,
                      style: TextStyle(
                          color: active ? Colors.white : AppTheme.textMuted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

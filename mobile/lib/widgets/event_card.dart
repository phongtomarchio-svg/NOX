import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../models/category.dart';
import '../models/event.dart';
import 'animations.dart';
import 'spot_image.dart';

/// Card ricca di uno spot: foto di sfondo, overlay sfumato, badge categoria/score,
/// titolo, locale, prezzo, distanza, rating. Effetto "press" al tocco.
class EventCard extends StatelessWidget {
  final NightEvent event;
  final VoidCallback? onTap;
  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: Sp.md),
        height: 208,
        decoration: BoxDecoration(
          borderRadius: R.rxl,
          boxShadow: Shadows.medium,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'spot-${event.id}',
              child: SpotImage(url: event.imageUrl, category: event.category),
            ),
            // Overlay sfumato per leggibilità testo
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                  stops: const [0.3, 0.6, 1],
                ),
              ),
            ),
            // Badge in alto
            Positioned(
              top: 12, left: 12, right: 12,
              child: Row(
                children: [
                  _pill('${event.category.emoji} ${event.category.label}',
                      Colors.black.withValues(alpha: 0.45)),
                  const SizedBox(width: 6),
                  if (event.start != null)
                    _pill('📅 ${_dateTimeLabel(event.start!)}',
                        AppTheme.primary.withValues(alpha: 0.9))
                  else if (event.dateText != null && event.dateText!.isNotEmpty)
                    _pill('📅 ${event.dateText!}',
                        AppTheme.primary.withValues(alpha: 0.9)),
                  const Spacer(),
                  if (event.nightScore > 0) _scoreBadge(event.nightScore),
                ],
              ),
            ),
            // Testo in basso
            Positioned(
              left: 16, right: 16, bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NOME del locale: sempre presente e in grande.
                  Text(event.displayName,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, height: 1.05)),
                  if (event.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(event.subtitle,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.82))),
                  ],
                  const SizedBox(height: 10),
                  Row(children: [
                    _info(Icons.euro, event.priceLabel),
                    if (event.distanceLabel != null) ...[
                      const SizedBox(width: 14),
                      _info(Icons.place, event.distanceLabel!),
                    ],
                    if (event.rating > 0) ...[
                      const SizedBox(width: 14),
                      _info(Icons.star, event.rating.toStringAsFixed(1), color: const Color(0xFFFBBF24)),
                    ],
                    const Spacer(),
                    if (event.prConfirmed)
                      const Icon(Icons.verified, color: AppTheme.accent, size: 18),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _dateTimeLabel(DateTime d) {
    const m = ['gen', 'feb', 'mar', 'apr', 'mag', 'giu',
        'lug', 'ago', 'set', 'ott', 'nov', 'dic'];
    const gg = ['lun', 'mar', 'mer', 'gio', 'ven', 'sab', 'dom'];
    final now = DateTime.now();
    final timeStr = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    String dateStr;
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      dateStr = 'Oggi';
    } else if (d.year == now.year && d.month == now.month && d.day == now.day + 1) {
      dateStr = 'Domani';
    } else {
      final dayName = gg[d.weekday - 1];
      dateStr = '$dayName ${d.day} ${m[d.month - 1]}';
    }

    // Mostra l'ora solo se non è mezzanotte (orario di default)
    if (d.hour == 0 && d.minute == 0) return dateStr;
    return '$dateStr · $timeStr';
  }

  Widget _pill(String text, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
      );

  Widget _scoreBadge(int score) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: AppTheme.scoreColor(score), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.local_fire_department, color: Colors.white, size: 13),
          const SizedBox(width: 3),
          Text('$score', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white)),
        ]),
      );

  Widget _info(IconData icon, String text, {Color color = Colors.white}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      );
}

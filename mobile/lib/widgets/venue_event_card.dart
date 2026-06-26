import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/event.dart';
import 'animations.dart';

/// Card poster per eventi dai venue/siti esterni (xceed.me ecc.).
/// Layout verticale con immagine grande + overlay informazioni.
class VenueEventCard extends StatelessWidget {
  final NightEvent event;
  final VoidCallback? onTap;

  const VenueEventCard({super.key, required this.event, this.onTap});

  // Colore accent per ogni venue — fallback su primary
  static Color _venueColor(String name) {
    final n = name.toLowerCase();
    if (n.contains('afrobar')) return const Color(0xFFFF6B35);
    if (n.contains('bellatrix')) return const Color(0xFF9B59B6);
    if (n.contains('lua')) return const Color(0xFF1ABC9C);
    if (n.contains('industrie')) return const Color(0xFF2980B9);
    if (n.contains('mod')) return const Color(0xFFE74C3C);
    return AppTheme.primary;
  }

  static List<Color> _venueGradient(String name) {
    final base = _venueColor(name);
    return [
      base.withValues(alpha: 0.9),
      const Color(0xFF0A0A1A),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final color = _venueColor(event.venueName);
    final hasImage = event.imageUrl != null && event.imageUrl!.isNotEmpty;

    return PressableScale(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // ── Immagine / sfondo ──────────────────────────────────────────
            if (hasImage)
              _NetworkImage(url: event.imageUrl!)
            else
              _GradientBg(gradient: _venueGradient(event.venueName)),

            // ── Overlay sfumato (più intenso in basso) ─────────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: hasImage ? 0.05 : 0),
                      Colors.black.withValues(alpha: hasImage ? 0.45 : 0.3),
                      Colors.black.withValues(alpha: hasImage ? 0.92 : 0.8),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),

            // ── Contenuto ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: data + venue badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (event.start != null)
                        _DateBox(date: event.start!, color: color)
                      else if (event.dateText != null)
                        _DateTextBox(text: event.dateText!, color: color),
                      const Spacer(),
                      _VenuePill(name: event.venueName, color: color),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Spazio immagine
                  SizedBox(height: hasImage ? 120 : 60),

                  // Titolo evento
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                      letterSpacing: -0.3,
                      shadows: [
                        Shadow(blurRadius: 12, color: Colors.black),
                        Shadow(blurRadius: 4, color: Colors.black),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Footer: info riga
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        color: Colors.white70, size: 13),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        event.address.isNotEmpty
                            ? event.address
                            : event.venueName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (event.externalLink != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Biglietti',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Componenti interni ───────────────────────────────────────────────────────

class _NetworkImage extends StatelessWidget {
  final String url;
  const _NetworkImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 260,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        headers: const {
          'Referer': 'https://xceed.me/',
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
        errorBuilder: (_, __, ___) => const _GradientBg(
            gradient: [Color(0xFF1A1A2E), Color(0xFF16213E)]),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Container(
            height: 260,
            color: const Color(0xFF0D0D1A),
            child: Center(
              child: CircularProgressIndicator(
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
                color: AppTheme.primary,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GradientBg extends StatelessWidget {
  final List<Color> gradient;
  const _GradientBg({required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final DateTime date;
  final Color color;
  const _DateBox({required this.date, required this.color});

  @override
  Widget build(BuildContext context) {
    const months = ['GEN','FEB','MAR','APR','MAG','GIU',
        'LUG','AGO','SET','OTT','NOV','DIC'];
    const days = ['LUN','MAR','MER','GIO','VEN','SAB','DOM'];
    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    final isTomorrow = date.year == now.year && date.month == now.month && date.day == now.day + 1;

    final timeStr = date.hour != 0
        ? '${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}'
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isToday)
            _label('OGGI', color)
          else if (isTomorrow)
            _label('DOMANI', color)
          else
            _label(days[date.weekday - 1], color),
          const SizedBox(height: 2),
          Text(
            '${date.day}',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                height: 1),
          ),
          Text(
            months[date.month - 1],
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11,
                fontWeight: FontWeight.w700),
          ),
          if (timeStr != null) ...[
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(timeStr,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _label(String text, Color color) => Text(
        text,
        style: TextStyle(
            color: color, fontSize: 10, fontWeight: FontWeight.w800,
            letterSpacing: 0.5),
      );
}

class _DateTextBox extends StatelessWidget {
  final String text;
  final Color color;
  const _DateTextBox({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class _VenuePill extends StatelessWidget {
  final String name;
  final Color color;
  const _VenuePill({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        name,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

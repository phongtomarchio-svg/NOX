import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';

const _pool = [
  'photo-1566737236500-c8ac43014a67', 'photo-1492684223066-81342ee5ff30',
  'photo-1470229722913-7c0e2dbbafd3', 'photo-1516450360452-9312f5e86fc7',
  'photo-1551024709-8f23befc6f87', 'photo-1502933691298-84fc14542831',
  'photo-1514362545857-3bc16c4c7d1b', 'photo-1505228395891-9a51e7e86bf6',
  'photo-1545128485-c400e7702796',
];

String _img(String id, [int w = 500]) => 'https://images.unsplash.com/$id?auto=format&fit=crop&w=$w&q=70';

/// Foto demo della serata (deterministiche per evento).
List<String> demoGallery(String eventId) {
  final seed = eventId.codeUnits.fold<int>(0, (a, b) => a + b);
  final n = 6 + seed % 4;
  return List.generate(n, (i) => _img(_pool[(seed + i) % _pool.length]));
}

/// Sezione "La serata": foto/video aggiunti, scorribili a tutto schermo + carica.
class EventGallery extends StatelessWidget {
  final String eventId;
  const EventGallery({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.I,
      builder: (context, _) {
        final all = [...AppState.I.eventGallery(eventId), ...demoGallery(eventId)];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('📸 La serata', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(width: 6),
            Text('${all.length}', style: const TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700)),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_a_photo, size: 18),
              label: const Text('Aggiungi'),
            ),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: all.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return GestureDetector(
                    onTap: () => _add(context),
                    child: Container(
                      width: 110,
                      decoration: BoxDecoration(
                        color: AppTheme.surface, borderRadius: R.rmd,
                        border: Border.all(color: AppTheme.navy.withValues(alpha: 0.1)),
                      ),
                      child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_a_photo, color: AppTheme.primary),
                        SizedBox(height: 6),
                        Text('Foto / video', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                      ]),
                    ),
                  );
                }
                final idx = i - 1;
                return GestureDetector(
                  onTap: () => _openViewer(context, all, idx),
                  child: ClipRRect(
                    borderRadius: R.rmd,
                    child: Stack(children: [
                      Image.network(all[idx], width: 120, height: 150, fit: BoxFit.cover, cacheWidth: 260,
                          errorBuilder: (_, __, ___) => Container(width: 120, height: 150, color: AppTheme.surfaceHi)),
                      // un terzo è "video"
                      if (idx % 3 == 0)
                        const Positioned.fill(child: Center(
                            child: Icon(Icons.play_circle_fill, color: Colors.white, size: 34))),
                    ]),
                  ),
                );
              },
            ),
          ),
        ]);
      },
    );
  }

  void _openViewer(BuildContext context, List<String> photos, int start) {
    Navigator.of(context).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _GalleryViewer(photos: photos, start: start),
    ));
  }

  void _add(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 26),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Aggiungi alla serata', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Condividi una foto o un video della serata', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3, shrinkWrap: true, mainAxisSpacing: 8, crossAxisSpacing: 8,
            children: _pool.map((p) {
              final url = _img(p, 300);
              return GestureDetector(
                onTap: () {
                  AppState.I.addEventPhoto(eventId, url);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Aggiunto alla serata 🎉'), behavior: SnackBarBehavior.floating));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(url, fit: BoxFit.cover, cacheWidth: 200,
                      errorBuilder: (_, __, ___) => Container(color: AppTheme.surfaceHi)),
                ),
              );
            }).toList(),
          ),
        ]),
      ),
    );
  }
}

/// Visore a tutto schermo: scorri per vedere la serata.
class _GalleryViewer extends StatelessWidget {
  final List<String> photos;
  final int start;
  const _GalleryViewer({required this.photos, required this.start});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          controller: PageController(initialPage: start),
          itemCount: photos.length,
          itemBuilder: (_, i) => InteractiveViewer(
            child: Center(child: Image.network(photos[i], fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white24, size: 60))),
          ),
        ),
        Positioned(
          top: 0, left: 0, right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                GestureDetector(onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.white, size: 28)),
                const Spacer(),
                const Text('La serata', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const Spacer(),
                const SizedBox(width: 28),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

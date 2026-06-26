import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../models/event.dart';
import 'animations.dart';
import 'spot_image.dart';

/// Carosello orizzontale "In evidenza": card grandi con effetto scala sulla
/// pagina centrale (parallax leggero) per un look dinamico.
class FeaturedCarousel extends StatefulWidget {
  final List<NightEvent> items;
  final void Function(NightEvent) onTap;
  const FeaturedCarousel({super.key, required this.items, required this.onTap});

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final _controller = PageController(viewportFraction: 0.84);
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _page = _controller.page ?? 0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: PageView.builder(
        controller: _controller,
        itemCount: widget.items.length,
        itemBuilder: (_, i) {
          final scale = (1 - ((_page - i).abs() * 0.12)).clamp(0.86, 1.0);
          final e = widget.items[i];
          return Transform.scale(
            scale: scale,
            child: PressableScale(
              onTap: () => widget.onTap(e),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: R.rxl,
                  boxShadow: Shadows.medium,
                ),
                child: Stack(fit: StackFit.expand, children: [
                  Hero(tag: 'feat-${e.id}', child: SpotImage(url: e.imageUrl, category: e.category)),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                        stops: const [0.45, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14, left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('⭐ In evidenza',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),
                  Positioned(
                    left: 16, right: 16, bottom: 16,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.displayName,
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Colors.white, height: 1.05)),
                      const SizedBox(height: 4),
                      Text(e.subtitle.isNotEmpty ? '${e.subtitle} · ${e.priceLabel}' : e.priceLabel,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
                    ]),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

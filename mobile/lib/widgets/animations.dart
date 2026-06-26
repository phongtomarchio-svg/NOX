import 'package:flutter/material.dart';

/// Entrata "fade + slide up" con ritardo progressivo: usata per far comparire
/// le card in sequenza fluida. Niente pacchetti esterni, solo Tween.
class FadeInUp extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final double offset;
  const FadeInUp({super.key, required this.child, this.delayMs = 0, this.offset = 24});

  @override
  State<FadeInUp> createState() => _FadeInUpState();
}

class _FadeInUpState extends State<FadeInUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _curve =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (_, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.offset),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Entrata "scale + fade": l'elemento spunta crescendo. Per badge ed emoji.
class AppearScale extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const AppearScale({super.key, required this.child, this.delayMs = 0});
  @override
  State<AppearScale> createState() => _AppearScaleState();
}

class _AppearScaleState extends State<AppearScale> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
  late final Animation<double> _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _curve, child: FadeTransition(opacity: _c, child: widget.child));
}

/// Oscillazione verticale continua e morbida (galleggiamento estivo).
class FloatingY extends StatefulWidget {
  final Widget child;
  final double amplitude;
  const FloatingY({super.key, required this.child, this.amplitude = 6});
  @override
  State<FloatingY> createState() => _FloatingYState();
}

class _FloatingYState extends State<FloatingY> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: curved,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, (curved.value - 0.5) * 2 * widget.amplitude), child: child),
      child: widget.child,
    );
  }
}

/// Effetto "press" che rimpicciolisce leggermente al tocco (feedback giovanile).
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const PressableScale({super.key, required this.child, this.onTap});

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  double _scale = 1;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) => setState(() => _scale = 1),
      onTapCancel: () => setState(() => _scale = 1),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

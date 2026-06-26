import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';

/// Scatto "Real" stile BeReal: scatta con la fotocamera posteriore, poi subito
/// con la frontale; le due foto vengono mostrate insieme (PiP) e pubblicate nel
/// feed Live. Sul simulatore (niente fotocamera) ripiega su due preset.
class DualCaptureScreen extends StatefulWidget {
  const DualCaptureScreen({super.key});
  @override
  State<DualCaptureScreen> createState() => _DualCaptureScreenState();
}

enum _Phase { loading, ready, busy, captured, noCamera }

class _DualCaptureScreenState extends State<DualCaptureScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  _Phase _phase = _Phase.loading;
  String? _backPath;
  String? _frontPath;
  final _caption = TextEditingController();

  static const _presetBack = 'https://images.unsplash.com/photo-1566737236500-c8ac43014a67?auto=format&fit=crop&w=800&q=70';
  static const _presetFront = 'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=400&q=70';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _phase = _Phase.noCamera);
        return;
      }
      await _open(CameraLensDirection.back);
      if (mounted) setState(() => _phase = _Phase.ready);
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.noCamera);
    }
  }

  CameraDescription _camFor(CameraLensDirection dir) =>
      _cameras.firstWhere((c) => c.lensDirection == dir, orElse: () => _cameras.first);

  Future<void> _open(CameraLensDirection dir) async {
    await _controller?.dispose();
    final c = CameraController(_camFor(dir), ResolutionPreset.high, enableAudio: false);
    await c.initialize();
    _controller = c;
  }

  /// Scatta dietro, poi davanti, in sequenza.
  Future<void> _capture() async {
    if (_phase != _Phase.ready || _controller == null) return;
    setState(() => _phase = _Phase.busy);
    try {
      final back = await _controller!.takePicture();
      await _open(CameraLensDirection.front);
      final front = await _controller!.takePicture();
      await _controller?.dispose();
      _controller = null;
      setState(() {
        _backPath = back.path;
        _frontPath = front.path;
        _phase = _Phase.captured;
      });
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.ready);
    }
  }

  void _usePreset() {
    setState(() {
      _backPath = _presetBack;
      _frontPath = _presetFront;
      _phase = _Phase.captured;
    });
  }

  Future<void> _retake() async {
    setState(() => _phase = _Phase.loading);
    _backPath = null;
    _frontPath = null;
    await _init();
  }

  void _publish() {
    AppState.I.addUserReal(
      _backPath!,
      _frontPath!,
      _caption.text.trim().isEmpty ? 'Real · lo sto facendo ora 🤳' : _caption.text.trim(),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Real pubblicato! 🤳'), behavior: SnackBarBehavior.floating));
  }

  @override
  void dispose() {
    _controller?.dispose();
    _caption.dispose();
    super.dispose();
  }

  /// Immagine da file locale o da URL.
  Widget _img(String path, {BoxFit fit = BoxFit.cover}) =>
      path.startsWith('http')
          ? Image.network(path, fit: fit, errorBuilder: (_, __, ___) => Container(color: Colors.black))
          : Image.file(File(path), fit: fit, errorBuilder: (_, __, ___) => Container(color: Colors.black));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scatta un Real', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: switch (_phase) {
        _Phase.loading => const Center(child: CircularProgressIndicator(color: Colors.white)),
        _Phase.noCamera => _noCameraView(),
        _Phase.captured => _capturedView(),
        _ => _cameraView(),
      },
    );
  }

  Widget _cameraView() {
    final busy = _phase == _Phase.busy;
    return Column(children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: _controller != null && _controller!.value.isInitialized
              ? CameraPreview(_controller!)
              : Container(color: Colors.black),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(children: [
          Text(busy ? 'Tieni fermo… sto scattando dietro e davanti' : 'Inquadra: scatto dietro poi davanti',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: busy ? null : _capture,
            child: Container(
              width: 76, height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                color: busy ? Colors.white24 : Colors.transparent,
              ),
              child: busy
                  ? const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.camera_alt, color: Colors.white, size: 30),
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _noCameraView() => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.no_photography, color: Colors.white54, size: 64),
          const SizedBox(height: 16),
          const Text('Fotocamera non disponibile',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Sei sul simulatore: lo scatto reale funziona su un iPhone fisico. '
              'Intanto puoi provare il Real con due foto di esempio.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 22),
          FilledButton.icon(onPressed: _usePreset, icon: const Icon(Icons.image), label: const Text('Prova con preset')),
        ]),
      );

  Widget _capturedView() => Column(children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(children: [
                Positioned.fill(child: _img(_backPath!)),
                // PiP frontale in alto a sinistra (stile BeReal).
                Positioned(
                  top: 14, left: 14,
                  child: Container(
                    width: 110, height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 8)],
                    ),
                    child: ClipRRect(borderRadius: BorderRadius.circular(11), child: _img(_frontPath!)),
                  ),
                ),
                Positioned(
                  top: 14, right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(20)),
                    child: const Text('● ADESSO',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 18),
          child: Column(children: [
            TextField(
              controller: _caption,
              cursorColor: AppTheme.primary,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Scrivi una caption…',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true, fillColor: Colors.white10,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: _retake,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38)),
                icon: const Icon(Icons.refresh), label: const Text('Rifai'))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton.icon(
                onPressed: _publish, icon: const Icon(Icons.upload), label: const Text('Pubblica'))),
            ]),
          ]),
        ),
      ]);
}

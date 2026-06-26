import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/animations.dart';
import '../chat/chat_data.dart';

class _Entry {
  final String name;
  final String photo;
  final String emoji;
  final int nights;
  final bool isUser;
  const _Entry(this.name, this.photo, this.emoji, this.nights, this.isUser);
}

({String label, String emoji, Color color}) _badge(int n) {
  if (n >= 70) return (label: 'Leggenda', emoji: '👑', color: AppTheme.amber);
  if (n >= 45) {
    return (label: 'Re della notte', emoji: '🪩', color: AppTheme.primary);
  }
  if (n >= 22) return (label: 'Festaiolo', emoji: '🔥', color: AppTheme.accent);
  return (label: 'Esordiente', emoji: '🌱', color: AppTheme.sky);
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  List<_Entry> _entries() {
    final list = <_Entry>[
      for (final p in demoPeople)
        _Entry(
            p.name, p.photo, p.emoji, 10 + peopleFollowers(p.id) % 90, false),
    ];
    final s = AppState.I;
    final me = 8 +
        s.tickets.length * 5 +
        s.joinedPrives.length * 4 +
        s.followingPeople.length * 2;
    list.add(_Entry(s.userName, s.avatarPhoto,
        s.avatarEmoji.isEmpty ? '🙂' : s.avatarEmoji, me, true));
    list.sort((a, b) => b.nights.compareTo(a.nights));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Classifica',
              style: TextStyle(fontWeight: FontWeight.w800))),
      body: AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) {
          final entries = _entries();
          final myRank = entries.indexWhere((e) => e.isUser) + 1;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              // Header con la tua posizione
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1A1030), Color(0xFF6E1E3A)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  const Text('🏆', style: TextStyle(fontSize: 34)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Classifica di ${AppState.I.city.name}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16)),
                          const SizedBox(height: 2),
                          Text(
                              'Sei #$myRank questa stagione · più esci, più sali',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12)),
                        ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...entries.asMap().entries.map((it) {
                final rank = it.key + 1;
                return FadeInUp(
                    delayMs: it.key * 35, child: _row(rank, it.value));
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _row(int rank, _Entry e) {
    final b = _badge(e.nights);
    final medal = rank == 1
        ? '🥇'
        : rank == 2
            ? '🥈'
            : rank == 3
                ? '🥉'
                : null;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: e.isUser
            ? AppTheme.primary.withValues(alpha: 0.10)
            : AppTheme.surface,
        borderRadius: R.rmd,
        border: Border.all(
            color: e.isUser
                ? AppTheme.primary
                : AppTheme.navy.withValues(alpha: 0.06),
            width: e.isUser ? 1.5 : 1),
        boxShadow: Shadows.soft,
      ),
      child: Row(children: [
        SizedBox(
          width: 32,
          child: medal != null
              ? Text(medal,
                  style: const TextStyle(fontSize: 22),
                  textAlign: TextAlign.center)
              : Text('$rank',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: AppTheme.textMuted)),
        ),
        const SizedBox(width: 8),
        ClipOval(
          child: e.photo.isEmpty
              ? Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: AppTheme.coralPink),
                      shape: BoxShape.circle),
                  child: Text(e.emoji, style: const TextStyle(fontSize: 20)))
              : (e.photo.startsWith('http')
                  ? Image.network(e.photo,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      cacheWidth: 88,
                      errorBuilder: (_, __, ___) => Container(
                          width: 44, height: 44, color: AppTheme.surfaceHi))
                  : Image.file(File(e.photo),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          width: 44, height: 44, color: AppTheme.surfaceHi))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.isUser ? '${e.name} (tu)' : e.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: b.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20)),
              child: Text('${b.emoji} ${b.label}',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: b.color)),
            ),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${e.nights}',
              style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppTheme.navy)),
          const Text('nottate',
              style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
        ]),
      ]),
    );
  }
}

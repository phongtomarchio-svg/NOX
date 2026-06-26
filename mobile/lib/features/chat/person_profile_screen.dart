import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import 'chat_data.dart';

/// Profilo di una persona stile WhatsApp: foto grande, bio, social, distanza.
class PersonProfileScreen extends StatelessWidget {
  final String personId;
  const PersonProfileScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context) {
    final p = personById(personId);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 360,
          pinned: true,
          backgroundColor: AppTheme.bg,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              Image.network(p.photo, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                        color: AppTheme.rose,
                        alignment: Alignment.center,
                        child: Text(p.emoji, style: const TextStyle(fontSize: 90)),
                      )),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.transparent, Color(0xCC000000)],
                    stops: [0, 0.6, 1],
                  ),
                ),
              ),
              Positioned(
                left: 18, right: 18, bottom: 16,
                child: Row(children: [
                  Text('${p.name}, ${p.age}',
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  if (p.online)
                    Container(width: 12, height: 12,
                        decoration: const BoxDecoration(color: Color(0xFF2BB673), shape: BoxShape.circle)),
                ]),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.place, size: 18, color: AppTheme.primary),
                const SizedBox(width: 6),
                Text('${p.distanceLabel} da te', style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(p.online ? 'online' : 'offline',
                    style: TextStyle(color: p.online ? const Color(0xFF2BB673) : AppTheme.textMuted, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 16),
              // Stats + Segui
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: Decos.card(),
                child: Row(children: [
                  _stat('${peoplePosts(p.id).length}', 'Post'),
                  _vline(),
                  _stat(_fmt(peopleFollowers(p.id)), 'Follower'),
                  _vline(),
                  _stat('${280 + p.id.length * 13}', 'Seguiti'),
                ]),
              ),
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: AppState.I,
                builder: (context, _) {
                  final following = AppState.I.isFollowing(p.id);
                  return Row(children: [
                    Expanded(
                      child: following
                          ? OutlinedButton.icon(
                              onPressed: () => AppState.I.toggleFollow(p.id),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Segui già'))
                          : FilledButton.icon(
                              onPressed: () => AppState.I.toggleFollow(p.id),
                              icon: const Icon(Icons.person_add_alt_1, size: 18),
                              label: const Text('Segui')),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/chat', extra: p.id),
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text('Messaggia')),
                    ),
                  ]);
                },
              ),
              const SizedBox(height: 20),
              const Text('Bio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 6),
              Text(p.bio, style: const TextStyle(height: 1.4)),
              const SizedBox(height: 20),
              const Text('Social', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 10),
              if (p.instagram.isNotEmpty)
                _social(context, Icons.camera_alt, 'Instagram', '@${p.instagram}', const [Color(0xFFF58529), Color(0xFFDD2A7B)]),
              if (p.tiktok.isNotEmpty)
                _social(context, Icons.music_note, 'TikTok', '@${p.tiktok}', const [Color(0xFF25F4EE), Color(0xFF000000)]),
              const SizedBox(height: 24),
              const Text('Bacheca', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: peoplePosts(p.id).map((url) => ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(url, fit: BoxFit.cover, cacheWidth: 300,
                          errorBuilder: (_, __, ___) => Container(color: AppTheme.surfaceHi)),
                    )).toList(),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _stat(String value, String label) => Expanded(
        child: Column(children: [
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.navy)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ]),
      );

  Widget _vline() => Container(width: 1, height: 28, color: AppTheme.surfaceHi);

  static String _fmt(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1).replaceAll('.0', '')}k' : '$n';

  Widget _social(BuildContext context, IconData icon, String net, String handle, List<Color> colors) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: Decos.card(radius: R.md),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(gradient: LinearGradient(colors: colors), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(net, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            Text(handle, style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
          const Spacer(),
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Apro $net…'), behavior: SnackBarBehavior.floating)),
            child: const Text('Apri'),
          ),
        ]),
      );
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/demo_data.dart';
import '../../models/category.dart';
import '../../models/event.dart';
import '../chat/chat_data.dart';
import 'dual_capture_screen.dart';

/// Immagine del feed: da URL (http) o da file locale (Real).
Widget _feedImage(String path, {BoxFit fit = BoxFit.cover}) =>
    path.startsWith('http')
        ? Image.network(path,
            fit: fit,
            errorBuilder: (_, __, ___) => Container(color: AppTheme.surfaceHi))
        : Image.file(File(path),
            fit: fit,
            errorBuilder: (_, __, ___) => Container(color: AppTheme.surfaceHi));

/// Un post del feed Live: foto + autore (+ eventuale serata collegata).
class LivePost {
  final String id;
  final String imageUrl;
  final String authorNick;
  final String authorPhoto;
  final String authorEmoji;
  final String? authorId; // id persona; null = sei tu
  final String caption;
  final int baseLikes;
  final int comments;
  final NightEvent? event;
  final String? frontImageUrl; // se presente è un "Real" (foto doppia BeReal)
  const LivePost({
    required this.id,
    required this.imageUrl,
    required this.authorNick,
    required this.authorPhoto,
    required this.authorEmoji,
    required this.authorId,
    required this.caption,
    required this.baseLikes,
    required this.comments,
    required this.event,
    this.frontImageUrl,
  });

  bool get isReal => frontImageUrl != null;
}

const _captions = [
  'Stasera si balla fino all\'alba 🔥🔥',
  'Atmosfera pazzesca qui 🤩',
  'Chi viene? Ho due posti al tavolo 🥂',
  'La vista più bella della città 🌅',
  'Non potete perdervi questo posto 📍',
  'Energia altissima stasera ⚡️',
  'Cocktail + tramonto = perfetto 🍹',
  'Si fa le ore piccole 🌙',
];

List<LivePost> buildLiveFeed(String city) {
  final posts = <LivePost>[];
  // I tuoi momenti caricati in cima
  for (var i = 0; i < AppState.I.userLive.length; i++) {
    final u = AppState.I.userLive[i];
    posts.add(LivePost(
        id: 'me$i',
        imageUrl: u.image,
        authorNick: AppState.I.username.isEmpty ? 'tu' : AppState.I.username,
        authorPhoto: AppState.I.avatarPhoto,
        authorEmoji:
            AppState.I.avatarEmoji.isEmpty ? '🙂' : AppState.I.avatarEmoji,
        authorId: null,
        caption: u.caption,
        baseLikes: 3,
        comments: 0,
        event: null,
        frontImageUrl: u.frontImage));
  }
  final events =
      eventsForCity(demoEvents, city).where((e) => e.imageUrl != null).toList();
  for (var i = 0; i < events.length; i++) {
    final p = demoPeople[i % demoPeople.length];
    final seed = events[i].id.codeUnits.fold<int>(0, (a, b) => a + b) + i;
    posts.add(LivePost(
        id: events[i].id,
        imageUrl: events[i].imageUrl!,
        authorNick: p.nick,
        authorPhoto: p.photo,
        authorEmoji: p.emoji,
        authorId: p.id,
        caption: _captions[seed % _captions.length],
        baseLikes: 80 + (seed * 53) % 4000,
        comments: 6 + seed % 120,
        event: events[i]));
  }
  return posts;
}

/// Feed verticale a tutta pagina, stile TikTok: scorri, doppio tap per like.
class LiveFeedScreen extends StatefulWidget {
  const LiveFeedScreen({super.key});
  @override
  State<LiveFeedScreen> createState() => _LiveFeedScreenState();
}

class _LiveFeedScreenState extends State<LiveFeedScreen> {
  /// Menu del "+": scatta un Real (doppia fotocamera) o carica una foto.
  void _addMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.flip_camera_ios, color: AppTheme.primary),
            title: const Text('Scatta un Real 🤳',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text(
                'Foto doppia (davanti + dietro), "lo sto facendo ora"'),
            onTap: () async {
              Navigator.pop(ctx);
              await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DualCaptureScreen()));
              if (mounted) setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppTheme.primary),
            title: const Text('Carica una foto',
                style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Scegli uno scatto e racconta la serata'),
            onTap: () {
              Navigator.pop(ctx);
              _compose(context);
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _compose(BuildContext context) {
    const photos = [
      'photo-1566737236500-c8ac43014a67',
      'photo-1492684223066-81342ee5ff30',
      'photo-1551024709-8f23befc6f87',
      'photo-1470229722913-7c0e2dbbafd3',
      'photo-1516450360452-9312f5e86fc7',
      'photo-1507525428034-b723cf961d3e',
      'photo-1505228395891-9a51e7e86bf6',
      'photo-1502933691298-84fc14542831',
    ];
    final caption = TextEditingController();
    String? sel;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 22),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Carica il tuo momento',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                const Text('Scegli uno scatto e racconta la serata',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                const SizedBox(height: 14),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final url =
                          'https://images.unsplash.com/${photos[i]}?auto=format&fit=crop&w=300&q=70';
                      final isSel = sel == url;
                      return GestureDetector(
                        onTap: () => setSheet(() => sel = url),
                        child: Container(
                          width: 90,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: isSel
                                    ? AppTheme.primary
                                    : Colors.transparent,
                                width: 2.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(url,
                                fit: BoxFit.cover,
                                cacheWidth: 180,
                                errorBuilder: (_, __, ___) =>
                                    Container(color: AppTheme.surfaceHi)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: caption,
                  cursorColor: AppTheme.primary,
                  decoration: InputDecoration(
                    hintText: 'Scrivi una caption…',
                    filled: true,
                    fillColor: AppTheme.surfaceHi,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (sel == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Scegli una foto'),
                                behavior: SnackBarBehavior.floating));
                        return;
                      }
                      AppState.I.addUserLive(
                          sel!,
                          caption.text.trim().isEmpty
                              ? 'Il mio momento 🌙'
                              : caption.text.trim());
                      Navigator.pop(ctx);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Pubblicato nel Live! 🎉'),
                          behavior: SnackBarBehavior.floating));
                    },
                    icon: const Icon(Icons.upload),
                    label: const Text('Pubblica nel Live'),
                  ),
                ),
              ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = AppState.I.city.name;
    final posts = buildLiveFeed(city);
    return Scaffold(
      backgroundColor: Colors.black,
      body: posts.isEmpty
          ? const Center(
              child: Text('Nessuna serata live qui',
                  style: TextStyle(color: Colors.white70)))
          : Stack(children: [
              PageView.builder(
                scrollDirection: Axis.vertical,
                itemCount: posts.length,
                itemBuilder: (_, i) => _LivePage(post: posts[i]),
              ),
              // Header
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 28),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.fiber_manual_record,
                                  color: Colors.white, size: 10),
                              SizedBox(width: 4),
                              Text('LIVE',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                      letterSpacing: 1)),
                            ]),
                      ),
                      const SizedBox(width: 8),
                      Text('· $city',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _addMenu(context),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.add_a_photo,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
    );
  }
}

class _LivePage extends StatefulWidget {
  final LivePost post;
  const _LivePage({required this.post});
  @override
  State<_LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<_LivePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _heart = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _doubleTapLike() {
    final id = widget.post.id;
    if (!AppState.I.isLiked(id)) AppState.I.toggleLike(id);
    _heart.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final e = p.event;
    return GestureDetector(
      onDoubleTap: _doubleTapLike,
      child: Stack(fit: StackFit.expand, children: [
        // Foto (URL o file locale)
        p.imageUrl.isEmpty
            ? Container(
                color: AppTheme.surfaceHi,
                child: const Center(
                    child: Text('📸', style: TextStyle(fontSize: 60))))
            : _feedImage(p.imageUrl),
        // PiP frontale + badge "ADESSO" se è un Real (foto doppia BeReal)
        if (p.isReal) ...[
          Positioned(
            top: 70,
            left: 14,
            child: Container(
              width: 104,
              height: 142,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4), blurRadius: 8)
                ],
              ),
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: _feedImage(p.frontImageUrl!)),
            ),
          ),
          Positioned(
            top: 70,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('● ADESSO',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800)),
            ),
          ),
        ],
        // Scrim
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x55000000),
                Colors.transparent,
                Color(0x99000000),
                Color(0xDD000000)
              ],
              stops: [0, 0.4, 0.75, 1],
            ),
          ),
        ),
        // Cuore animato al doppio tap
        Center(
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.4, end: 1.4).animate(
                CurvedAnimation(parent: _heart, curve: Curves.easeOutBack)),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.9, end: 0).animate(
                  CurvedAnimation(
                      parent: _heart, curve: const Interval(0.4, 1))),
              child: const Icon(Icons.favorite, color: Colors.white, size: 110),
            ),
          ),
        ),
        // Rail azioni a destra
        Positioned(
          right: 12,
          bottom: 120,
          child: AnimatedBuilder(
            animation: AppState.I,
            builder: (context, _) {
              final liked = AppState.I.isLiked(p.id);
              final likes = p.baseLikes + (liked ? 1 : 0);
              final nComments =
                  p.comments + AppState.I.liveComments(p.id).length;
              return Column(children: [
                _AuthorBubble(post: p),
                const SizedBox(height: 20),
                _action(liked ? Icons.favorite : Icons.favorite_border,
                    _fmt(likes), () => AppState.I.toggleLike(p.id),
                    color: liked ? Colors.red : Colors.white),
                const SizedBox(height: 18),
                _action(
                    Icons.mode_comment, '$nComments', () => _comments(context)),
                const SizedBox(height: 18),
                _action(Icons.send, 'Invia', () => _share(context)),
                const SizedBox(height: 18),
                _action(Icons.bookmark_border, 'Salva', () {
                  if (e != null) {
                    AppState.I.toggleSaved(e.id);
                    _toast('Salvato nei preferiti');
                  }
                }),
              ]);
            },
          ),
        ),
        // Info in basso a sinistra
        Positioned(
          left: 16,
          right: 80,
          bottom: 110,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('@${p.authorNick}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
            const SizedBox(height: 6),
            Text(p.caption,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.3)),
            const SizedBox(height: 10),
            if (e != null)
              GestureDetector(
                onTap: () => context.push('/event', extra: e),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(30)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(e.category.emoji),
                    const SizedBox(width: 6),
                    Flexible(
                        child: Text('${e.title} · ${e.venueName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13))),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right,
                        color: Colors.white, size: 18),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

  void _comments(BuildContext context) {
    final ctrl = TextEditingController();
    const demo = [
      ('giulia_sea', '🙂', 'Ci vediamo lì! 🙌'),
      ('matt_exe', '🧑🏻', 'Top 🔥'),
      ('chiara_k', '👩🏽', 'A che ora?'),
      ('luca_boat', '👨🏻', 'Salvato 🔖'),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final mine = AppState.I.liveComments(widget.post.id);
          return Padding(
            padding: EdgeInsets.fromLTRB(
                18, 14, 18, MediaQuery.of(ctx).viewInsets.bottom + 16),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                      child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                              color: AppTheme.surfaceHi,
                              borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 12),
                  Text('${demo.length + mine.length} commenti',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(ctx).size.height * 0.42),
                    child: ListView(shrinkWrap: true, children: [
                      for (final c in demo) _commentRow(c.$2, '@${c.$1}', c.$3),
                      for (final t in mine.reversed)
                        _commentRow(
                            AppState.I.avatarEmoji.isEmpty
                                ? '🙂'
                                : AppState.I.avatarEmoji,
                            '@${AppState.I.username.isEmpty ? "tu" : AppState.I.username}',
                            t),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                            color: AppTheme.surfaceHi,
                            borderRadius: BorderRadius.circular(24)),
                        child: TextField(
                          controller: ctrl,
                          cursorColor: AppTheme.primary,
                          onSubmitted: (_) {},
                          decoration: const InputDecoration(
                              hintText: 'Aggiungi un commento…',
                              border: InputBorder.none,
                              isCollapsed: true,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 13)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        final t = ctrl.text.trim();
                        if (t.isEmpty) return;
                        AppState.I.addLiveComment(widget.post.id, t);
                        ctrl.clear();
                        setSheet(() {});
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: AppTheme.sea),
                            shape: BoxShape.circle),
                        child: const Icon(Icons.send,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ]),
                ]),
          );
        },
      ),
    );
  }

  Widget _commentRow(String emoji, String who, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.surfaceHi,
              child: Text(emoji, style: const TextStyle(fontSize: 16))),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(who,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              Text(text, style: const TextStyle(fontSize: 14)),
            ]),
          ),
          const Icon(Icons.favorite_border,
              size: 16, color: AppTheme.textMuted),
        ]),
      );

  void _share(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Condividi con',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 14),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: demoPeople.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) {
                    final pe = demoPeople[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _toast('Inviato a ${pe.name} ✓');
                      },
                      child: SizedBox(
                        width: 60,
                        child: Column(children: [
                          ClipOval(
                              child: Image.network(pe.photo,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  cacheWidth: 112,
                                  errorBuilder: (_, __, ___) => Container(
                                      width: 56,
                                      height: 56,
                                      color: AppTheme.surfaceHi))),
                          const SizedBox(height: 4),
                          Text(pe.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 28),
              Row(children: [
                _shareOpt(Icons.link, 'Copia link', () {
                  Navigator.pop(ctx);
                  _toast('Link copiato');
                }),
                _shareOpt(Icons.chat, 'WhatsApp', () {
                  Navigator.pop(ctx);
                  _toast('Apro WhatsApp…');
                }),
                _shareOpt(Icons.camera_alt, 'Storie', () {
                  Navigator.pop(ctx);
                  _toast('Aggiunto alle storie');
                }),
                _shareOpt(Icons.more_horiz, 'Altro', () {
                  Navigator.pop(ctx);
                  _toast('Condividi…');
                }),
              ]),
            ]),
      ),
    );
  }

  Widget _shareOpt(IconData icon, String label, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: const BoxDecoration(
                  color: AppTheme.surfaceHi, shape: BoxShape.circle),
              child: Icon(icon, color: AppTheme.navy),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11)),
          ]),
        ),
      );

  static String _fmt(int n) => n >= 1000
      ? '${(n / 1000).toStringAsFixed(1).replaceAll('.0', '')}k'
      : '$n';

  Widget _action(IconData icon, String label, VoidCallback onTap,
          {Color color = Colors.white}) =>
      GestureDetector(
        onTap: onTap,
        child: Column(children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ]),
      );
}

class _AuthorBubble extends StatelessWidget {
  final LivePost post;
  const _AuthorBubble({required this.post});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: post.authorId == null
          ? null
          : () => context.push('/person', extra: post.authorId),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2)),
          child: ClipOval(
            child: post.authorPhoto.isEmpty
                ? Container(
                    color: AppTheme.rose,
                    alignment: Alignment.center,
                    child: Text(post.authorEmoji,
                        style: const TextStyle(fontSize: 22)))
                : (post.authorPhoto.startsWith('http')
                    ? Image.network(post.authorPhoto,
                        fit: BoxFit.cover,
                        cacheWidth: 96,
                        errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.rose,
                            alignment: Alignment.center,
                            child: Text(post.authorEmoji,
                                style: const TextStyle(fontSize: 22))))
                    : Image.file(File(post.authorPhoto),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.rose,
                            alignment: Alignment.center,
                            child: Text(post.authorEmoji,
                                style: const TextStyle(fontSize: 22))))),
          ),
        ),
        Positioned(
          bottom: -8,
          left: 14,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
                color: AppTheme.primary, shape: BoxShape.circle),
            child: const Icon(Icons.add, color: Colors.white, size: 16),
          ),
        ),
      ]),
    );
  }
}

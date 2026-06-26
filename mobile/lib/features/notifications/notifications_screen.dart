import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/animations.dart';

class _Notif {
  final String emoji;
  final List<Color> colors;
  final String title;
  final String body;
  final String time;
  const _Notif(this.emoji, this.colors, this.title, this.body, this.time);
}

const _demoItems = <_Notif>[
  _Notif('🔥', AppTheme.coralPink, 'Serata in tendenza', 'Opening Season al Rooftop Etna sta esplodendo', 'adesso'),
  _Notif('👥', AppTheme.sea, 'Nuovo privé vicino a te', 'Sara cerca gente per la barca al tramonto', '12 min'),
  _Notif('🎟️', AppTheme.coralPink, 'Biglietto confermato', 'Il tuo ingresso è pronto nel profilo', '1 h'),
  _Notif('❤️', AppTheme.sea, 'Tornano i tuoi salvati', 'Beach Party al Tramonto è stasera', '3 h'),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => AppState.I.markNotifsRead());
  }

  @override
  Widget build(BuildContext context) {
    final live = AppState.I.notifications
        .map((n) => _Notif(n.emoji, AppTheme.coralPink, n.title, n.body, n.time))
        .toList();
    final items = [...live, ..._demoItems];
    return Scaffold(
      appBar: AppBar(title: const Text('Notifiche', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final n = items[i];
          return FadeInUp(
            delayMs: i * 50,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: Decos.card(radius: R.md),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 42, height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      gradient: LinearGradient(colors: n.colors), borderRadius: BorderRadius.circular(12)),
                  child: Text(n.emoji, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(n.body, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  ]),
                ),
                const SizedBox(width: 8),
                Text(n.time, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

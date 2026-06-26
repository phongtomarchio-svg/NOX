import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/animations.dart';
import 'chat_data.dart';

/// Lista chat stile WhatsApp: persone ordinate per distanza dal nostro posto,
/// con filtro "Vicino a te" (entro 5 km) oppure "Ovunque".
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  bool _onlyNearby = false; // di default mostra tutti, vicini e lontani

  @override
  Widget build(BuildContext context) {
    final people = _onlyNearby ? demoPeople.where((p) => p.isNearby).toList() : demoPeople;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () => context.push('/add-contact'),
            icon: const Icon(Icons.person_add_alt),
            tooltip: 'Aggiungi per nickname',
          ),
          IconButton(
            onPressed: () => context.push('/group/new'),
            icon: const Icon(Icons.group_add),
            tooltip: 'Nuovo gruppo',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            if (AppState.I.groups.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 0, 18, 8),
                child: Text('I tuoi gruppi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              ...AppState.I.groups.map((g) => ListTile(
                    onTap: () => context.push('/group', extra: g.id),
                    leading: Container(
                      width: 48, height: 48, alignment: Alignment.center,
                      decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.sea), shape: BoxShape.circle),
                      child: const Icon(Icons.groups, color: Colors.white),
                    ),
                    title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${g.memberIds.length + 1} membri', style: const TextStyle(fontSize: 12)),
                  )),
              const Divider(height: 24),
            ],
            // Toggle Vicino a te / Ovunque
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Row(children: [
                _seg('📍 Vicino a te', _onlyNearby, () => setState(() => _onlyNearby = true)),
                const SizedBox(width: 8),
                _seg('🌍 Ovunque', !_onlyNearby, () => setState(() => _onlyNearby = false)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(
                _onlyNearby
                    ? '${people.length} persone entro 5 km da ${AppState.I.city.name}'
                    : '${people.length} persone, vicine e lontane',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            ...people.asMap().entries.map((e) {
              final p = e.value;
              final last = AppState.I.lastMessage(p.id);
              return FadeInUp(
                delayMs: e.key * 40,
                child: _PersonTile(person: p, last: last,
                    onTap: () => context.push('/chat', extra: p.id)),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _seg(String text, bool sel, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: sel ? const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]) : null,
            color: sel ? null : AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: sel ? null : Border.all(color: AppTheme.surfaceHi),
          ),
          child: Text(text,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: sel ? Colors.white : AppTheme.textMuted)),
        ),
      );
}

class _PersonTile extends StatelessWidget {
  final ChatPerson person;
  final ChatMessage? last;
  final VoidCallback onTap;
  const _PersonTile({required this.person, required this.last, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(children: [
          GestureDetector(
            onTap: () => context.push('/person', extra: person.id),
            child: _Avatar(person: person),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('${person.name}, ${person.age}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: AppTheme.surfaceCool, borderRadius: BorderRadius.circular(20)),
                  child: Text('📍 ${person.distanceLabel}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.navy)),
                ),
              ]),
              const SizedBox(height: 3),
              Text(last?.text ?? person.bio,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13,
                      fontStyle: last == null ? FontStyle.italic : FontStyle.normal)),
            ]),
          ),
          if (last != null) ...[
            const SizedBox(width: 8),
            Text(last!.time, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
          ],
        ]),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final ChatPerson person;
  const _Avatar({required this.person});
  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      ClipOval(
        child: Image.network(person.photo, width: 52, height: 52, fit: BoxFit.cover,
            cacheWidth: 104,
            errorBuilder: (_, __, ___) => Container(
                  width: 52, height: 52, alignment: Alignment.center,
                  decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.coralPink), shape: BoxShape.circle),
                  child: Text(person.emoji, style: const TextStyle(fontSize: 26)),
                )),
      ),
      if (person.online)
        Positioned(
          right: 1, bottom: 1,
          child: Container(
            width: 14, height: 14,
            decoration: BoxDecoration(
              color: const Color(0xFF2BB673),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.bg, width: 2.5),
            ),
          ),
        ),
    ]);
  }
}

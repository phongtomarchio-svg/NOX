import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import 'chat_data.dart';

/// Aggiungi una persona cercandola dal nickname (@username).
class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});
  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _ctrl = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = searchPeople(_q);
    return Scaffold(
      appBar: AppBar(title: const Text('Aggiungi persona')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const Text('@', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textMuted)),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  autofocus: true,
                  autocorrect: false,
                  cursorColor: AppTheme.primary,
                  onChanged: (v) => setState(() => _q = v),
                  decoration: const InputDecoration(
                    hintText: 'nickname (es. sofia_ct)',
                    border: InputBorder.none, isCollapsed: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (_q.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() { _ctrl.clear(); _q = ''; }),
                  child: const Icon(Icons.close, size: 18, color: AppTheme.textMuted),
                ),
            ]),
          ),
        ),
        Expanded(child: _body(results)),
      ]),
    );
  }

  Widget _body(List<ChatPerson> results) {
    if (_q.trim().isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('🔎', style: TextStyle(fontSize: 44)),
            SizedBox(height: 10),
            Text('Cerca un amico dal suo nickname\ne inizia a chattare',
                textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted)),
          ]),
        ),
      );
    }
    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🤷', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 10),
            Text('Nessuno con "@${_q.trim()}"', style: const TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invito inviato 📨'), behavior: SnackBarBehavior.floating)),
              icon: const Icon(Icons.send),
              label: const Text('Invita un amico'),
            ),
          ]),
        ),
      );
    }
    return ListView(
      children: results.map((p) => ListTile(
            onTap: () => context.push('/person', extra: p.id),
            leading: ClipOval(
              child: Image.network(p.photo, width: 48, height: 48, fit: BoxFit.cover, cacheWidth: 96,
                  errorBuilder: (_, __, ___) => Container(
                        width: 48, height: 48, alignment: Alignment.center,
                        decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.coralPink), shape: BoxShape.circle),
                        child: Text(p.emoji, style: const TextStyle(fontSize: 24)))),
            ),
            title: Text('${p.name}, ${p.age}', style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('@${p.nick} · 📍 ${p.distanceLabel}', style: const TextStyle(fontSize: 12)),
            trailing: FilledButton(
              onPressed: () => context.push('/chat', extra: p.id),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
              child: const Text('Scrivi'),
            ),
          )).toList(),
    );
  }
}

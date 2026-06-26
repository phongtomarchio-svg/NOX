import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import 'chat_data.dart';

/// Crea un nuovo gruppo: nome + selezione persone vicine.
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});
  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _name = TextEditingController();
  final Set<String> _selected = {};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() {
    if (_name.text.trim().isEmpty || _selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Dai un nome e scegli almeno una persona'), behavior: SnackBarBehavior.floating));
      return;
    }
    final g = AppState.I.createGroup(_name.text.trim(), _selected.toList());
    context.pop();
    context.push('/group', extra: g.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuovo gruppo')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: TextField(
            controller: _name,
            cursorColor: AppTheme.primary,
            decoration: InputDecoration(
              hintText: 'Nome del gruppo (es. Sabato sera 🍹)',
              prefixIcon: const Icon(Icons.groups),
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
          child: Row(children: [
            const Text('Aggiungi persone', style: TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('${_selected.length} selezionate', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          ]),
        ),
        Expanded(
          child: ListView(
            children: demoPeople.map((p) {
              final sel = _selected.contains(p.id);
              return CheckboxListTile(
                value: sel,
                onChanged: (_) => setState(() => sel ? _selected.remove(p.id) : _selected.add(p.id)),
                activeColor: AppTheme.primary,
                secondary: ClipOval(
                  child: Image.network(p.photo, width: 44, height: 44, fit: BoxFit.cover, cacheWidth: 88,
                      errorBuilder: (_, __, ___) => Container(
                            width: 44, height: 44, alignment: Alignment.center,
                            decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.coralPink), shape: BoxShape.circle),
                            child: Text(p.emoji, style: const TextStyle(fontSize: 22)))),
                ),
                title: Text('${p.name}, ${p.age}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('📍 ${p.distanceLabel} da te', style: const TextStyle(fontSize: 12)),
              );
            }).toList(),
          ),
        ),
      ]),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
        decoration: const BoxDecoration(
          color: AppTheme.surface, border: Border(top: BorderSide(color: Color(0x14000000)))),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.check),
            label: Text(_selected.isEmpty ? 'Crea gruppo' : 'Crea gruppo (${_selected.length})'),
          ),
        ),
      ),
    );
  }
}

/// Chat di gruppo.
class GroupChatScreen extends StatefulWidget {
  final String groupId;
  const GroupChatScreen({super.key, required this.groupId});
  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    AppState.I.sendGroupMessage(widget.groupId, t);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final g = AppState.I.groupById(widget.groupId);
    if (g == null) return const Scaffold(body: Center(child: Text('Gruppo non trovato')));
    final members = g.memberIds.map((id) => personById(id).name).join(', ');
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(g.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text('Tu, $members', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: AnimatedBuilder(
            animation: AppState.I,
            builder: (context, _) {
              final msgs = g.messages;
              if (msgs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('👋', style: TextStyle(fontSize: 44)),
                      const SizedBox(height: 8),
                      Text('Hai creato "${g.name}". Scrivi il primo messaggio!',
                          textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textMuted)),
                    ]),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: msgs.length,
                itemBuilder: (_, i) {
                  final m = msgs[i];
                  return Align(
                    alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
                      decoration: BoxDecoration(
                        color: m.mine ? AppTheme.primary : AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(m.text, style: TextStyle(color: m.mine ? Colors.white : AppTheme.text)),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 12),
          decoration: const BoxDecoration(
            color: AppTheme.surface, border: Border(top: BorderSide(color: Color(0x14000000)))),
          child: Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: AppTheme.surfaceHi, borderRadius: BorderRadius.circular(24)),
                child: TextField(
                  controller: _ctrl,
                  cursorColor: AppTheme.primary,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(
                    hintText: 'Messaggio al gruppo…', border: InputBorder.none, isCollapsed: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 13)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _send,
              child: Container(
                width: 46, height: 46,
                decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.sea), shape: BoxShape.circle),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

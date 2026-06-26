import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import 'chat_data.dart';

/// Conversazione 1-a-1 stile WhatsApp.
class ChatThreadScreen extends StatefulWidget {
  final String personId;
  const ChatThreadScreen({super.key, required this.personId});
  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  ChatPerson get _p => personById(widget.personId);

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    AppState.I.sendMessage(widget.personId, text);
    _ctrl.clear();
    _scrollDown();
    // Risposta automatica (demo) + notifica in-app.
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final reply = _autoReply(text);
      AppState.I.receiveMessage(widget.personId, reply);
      AppState.I.pushNotif('${_p.name} ti ha risposto', reply, emoji: '💬');
      _scrollDown();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('💬 ${_p.name}: $reply'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
    });
  }

  String _autoReply(String _) {
    const replies = [
      'Perfetto! A che ora ci vediamo? 😄',
      'Bella idea, ci sto!',
      'Sono a ${0} m da te, ci sentiamo tra poco 📍',
      'Top, mando la posizione del locale 🍹',
      'Haha mi piaci, andiamo!',
    ];
    return replies[DateTime.now().second % replies.length].replaceAll('0', '${_p.distanceM}');
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => context.push('/person', extra: widget.personId),
          behavior: HitTestBehavior.opaque,
          child: Row(children: [
            ClipOval(
              child: Image.network(_p.photo, width: 38, height: 38, fit: BoxFit.cover,
                  cacheWidth: 76,
                  errorBuilder: (_, __, ___) => Container(
                        width: 38, height: 38, alignment: Alignment.center,
                        decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.coralPink), shape: BoxShape.circle),
                        child: Text(_p.emoji, style: const TextStyle(fontSize: 20)),
                      )),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('${_p.name}, ${_p.age}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(_p.online ? 'online · ${_p.distanceLabel} da te' : '${_p.distanceLabel} da te',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ]),
          ]),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/person', extra: widget.personId),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: AnimatedBuilder(
            animation: AppState.I,
            builder: (context, _) {
              final msgs = AppState.I.thread(widget.personId);
              if (msgs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_p.emoji, style: const TextStyle(fontSize: 44)),
                      const SizedBox(height: 10),
                      Text('Scrivi a ${_p.name} — è a ${_p.distanceLabel} da te',
                          textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textMuted)),
                    ]),
                  ),
                );
              }
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                itemCount: msgs.length,
                itemBuilder: (_, i) => _Bubble(msg: msgs[i]),
              );
            },
          ),
        ),
        _InputBar(controller: _ctrl, onSend: _send),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  const _Bubble({required this.msg});
  @override
  Widget build(BuildContext context) {
    final mine = msg.mine;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
        decoration: BoxDecoration(
          color: mine ? AppTheme.primary : AppTheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(msg.text, style: TextStyle(color: mine ? Colors.white : AppTheme.text, height: 1.3)),
          const SizedBox(height: 2),
          Text(msg.time, style: TextStyle(fontSize: 10, color: mine ? Colors.white70 : AppTheme.textMuted)),
        ]),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  const _InputBar({required this.controller, required this.onSend});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 12),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: Color(0x14000000))),
      ),
      child: Row(children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppTheme.surfaceHi, borderRadius: BorderRadius.circular(24)),
            child: TextField(
              controller: controller,
              cursorColor: AppTheme.primary,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: const InputDecoration(
                hintText: 'Messaggio…',
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onSend,
          child: Container(
            width: 46, height: 46,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: AppTheme.sea),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.send, color: Colors.white, size: 20),
          ),
        ),
      ]),
    );
  }
}

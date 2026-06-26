import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/app_state.dart';
import '../../services/auth_service.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../events/create_event_screen.dart';

/// Profilo utente: dati, biglietti acquistati, preferiti, preferenze, logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: AppState.I,
        builder: (context, _) {
          final s = AppState.I;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const SizedBox(height: 8),
              // Header stile Instagram: avatar + statistiche
              Row(children: [
                GestureDetector(
                  onTap: () => _pickAvatar(context),
                  child: Stack(children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: AppTheme.sunset),
                          shape: BoxShape.circle),
                      child: _avatarInner(s, 82),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.bg, width: 2)),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 13),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(width: 8),
                Expanded(child: _stat('${s.posts.length}', 'Post')),
                Expanded(child: _stat(_fmtCount(s.followers), 'Follower')),
                Expanded(child: _stat(_fmtCount(s.following), 'Seguiti')),
              ]),
              const SizedBox(height: 14),
              Text(s.userName,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              Text(
                  '@${s.username.isNotEmpty ? s.username : s.userName.toLowerCase()}',
                  style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                  '${s.birthDate.isNotEmpty ? s.birthDate : '${s.age} anni'} · ${s.gender == 'F' ? 'Donna' : 'Uomo'} · ${s.city.name}',
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                if (s.phoneVerified) _badge('📱 Telefono verificato'),
                if (s.verified) _badge('✅ Verificato'),
                _badge('💶 Budget €${s.budget}'),
              ]),
              if (s.interests.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: s.interests.map((it) => _badge('🎯 $it')).toList(),
                ),
              ],
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _editProfile(context),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Modifica profilo'),
                  ),
                ),
                const SizedBox(width: 10),
                _iconBtn(
                    Icons.ios_share,
                    () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Profilo condiviso'),
                            behavior: SnackBarBehavior.floating))),
              ]),
              const SizedBox(height: 18),
              // Classifica città
              GestureDetector(
                onTap: () => context.push('/leaderboard'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: Decos.card(),
                  child: Row(children: [
                    const Text('🏆', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Classifica città',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                            Text('Scala la classifica di ${s.city.name}',
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 12)),
                          ]),
                    ),
                    const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                  ]),
                ),
              ),
              const SizedBox(height: 10),
              // Pubblica serata (PR) — protetta da ruolo
              GestureDetector(
                onTap: () => goPublishEvent(context),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: Decos.card(),
                  child: Row(children: [
                    const Text('📢', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.isPr ? 'Pubblica una serata' : 'Diventa PR',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                s.isPr
                                    ? 'Sei ${s.isAdmin ? "Admin (CEO)" : "PR"} · pubblica nel feed'
                                    : 'Serve un codice PR autorizzato',
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 12)),
                          ]),
                    ),
                    Icon(s.isPr ? Icons.chevron_right : Icons.lock_outline,
                        color: AppTheme.textMuted),
                  ]),
                ),
              ),
              const SizedBox(height: 20),

              // Le mie foto
              Row(children: [
                const _SectionTitle('📸 Le mie foto'),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _publishPhoto(context),
                  icon: const Icon(Icons.add_a_photo, size: 18),
                  label: const Text('Pubblica'),
                ),
              ]),
              _photoGrid(context, s),
              const SizedBox(height: 18),

              // I miei biglietti
              const _SectionTitle('🎟️ I miei biglietti'),
              if (s.tickets.isEmpty)
                _emptyBox(
                    'Nessun biglietto ancora. Scegli un evento e compra il tuo ingresso.')
              else
                ...s.tickets.map((t) => _ticketCard(context, t)),

              if (s.reservations.isNotEmpty) ...[
                const SizedBox(height: 18),
                const _SectionTitle('🍽️ Prenotazioni'),
                ...s.reservations.map(_reservationCard),
              ],

              const SizedBox(height: 18),
              const _SectionTitle('❤️ Preferiti'),
              _statRow(
                  '${s.saved.length} eventi salvati · ${s.joinedPrives.length} privé'),

              const SizedBox(height: 18),
              const _SectionTitle('⚙️ Preferenze'),
              _tile(Icons.music_note, 'Musica preferita', 'House, Latin'),
              _tile(Icons.euro, 'Budget serata', '€20–60'),
              _tile(Icons.verified_user, 'Verifica', 'Email verificata'),

              const SizedBox(height: 22),
              OutlinedButton.icon(
                onPressed: () async {
                  await AuthService.instance.signOut();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Esci'),
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text('Nightlife · versione 1.1',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  Widget _ticketCard(BuildContext context, TicketOrder t) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: R.rmd,
          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
          boxShadow: Shadows.soft,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppTheme.coralPink),
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.confirmation_num, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.eventTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${t.tier} ×${t.qty} · ${t.venueName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              const SizedBox(height: 2),
              Text('€${t.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12)),
            ]),
          ),
          const SizedBox(width: 8),
          // Pulsante QR sempre disponibile
          GestureDetector(
            onTap: () => _showTicketQr(context, t),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppTheme.sea),
                borderRadius: R.rsm,
              ),
              child: const Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.qr_code_2, color: Colors.white, size: 22),
                Text('QR',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ]),
      );

  void _showTicketQr(BuildContext context, TicketOrder t) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t.eventTitle,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('${t.tier} ×${t.qty} · ${t.venueName}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: Shadows.soft),
            child: Column(children: [
              QrImageView(
                data: 'NIGHTLIFE|${t.code}|${t.venueName}|x${t.qty}',
                version: QrVersions.auto,
                size: 200,
                eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square, color: AppTheme.navy),
                dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppTheme.navy),
              ),
              const SizedBox(height: 10),
              Text(t.code,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: AppTheme.navy)),
              const Text('Mostra il QR all\'ingresso',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _avatarInner(AppState s, double size) {
    if (s.avatarPhoto.isNotEmpty) {
      final isRemote = s.avatarPhoto.startsWith('http');
      return ClipOval(
        child: isRemote
            ? Image.network(s.avatarPhoto,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: 200,
                errorBuilder: (_, __, ___) => _initialCircle(s, size))
            : Image.file(File(s.avatarPhoto),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _initialCircle(s, size)),
      );
    }
    if (s.avatarEmoji.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration:
            const BoxDecoration(color: AppTheme.bg, shape: BoxShape.circle),
        child: Text(s.avatarEmoji, style: TextStyle(fontSize: size * 0.5)),
      );
    }
    return _initialCircle(s, size);
  }

  Widget _initialCircle(AppState s, double size) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            gradient: LinearGradient(colors: AppTheme.coralPink),
            shape: BoxShape.circle),
        child: Text(s.userName.isNotEmpty ? s.userName[0].toUpperCase() : '?',
            style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
      );

  void _pickAvatar(BuildContext context) {
    const emojis = ['😎', '🥳', '🍹', '🌅', '🪩', '⛵', '🏖️', '🔥'];
    const photos = [
      'photo-1500648767791-00dcc994a43e',
      'photo-1494790108377-be9c29b29330',
      'photo-1506794778202-cad84cf45f1d',
      'photo-1534528741775-53994a69daeb',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Foto profilo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              const Text('Scegli una foto',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      fontSize: 12)),
              const SizedBox(height: 10),
              Row(
                  children: photos.map((p) {
                final url =
                    'https://images.unsplash.com/$p?auto=format&fit=crop&w=200&q=70';
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                    onTap: () {
                      AppState.I.setAvatarPhoto(url);
                      Navigator.pop(ctx);
                    },
                    child: ClipOval(
                        child: Image.network(url,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            cacheWidth: 120)),
                  ),
                );
              }).toList()),
              const SizedBox(height: 18),
              const Text('Oppure un\'emoji',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      fontSize: 12)),
              const SizedBox(height: 10),
              Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: emojis
                      .map((e) => GestureDetector(
                            onTap: () {
                              AppState.I.setAvatarEmoji(e);
                              Navigator.pop(ctx);
                            },
                            child: Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(14)),
                              child:
                                  Text(e, style: const TextStyle(fontSize: 26)),
                            ),
                          ))
                      .toList()),
            ]),
      ),
    );
  }

  Widget _stat(String value, String label) => Expanded(
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.navy)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ]),
      );

  Widget _iconBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: R.rmd,
            border: Border.all(color: AppTheme.navy.withValues(alpha: 0.1)),
          ),
          child: Icon(icon, size: 20, color: AppTheme.navy),
        ),
      );

  static String _fmtCount(int n) => n >= 1000
      ? '${(n / 1000).toStringAsFixed(1).replaceAll('.0', '')}k'
      : '$n';

  Widget _photoGrid(BuildContext context, AppState s) {
    if (s.posts.isEmpty) {
      return GestureDetector(
        onTap: () => _publishPhoto(context),
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.surfaceHi),
          ),
          child: const Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add_a_photo, color: AppTheme.textMuted),
              SizedBox(height: 6),
              Text('Pubblica la tua prima foto',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            ]),
          ),
        ),
      );
    }
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: s.posts
          .map((url) => GestureDetector(
                onLongPress: () => s.removePost(url),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(url,
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      errorBuilder: (_, __, ___) =>
                          Container(color: AppTheme.surfaceHi)),
                ),
              ))
          .toList(),
    );
  }

  void _publishPhoto(BuildContext context) {
    const photos = [
      'photo-1566737236500-c8ac43014a67',
      'photo-1507525428034-b723cf961d3e',
      'photo-1492684223066-81342ee5ff30',
      'photo-1505228395891-9a51e7e86bf6',
      'photo-1551024709-8f23befc6f87',
      'photo-1470229722913-7c0e2dbbafd3',
      'photo-1516450360452-9312f5e86fc7',
      'photo-1502933691298-84fc14542831',
      'photo-1514362545857-3bc16c4c7d1b',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pubblica una foto',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Scegli uno scatto dalle tue serate',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: photos.map((p) {
                  final url =
                      'https://images.unsplash.com/$p?auto=format&fit=crop&w=400&q=70';
                  return GestureDetector(
                    onTap: () {
                      AppState.I.addPost(url);
                      Navigator.pop(ctx);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(url,
                          fit: BoxFit.cover,
                          cacheWidth: 240,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppTheme.surfaceHi)),
                    ),
                  );
                }).toList(),
              ),
            ]),
      ),
    );
  }

  Widget _badge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: AppTheme.surfaceCool,
            borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.navy)),
      );

  void _editProfile(BuildContext context) {
    final s = AppState.I;
    int age = s.age;
    String gender = s.gender;
    int budget = s.budget;
    bool verified = s.verified;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Modifica profilo',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text(
                    'Influisce sui requisiti dei Privé a cui puoi unirti.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                const SizedBox(height: 16),
                Text('Età: $age anni',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Slider(
                    value: age.toDouble(),
                    min: 18,
                    max: 60,
                    divisions: 42,
                    label: '$age',
                    onChanged: (v) => setSheet(() => age = v.round())),
                const Text('Genere',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(children: [
                  _genderChip(
                      'Uomo', 'M', gender, (g) => setSheet(() => gender = g)),
                  const SizedBox(width: 10),
                  _genderChip(
                      'Donna', 'F', gender, (g) => setSheet(() => gender = g)),
                ]),
                const SizedBox(height: 14),
                Text('Budget serata: €$budget',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Slider(
                    value: budget.toDouble(),
                    min: 0,
                    max: 200,
                    divisions: 20,
                    label: '€$budget',
                    onChanged: (v) => setSheet(() => budget = v.round())),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Profilo verificato'),
                  value: verified,
                  onChanged: (v) => setSheet(() => verified = v),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      s.updateProfile(
                          age: age,
                          gender: gender,
                          budget: budget,
                          verified: verified);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Salva'),
                  ),
                ),
              ]),
        ),
      ),
    );
  }

  Widget _genderChip(String label, String value, String current,
          ValueChanged<String> onTap) =>
      Expanded(
        child: GestureDetector(
          onTap: () => onTap(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: current == value ? AppTheme.primary : AppTheme.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color:
                        current == value ? Colors.white : AppTheme.textMuted)),
          ),
        ),
      );

  Widget _reservationCard(Reservation r) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: R.rmd,
          border: Border.all(color: AppTheme.sky.withValues(alpha: 0.5)),
          boxShadow: Shadows.soft,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppTheme.sea),
                borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.restaurant, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.venueName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${r.people} coperti · ${_fmt(r.dateTime)}',
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              if (r.notes.isNotEmpty)
                Text('Note: ${r.notes}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontStyle: FontStyle.italic)),
            ]),
          ),
          Text(r.code,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
        ]),
      );

  static String _fmt(DateTime d) =>
      '${d.day}/${d.month} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Widget _emptyBox(String text) => Container(
        padding: const EdgeInsets.all(16),
        decoration: Decos.card(radius: R.md),
        child: Text(text, style: const TextStyle(color: AppTheme.textMuted)),
      );

  Widget _statRow(String text) => Container(
        padding: const EdgeInsets.all(16),
        decoration: Decos.card(radius: R.md),
        child: Row(children: [
          const Icon(Icons.favorite, color: AppTheme.rose, size: 20),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _tile(IconData icon, String label, String value) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          tileColor: AppTheme.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: Icon(icon, color: AppTheme.primary),
          title: Text(label),
          trailing:
              Text(value, style: const TextStyle(color: AppTheme.textMuted)),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

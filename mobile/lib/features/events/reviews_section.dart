import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/animations.dart';

/// Una recensione utente.
class Review {
  final String author;
  final int stars;
  final String text;
  final String when;
  const Review(this.author, this.stars, this.text, this.when);
}

/// Recensioni demo per uno spot (variano col seed = id evento).
List<Review> demoReviewsFor(String id) {
  const pool = [
    Review('Giulia', 5, 'Serata top, musica spaccava e staff gentilissimo!', '2 giorni fa'),
    Review('Marco', 4, 'Bel locale, un po\' affollato dopo mezzanotte ma ne vale la pena.', '5 giorni fa'),
    Review('Sara', 5, 'Vista pazzesca e cocktail ottimi. Ci torno di sicuro.', '1 settimana fa'),
    Review('Luca', 4, 'Ottima atmosfera, prezzi onesti. Consigliato.', '2 settimane fa'),
    Review('Chiara', 3, 'Carino ma servizio al bar lento.', '3 settimane fa'),
  ];
  final seed = int.tryParse(id) ?? id.length;
  final n = 3 + (seed % 3); // 3..5 recensioni
  return List.generate(n, (i) => pool[(seed + i) % pool.length]);
}

/// Sezione recensioni con media, lista e possibilità di scriverne una.
class ReviewsSection extends StatefulWidget {
  final String eventId;
  const ReviewsSection({super.key, required this.eventId});
  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  late final List<Review> _reviews = demoReviewsFor(widget.eventId);

  double get _avg => _reviews.isEmpty
      ? 0
      : _reviews.map((r) => r.stars).reduce((a, b) => a + b) / _reviews.length;

  void _add() {
    int stars = 5;
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 22),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Scrivi una recensione', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Row(
              children: List.generate(5, (i) => GestureDetector(
                    onTap: () => setSheet(() => stars = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(i < stars ? Icons.star : Icons.star_border,
                          color: AppTheme.amber, size: 34),
                    ),
                  )),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              maxLines: 3,
              cursorColor: AppTheme.primary,
              decoration: InputDecoration(
                hintText: 'Com\'è andata la serata?',
                filled: true,
                fillColor: AppTheme.surfaceHi,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  setState(() => _reviews.insert(0,
                      Review(AppState.I.userName, stars, ctrl.text.trim().isEmpty ? 'Consigliato!' : ctrl.text.trim(), 'Adesso')));
                  Navigator.pop(ctx);
                },
                child: const Text('Pubblica'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Text('Recensioni', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const Spacer(),
          TextButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.rate_review, size: 18),
            label: const Text('Scrivi'),
          ),
        ]),
        const SizedBox(height: 8),
        // Riepilogo stile Google
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Column(children: [
              Text(_avg.toStringAsFixed(1), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppTheme.navy)),
              Row(children: List.generate(5, (i) => Icon(
                    i < _avg.round() ? Icons.star : Icons.star_border, color: AppTheme.amber, size: 14))),
            ]),
            const SizedBox(width: 18),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  _GoogleG(),
                  SizedBox(width: 6),
                  Text('Recensioni Google', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ]),
                const SizedBox(height: 6),
                Text('${_reviews.length} recensioni · aggiornate di recente',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        ..._reviews.asMap().entries.map((e) => FadeInUp(
              delayMs: e.key * 50,
              child: _ReviewCard(e.value),
            )),
      ],
    );
  }
}

/// Piccolo glifo "G" multicolore in stile Google.
class _GoogleG extends StatelessWidget {
  const _GoogleG();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20, height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x22000000)),
      ),
      child: ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          colors: [Color(0xFF4285F4), Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853)],
        ).createShader(r),
        child: const Text('G', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white)),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review r;
  const _ReviewCard(this.r);
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(gradient: LinearGradient(colors: AppTheme.sunset), shape: BoxShape.circle),
            child: Text(r.author.isNotEmpty ? r.author[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.author, style: const TextStyle(fontWeight: FontWeight.w700)),
            Row(children: List.generate(5, (i) => Icon(
                  i < r.stars ? Icons.star : Icons.star_border,
                  color: AppTheme.amber, size: 13))),
          ]),
          const Spacer(),
          Text(r.when, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
        ]),
        const SizedBox(height: 8),
        Text(r.text, style: const TextStyle(height: 1.35)),
      ]),
    );
  }
}

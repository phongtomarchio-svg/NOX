// Seed one-shot di Firestore con i locali demo reali (riusa demoEvents).
//
// Uso (richiede regole Firestore con scrittura aperta TEMPORANEA):
//   flutter test test/seed_firestore_test.dart \
//     --dart-define=FIREBASE_PROJECT_ID=il-tuo-id \
//     --dart-define=FIREBASE_API_KEY=la-tua-web-api-key
//
// Carica ogni evento come documento con id = event.id nella collezione `locali`.
// Dopo il seed rimetti le regole in sola lettura.
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nightlife/core/config.dart';
import 'package:nightlife/data/demo_data.dart';
import 'package:nightlife/models/category.dart';
import 'package:nightlife/models/event.dart';

void main() {
  test('seed Firestore con i locali demo', () async {
    expect(AppConfig.useFirestore, isTrue,
        reason: 'Passa FIREBASE_PROJECT_ID e FIREBASE_API_KEY via --dart-define');

    const base = 'https://firestore.googleapis.com/v1/projects/'
        '${AppConfig.firebaseProjectId}/databases/(default)/documents/'
        '${AppConfig.firestoreCollection}';

    var ok = 0;
    for (final e in demoEvents) {
      final uri = Uri.parse('$base/${Uri.encodeComponent(e.id)}')
          .replace(queryParameters: {'key': AppConfig.firebaseApiKey});
      final res = await http.patch(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fields': _toFields(e)}),
      );
      if (res.statusCode < 400) {
        ok++;
      } else {
        // ignore: avoid_print
        print('KO ${e.id} (${res.statusCode}): ${res.body}');
      }
    }
    // ignore: avoid_print
    print('Caricati $ok/${demoEvents.length} locali su Firestore.');
    expect(ok, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 3)));
}

/// NightEvent → mappa di campi tipizzati Firestore.
Map<String, dynamic> _toFields(NightEvent e) {
  final f = <String, dynamic>{
    'title': {'stringValue': e.title},
    'venueName': {'stringValue': e.venueName},
    'category': {'stringValue': e.category.key},
    'eventType': {'stringValue': e.eventType},
    'nightScore': {'integerValue': e.nightScore.toString()},
    'rating': {'doubleValue': e.rating},
    'prConfirmed': {'booleanValue': e.prConfirmed},
    'city': {'stringValue': e.city},
    'address': {'stringValue': addressOf(e)},
    'targetAge': {'stringValue': e.targetAge},
    'ageBand': {'stringValue': e.ageBand},
    'spesa': {'stringValue': e.spesa},
    'crowd': {'stringValue': e.crowd},
  };
  if (e.musicType != null) f['musicType'] = {'stringValue': e.musicType};
  if (e.imageUrl != null) f['imageUrl'] = {'stringValue': e.imageUrl};
  if (e.priceMin != null) f['priceMin'] = {'integerValue': e.priceMin.toString()};
  if (e.priceMax != null) f['priceMax'] = {'integerValue': e.priceMax.toString()};
  if (e.lat != null) f['lat'] = {'doubleValue': e.lat};
  if (e.lng != null) f['lng'] = {'doubleValue': e.lng};
  return f;
}

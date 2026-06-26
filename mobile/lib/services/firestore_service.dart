import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config.dart';
import '../models/category.dart';
import '../models/event.dart';

/// Legge i locali da Cloud Firestore tramite REST API (nessun pod nativo).
///
/// Endpoint: GET .../documents/{collection}?key={API_KEY}
/// Rules consigliate (lettura pubblica):
///   match /databases/{db}/documents { match /locali/{id} { allow read: if true; } }
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  static const _base = 'https://firestore.googleapis.com/v1';

  String get _collectionUrl =>
      '$_base/projects/${AppConfig.firebaseProjectId}'
      '/databases/(default)/documents/${AppConfig.firestoreCollection}';

  String _docsUrl(String collection) =>
      '$_base/projects/${AppConfig.firebaseProjectId}'
      '/databases/(default)/documents/$collection';

  /// Crea un documento (id automatico) in [collection] da valori Dart semplici.
  /// Fire-and-forget: ritorna false senza lanciare se non configurato/offline.
  Future<bool> createDoc(String collection, Map<String, Object?> data) async {
    if (!AppConfig.useFirestore) return false;
    try {
      final uri = Uri.parse(_docsUrl(collection))
          .replace(queryParameters: {'key': AppConfig.firebaseApiKey});
      final res = await http.post(uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'fields': _encode(data)}));
      return res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  /// Converte valori Dart semplici in campi tipizzati Firestore.
  Map<String, dynamic> _encode(Map<String, Object?> data) {
    final out = <String, dynamic>{};
    data.forEach((k, v) {
      if (v == null) return;
      if (v is bool) {
        out[k] = {'booleanValue': v};
      } else if (v is int) {
        out[k] = {'integerValue': v.toString()};
      } else if (v is double) {
        out[k] = {'doubleValue': v};
      } else {
        out[k] = {'stringValue': v.toString()};
      }
    });
    return out;
  }

  /// Scarica tutti i documenti della collezione (segue pageToken).
  /// Ritorna lista vuota se Firestore non è configurato.
  Future<List<NightEvent>> fetchAll() async {
    if (!AppConfig.useFirestore) return [];
    final out = <NightEvent>[];
    String? pageToken;
    do {
      final uri = Uri.parse(_collectionUrl).replace(queryParameters: {
        'key': AppConfig.firebaseApiKey,
        'pageSize': '300',
        if (pageToken != null) 'pageToken': pageToken,
      });
      final res = await http.get(uri);
      if (res.statusCode >= 400) {
        throw Exception('Firestore ${res.statusCode}: ${res.body}');
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final docs = (body['documents'] as List<dynamic>?) ?? const [];
      for (final d in docs) {
        final e = _fromDocument(d as Map<String, dynamic>);
        if (e != null) out.add(e);
      }
      pageToken = body['nextPageToken'] as String?;
    } while (pageToken != null);
    return out;
  }

  /// Converte un documento Firestore (formato typed) in NightEvent.
  NightEvent? _fromDocument(Map<String, dynamic> doc) {
    final name = doc['name']?.toString() ?? '';
    final id = name.isEmpty ? '' : name.split('/').last;
    final f = (doc['fields'] as Map<String, dynamic>?) ?? const {};
    if (id.isEmpty) return null;

    final venueName = _str(f['venueName']);
    if (venueName.isEmpty && _str(f['title']).isEmpty) return null;

    return NightEvent(
      id: id,
      title: _str(f['title']),
      venueName: venueName,
      category: SpotCategoryX.fromKey(_str(f['category'])),
      eventType: _str(f['eventType'], fallback: 'OTHER'),
      musicType: _strOrNull(f['musicType']),
      priceMin: _int(f['priceMin']),
      priceMax: _int(f['priceMax']),
      nightScore: _int(f['nightScore']) ?? 0,
      rating: _double(f['rating']) ?? 0,
      prConfirmed: _bool(f['prConfirmed']),
      imageUrl: _strOrNull(f['imageUrl']),
      lat: _double(f['lat']),
      lng: _double(f['lng']),
      city: _str(f['city']),
      targetAge: _str(f['targetAge']),
      ageBand: _str(f['ageBand']),
      spesa: _str(f['spesa']),
      crowd: _str(f['crowd']),
      address: _str(f['address']),
      saltaFila: _boolOrNull(f['saltaFila']),
      tavolo: _boolOrNull(f['tavolo']),
      prive: _boolOrNull(f['prive']),
    );
  }

  // ─── unwrap dei valori tipizzati Firestore ───
  String _str(dynamic v, {String fallback = ''}) => _strOrNull(v) ?? fallback;

  String? _strOrNull(dynamic v) {
    if (v is! Map) return null;
    if (v.containsKey('stringValue')) return v['stringValue']?.toString();
    if (v.containsKey('integerValue')) return v['integerValue']?.toString();
    if (v.containsKey('doubleValue')) return v['doubleValue']?.toString();
    return null;
  }

  int? _int(dynamic v) {
    if (v is! Map) return null;
    if (v.containsKey('integerValue')) {
      return int.tryParse(v['integerValue'].toString());
    }
    if (v.containsKey('doubleValue')) {
      return (v['doubleValue'] as num?)?.round();
    }
    return null;
  }

  double? _double(dynamic v) {
    if (v is! Map) return null;
    if (v.containsKey('doubleValue')) {
      return (v['doubleValue'] as num?)?.toDouble();
    }
    if (v.containsKey('integerValue')) {
      return double.tryParse(v['integerValue'].toString());
    }
    return null;
  }

  bool _bool(dynamic v) {
    if (v is Map && v.containsKey('booleanValue')) {
      return v['booleanValue'] == true;
    }
    return false;
  }

  bool? _boolOrNull(dynamic v) {
    if (v is Map && v.containsKey('booleanValue')) {
      return v['booleanValue'] == true;
    }
    return null;
  }
}

import '../core/app_state.dart';
import '../models/event.dart';

/// Sorgente eventi — restituisce solo gli eventi reali scrappati dai siti
/// (xceed.me, ticketsms ecc.) salvati in AppState.siteEvents.
/// I dati demo sono stati rimossi.
class EventsService {
  Future<List<NightEvent>> today() async {
    final site = AppState.I.siteEvents;
    if (site.isNotEmpty) return List.of(site);
    // Se lo scraping non è ancora completato, restituisce lista vuota.
    return [];
  }

  Future<List<NightEvent>> nearby(double lat, double lng,
      {int radius = 8000}) async {
    return today();
  }
}

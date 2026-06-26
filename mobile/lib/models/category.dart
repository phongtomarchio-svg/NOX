import 'package:flutter/material.dart';

/// Categorie di luoghi/esperienze mostrate nei filtri della home.
enum SpotCategory { tutti, serata, concerto, aperitivo, ristorante, beach, barca, escursione, attrazione }

extension SpotCategoryX on SpotCategory {
  String get key => name;

  String get label {
    switch (this) {
      case SpotCategory.tutti:
        return 'Tutti';
      case SpotCategory.serata:
        return 'Discoteca';
      case SpotCategory.concerto:
        return 'Concerti';
      case SpotCategory.aperitivo:
        return 'Aperitivo';
      case SpotCategory.ristorante:
        return 'Mangiare';
      case SpotCategory.beach:
        return 'Beach';
      case SpotCategory.barca:
        return 'Barche';
      case SpotCategory.escursione:
        return 'Escursioni';
      case SpotCategory.attrazione:
        return 'Da vedere';
    }
  }

  IconData get icon {
    switch (this) {
      case SpotCategory.tutti:
        return Icons.auto_awesome;
      case SpotCategory.serata:
        return Icons.nightlife;
      case SpotCategory.concerto:
        return Icons.mic_external_on;
      case SpotCategory.aperitivo:
        return Icons.local_bar;
      case SpotCategory.ristorante:
        return Icons.restaurant;
      case SpotCategory.beach:
        return Icons.beach_access;
      case SpotCategory.barca:
        return Icons.sailing;
      case SpotCategory.escursione:
        return Icons.hiking;
      case SpotCategory.attrazione:
        return Icons.account_balance;
    }
  }

  String get emoji {
    switch (this) {
      case SpotCategory.tutti:
        return '✨';
      case SpotCategory.serata:
        return '🪩';
      case SpotCategory.concerto:
        return '🎤';
      case SpotCategory.aperitivo:
        return '🍹';
      case SpotCategory.ristorante:
        return '🍝';
      case SpotCategory.beach:
        return '🏖️';
      case SpotCategory.barca:
        return '⛵';
      case SpotCategory.escursione:
        return '🥾';
      case SpotCategory.attrazione:
        return '🏛️';
    }
  }

  static SpotCategory fromKey(String? k) =>
      SpotCategory.values.firstWhere((c) => c.name == k, orElse: () => SpotCategory.serata);
}

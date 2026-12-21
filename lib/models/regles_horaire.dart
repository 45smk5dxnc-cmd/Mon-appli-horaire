import 'package:mon_appli_horaire/models/cours.dart';

/// Résultat de la recherche du prochain cours.
class ProchainCours {
  const ProchainCours({
    required this.cours,
    required this.dansMinutes,
    required this.joursEcart,
  });

  final Cours cours;

  /// Minutes à attendre avant le début du cours.
  final int dansMinutes;

  /// 0 = aujourd'hui, 1 = demain, ... 7 = même jour la semaine prochaine.
  final int joursEcart;
}

/// Règles métier de l'horaire. Ce sont des fonctions pures (sans Flutter,
/// sans stockage) : elles reçoivent l'heure en paramètre, ce qui permet de
/// les tester avec `flutter test` sans dépendre de l'heure réelle.
class ReglesHoraire {
  ReglesHoraire._();

  static const int minutesParJour = 24 * 60;
  static const int minutesParSemaine = 7 * minutesParJour;

  /// Position dans la semaine, en minutes depuis lundi 00:00.
  static int _position(int jour, int minutes) =>
      (jour - 1) * minutesParJour + minutes;

  static int _positionDe(DateTime t) =>
      _position(t.weekday, t.hour * 60 + t.minute);

  /// Le cours qui a lieu à l'instant [maintenant] (début inclus, fin exclue),
  /// ou null s'il n'y en a pas.
  static Cours? coursEnCours(List<Cours> cours, DateTime maintenant) {
    final p = _positionDe(maintenant);
    for (final c in cours) {
      if (p >= _position(c.jour, c.debut) && p < _position(c.jour, c.fin)) {
        return c;
      }
    }
    return null;
  }

  /// Le prochain cours qui commence strictement après [maintenant].
  ///
  /// - Un cours qui commence pile à l'heure actuelle est "en cours", pas
  ///   "prochain".
  /// - S'il ne reste plus de cours cette semaine, on repart au début de la
  ///   semaine suivante.
  /// - Retourne null si la liste est vide.
  static ProchainCours? prochainCours(List<Cours> cours, DateTime maintenant) {
    if (cours.isEmpty) return null;
    final p = _positionDe(maintenant);

    Cours? meilleur;
    var meilleurDelai = minutesParSemaine + 1;
    for (final c in cours) {
      var delai = (_position(c.jour, c.debut) - p) % minutesParSemaine;
      if (delai == 0) delai = minutesParSemaine;
      if (delai < meilleurDelai) {
        meilleurDelai = delai;
        meilleur = c;
      }
    }

    final joursEcart =
        (p + meilleurDelai) ~/ minutesParJour - p ~/ minutesParJour;
    return ProchainCours(
      cours: meilleur!,
      dansMinutes: meilleurDelai,
      joursEcart: joursEcart,
    );
  }

  /// Les cours d'un jour, triés par heure de début.
  static List<Cours> coursDuJour(List<Cours> cours, int jour) {
    final liste = cours.where((c) => c.jour == jour).toList()
      ..sort((a, b) => a.debut.compareTo(b.debut));
    return liste;
  }

  /// Un cours existant qui chevauche [nouveau] (en ignorant [nouveau] lui-même
  /// quand on le modifie), ou null s'il n'y a pas de conflit.
  static Cours? conflit(List<Cours> existants, Cours nouveau) {
    for (final c in existants) {
      if (c.id != nouveau.id && c.chevauche(nouveau)) return c;
    }
    return null;
  }

  /// 45 -> "45 min", 60 -> "1 h", 75 -> "1 h 15 min".
  static String formaterDuree(int minutes) {
    if (minutes < 60) return '$minutes min';
    if (minutes < minutesParJour) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return m == 0 ? '$h h' : '$h h $m min';
    }
    final j = minutes ~/ minutesParJour;
    final h = (minutes % minutesParJour) ~/ 60;
    return h == 0 ? '$j j' : '$j j $h h';
  }
}

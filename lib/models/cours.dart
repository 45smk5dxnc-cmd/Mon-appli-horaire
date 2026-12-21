/// Un cours de l'horaire hebdomadaire (modèle MVVM : données seulement).
class Cours {
  const Cours({
    required this.id,
    required this.intitule,
    required this.jour,
    required this.debut,
    required this.fin,
    required this.salle,
  });

  final String id;
  final String intitule;

  /// 1 = lundi ... 7 = dimanche (même convention que `DateTime.weekday`).
  final int jour;

  /// Heure de début en minutes depuis minuit (ex. 8 h 30 -> 510).
  final int debut;

  /// Heure de fin en minutes depuis minuit.
  final int fin;

  final String salle;

  static const List<String> nomsJours = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  static const List<String> abregesJours = [
    'Lun',
    'Mar',
    'Mer',
    'Jeu',
    'Ven',
    'Sam',
    'Dim',
  ];

  String get nomJour => nomsJours[jour - 1];

  /// 510 -> "08:30"
  static String formaterHeure(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// "08:00 – 10:00"
  String get plage => '${formaterHeure(debut)} – ${formaterHeure(fin)}';

  /// Vrai si les deux cours ont lieu le même jour et se recouvrent.
  /// Un cours qui finit à 10:00 et un autre qui commence à 10:00 ne se
  /// chevauchent pas.
  bool chevauche(Cours autre) =>
      jour == autre.jour && debut < autre.fin && autre.debut < fin;

  Map<String, dynamic> toJson() => {
        'id': id,
        'intitule': intitule,
        'jour': jour,
        'debut': debut,
        'fin': fin,
        'salle': salle,
      };

  factory Cours.fromJson(Map<String, dynamic> json) => Cours(
        id: json['id'] as String,
        intitule: json['intitule'] as String,
        jour: json['jour'] as int,
        debut: json['debut'] as int,
        fin: json['fin'] as int,
        salle: json['salle'] as String,
      );
}

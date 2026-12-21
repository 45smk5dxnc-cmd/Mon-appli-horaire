import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/models/regles_horaire.dart';
import 'package:mon_appli_horaire/repositories/cours_repository.dart';

/// ViewModel de l'horaire : il garde l'état affiché par les vues et appelle
/// les règles métier et le stockage. Les vues l'écoutent (ChangeNotifier) et
/// ne contiennent aucune logique.
class HoraireViewModel extends ChangeNotifier {
  HoraireViewModel(
    this._repository, {
    DateTime Function()? horloge,
    bool lancerMinuteur = true,
  }) : _horloge = horloge ?? DateTime.now {
    _jourSelectionne = _horloge().weekday;
    if (lancerMinuteur) {
      // Rafraîchit "prochain cours" / "en cours" au fil des minutes.
      _minuteur = Timer.periodic(
        const Duration(seconds: 30),
        (_) => notifyListeners(),
      );
    }
  }

  final CoursRepository _repository;
  final DateTime Function() _horloge;
  Timer? _minuteur;
  bool _libere = false;

  final List<Cours> _cours = [];
  int _jourSelectionne = 1;

  List<Cours> get cours => List.unmodifiable(_cours);
  int get jourSelectionne => _jourSelectionne;

  List<Cours> get coursDuJourSelectionne =>
      ReglesHoraire.coursDuJour(_cours, _jourSelectionne);

  int nombreCoursLe(int jour) => _cours.where((c) => c.jour == jour).length;

  Cours? get coursEnCours => ReglesHoraire.coursEnCours(_cours, _horloge());

  ProchainCours? get prochainCours =>
      ReglesHoraire.prochainCours(_cours, _horloge());

  /// Texte du type "Aujourd'hui à 14:00 · dans 1 h 20 min" ou "Demain à 08:00".
  String libelleQuand(ProchainCours p) {
    final heure = Cours.formaterHeure(p.cours.debut);
    switch (p.joursEcart) {
      case 0:
        return "Aujourd'hui à $heure · dans "
            '${ReglesHoraire.formaterDuree(p.dansMinutes)}';
      case 1:
        return 'Demain à $heure';
      case 7:
        return '${p.cours.nomJour} prochain à $heure';
      default:
        return '${p.cours.nomJour} à $heure';
    }
  }

  Future<void> charger() async {
    final lus = await _repository.charger();
    _cours
      ..clear()
      ..addAll(lus);
    _trier();
    notifyListeners();
  }

  void selectionnerJour(int jour) {
    _jourSelectionne = jour;
    notifyListeners();
  }

  /// Ajoute un cours, ou modifie celui qui a le même `id`.
  /// Retourne un message d'erreur, ou null si tout s'est bien passé.
  Future<String?> enregistrer(Cours c) async {
    if (c.intitule.trim().isEmpty) {
      return "L'intitulé du cours est obligatoire.";
    }
    if (c.salle.trim().isEmpty) {
      return 'La salle est obligatoire.';
    }
    if (c.fin <= c.debut) {
      return "L'heure de fin doit être après l'heure de début.";
    }
    final conflit = ReglesHoraire.conflit(_cours, c);
    if (conflit != null) {
      return 'Chevauchement avec « ${conflit.intitule} » '
          '(${conflit.nomJour} ${conflit.plage}).';
    }

    final index = _cours.indexWhere((x) => x.id == c.id);
    if (index >= 0) {
      _cours[index] = c;
    } else {
      _cours.add(c);
    }
    _trier();
    _jourSelectionne = c.jour;
    notifyListeners();
    await _repository.enregistrer(_cours);
    return null;
  }

  Future<void> supprimer(String id) async {
    _cours.removeWhere((c) => c.id == id);
    notifyListeners();
    await _repository.enregistrer(_cours);
  }

  void _trier() {
    _cours.sort((a, b) {
      final parJour = a.jour.compareTo(b.jour);
      return parJour != 0 ? parJour : a.debut.compareTo(b.debut);
    });
  }

  @override
  void notifyListeners() {
    if (_libere) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _libere = true;
    _minuteur?.cancel();
    super.dispose();
  }
}

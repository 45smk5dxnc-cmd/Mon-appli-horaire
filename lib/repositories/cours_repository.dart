import 'dart:convert';

import 'package:mon_appli_horaire/models/cours.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enregistre et relit la liste des cours sur le téléphone
/// (shared_preferences, au format JSON). Les données restent après la
/// fermeture de l'application.
class CoursRepository {
  static const String _cle = 'cours_v1';

  Future<List<Cours>> charger() async {
    final prefs = await SharedPreferences.getInstance();
    final brut = prefs.getString(_cle);
    if (brut == null) return [];
    try {
      final liste = jsonDecode(brut) as List<dynamic>;
      return liste
          .map((e) => Cours.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Données illisibles : on repart d'une liste vide plutôt que de planter.
      return [];
    }
  }

  Future<void> enregistrer(List<Cours> cours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cle,
      jsonEncode(cours.map((c) => c.toJson()).toList()),
    );
  }
}

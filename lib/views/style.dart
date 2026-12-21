import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/models/cours.dart';

/// Éléments de design partagés par les vues (couleurs, dates, champs).
/// Aucune logique métier ici : uniquement de l'apparence.
class Style {
  Style._();

  static const List<Color> _palette = [
    Color(0xFF5C6BC0), // indigo
    Color(0xFF26A69A), // turquoise
    Color(0xFFEF6C00), // orange
    Color(0xFFAB47BC), // violet
    Color(0xFF29B6F6), // bleu clair
    Color(0xFFEC407A), // rose
    Color(0xFF7CB342), // vert
    Color(0xFFFFB300), // ambre
  ];

  /// Une couleur par cours. Le même intitulé a toujours la même couleur.
  static Color couleurCours(String intitule) {
    var h = 0;
    for (final u in intitule.trim().toLowerCase().codeUnits) {
      h = (h * 31 + u) % 1009;
    }
    return _palette[h % _palette.length];
  }

  static const List<String> _mois = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  /// "Lundi 21 décembre"
  static String dateLongue(DateTime d) =>
      '${Cours.nomsJours[d.weekday - 1]} ${d.day} ${_mois[d.month - 1]}';

  /// Apparence commune des champs du formulaire.
  static InputDecoration champ(
    BuildContext context, {
    required String libelle,
    IconData? icone,
    String? indice,
    String? erreur,
    Widget? suffixe,
  }) {
    final scheme = Theme.of(context).colorScheme;
    OutlineInputBorder bord(Color couleur, [double epaisseur = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: couleur, width: epaisseur),
        );

    return InputDecoration(
      labelText: libelle,
      hintText: indice,
      errorText: erreur,
      filled: true,
      fillColor: scheme.surface,
      prefixIcon: icone == null ? null : Icon(icone),
      suffixIcon: suffixe,
      border: bord(scheme.outlineVariant),
      enabledBorder: bord(scheme.outlineVariant),
      focusedBorder: bord(scheme.primary, 2),
      errorBorder: bord(scheme.error),
      focusedErrorBorder: bord(scheme.error, 2),
    );
  }
}

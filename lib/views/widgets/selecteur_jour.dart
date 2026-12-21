import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/viewmodels/horaire_viewmodel.dart';

/// Bandeau des 7 jours. Un point indique les jours qui ont des cours,
/// un contour marque aujourd'hui.
class SelecteurJour extends StatelessWidget {
  const SelecteurJour({super.key, required this.viewModel});

  final HoraireViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texte = Theme.of(context).textTheme;
    // Affichage seulement : on repère le jour actuel pour le contour.
    final aujourdhui = DateTime.now().weekday;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      child: Row(
        children: [
          for (var jour = 1; jour <= 7; jour++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _construireJour(
                  scheme: scheme,
                  texte: texte,
                  jour: jour,
                  estAujourdhui: jour == aujourdhui,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _construireJour({
    required ColorScheme scheme,
    required TextTheme texte,
    required int jour,
    required bool estAujourdhui,
  }) {
    final selectionne = viewModel.jourSelectionne == jour;
    final aDesCours = viewModel.nombreCoursLe(jour) > 0;
    final couleurTexte = selectionne ? scheme.onPrimary : scheme.onSurface;

    return Material(
      color: selectionne ? scheme.primary : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => viewModel.selectionnerJour(jour),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: estAujourdhui && !selectionne
                ? Border.all(color: scheme.primary, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                Cours.abregesJours[jour - 1],
                style: texte.labelLarge?.copyWith(
                  color: couleurTexte,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: aDesCours
                      ? (selectionne ? scheme.onPrimary : scheme.primary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

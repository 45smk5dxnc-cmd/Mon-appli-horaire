import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/viewmodels/horaire_viewmodel.dart';
import 'package:mon_appli_horaire/views/cours_form_page.dart';
import 'package:mon_appli_horaire/views/style.dart';
import 'package:mon_appli_horaire/views/widgets/carte_prochain_cours.dart';
import 'package:mon_appli_horaire/views/widgets/etat_vide.dart';
import 'package:mon_appli_horaire/views/widgets/selecteur_jour.dart';
import 'package:mon_appli_horaire/views/widgets/tuile_cours.dart';

/// Écran 1 : prochain cours + liste des cours du jour choisi.
class HorairePage extends StatelessWidget {
  const HorairePage({super.key, required this.viewModel});

  final HoraireViewModel viewModel;

  void _ouvrirFormulaire(BuildContext context, {Cours? cours}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CoursFormPage(viewModel: viewModel, cours: cours),
      ),
    );
  }

  void _supprimer(BuildContext context, Cours cours) {
    viewModel.supprimer(cours.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('« ${cours.intitule} » supprimé'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => viewModel.enregistrer(cours),
          ),
        ),
      );
  }

  String _libelleNombre(int n) {
    if (n == 0) return 'Aucun cours';
    if (n == 1) return '1 cours';
    return '$n cours';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texte = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final jour = viewModel.jourSelectionne;
        final nomJour = Cours.nomsJours[jour - 1];
        final liste = viewModel.coursDuJourSelectionne;
        final enCours = viewModel.coursEnCours;

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _ouvrirFormulaire(context),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 110),
              children: [
                // En-tête : date du jour et titre.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Style.dateLongue(DateTime.now()).toUpperCase(),
                        style: texte.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Horaire des cours',
                        style: texte.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                CarteProchainCours(viewModel: viewModel),
                SelecteurJour(viewModel: viewModel),
                // Titre de la section : jour choisi + nombre de cours.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      Text(
                        nomJour,
                        style: texte.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _libelleNombre(liste.length),
                        style: texte.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: liste.isEmpty
                      ? EtatVide(
                          key: ValueKey('vide-$jour'),
                          jour: nomJour,
                          onAjouter: () => _ouvrirFormulaire(context),
                        )
                      : Padding(
                          key: ValueKey('jour-$jour'),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              for (final cours in liste)
                                TuileCours(
                                  cours: cours,
                                  enCours: enCours?.id == cours.id,
                                  onModifier: () =>
                                      _ouvrirFormulaire(context, cours: cours),
                                  onSupprimer: () => _supprimer(context, cours),
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

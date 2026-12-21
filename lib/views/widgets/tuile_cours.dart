import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/models/regles_horaire.dart';
import 'package:mon_appli_horaire/views/style.dart';

/// Une ligne de la liste : heures à gauche, barre de couleur, détails.
class TuileCours extends StatelessWidget {
  const TuileCours({
    super.key,
    required this.cours,
    required this.enCours,
    required this.onModifier,
    required this.onSupprimer,
  });

  final Cours cours;
  final bool enCours;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texte = Theme.of(context).textTheme;
    final accent = Style.couleurCours(cours.intitule);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onModifier,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: enCours ? Border.all(color: accent, width: 1.5) : null,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 6, color: accent),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          Cours.formaterHeure(cours.debut),
                          style: texte.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Cours.formaterHeure(cours.fin),
                          style: texte.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            cours.intitule,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: texte.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _Puce(
                                icone: Icons.meeting_room_outlined,
                                texte: 'Salle ${cours.salle}',
                              ),
                              _Puce(
                                icone: Icons.schedule,
                                texte: ReglesHoraire.formaterDuree(
                                  cours.fin - cours.debut,
                                ),
                              ),
                              if (enCours)
                                _Puce(
                                  icone: Icons.play_circle_outline,
                                  texte: 'En cours',
                                  couleur: accent,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Supprimer',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onSupprimer,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Puce extends StatelessWidget {
  const _Puce({required this.icone, required this.texte, this.couleur});

  final IconData icone;
  final String texte;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final premierPlan = couleur ?? scheme.onSurfaceVariant;
    final fond = couleur != null
        ? couleur!.withAlpha(35)
        : scheme.surfaceContainerHighest;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: premierPlan),
          const SizedBox(width: 4),
          Text(
            texte,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: premierPlan,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/viewmodels/horaire_viewmodel.dart';

/// Grande carte en haut de l'écran : cours en cours + prochain cours.
class CarteProchainCours extends StatelessWidget {
  const CarteProchainCours({super.key, required this.viewModel});

  final HoraireViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texte = Theme.of(context).textTheme;
    final prochain = viewModel.prochainCours;
    final enCours = viewModel.coursEnCours;
    final surCarte = scheme.onPrimary;
    final surCarteDoux = scheme.onPrimary.withAlpha(215);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.tertiary],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withAlpha(70),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (enCours != null) ...[
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'EN COURS',
                  style: texte.labelMedium?.copyWith(
                    color: surCarte,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              enCours.intitule,
              style: texte.titleMedium?.copyWith(
                color: surCarte,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Salle ${enCours.salle} · jusqu\'à '
              '${_heure(enCours.fin)}',
              style: texte.bodyMedium?.copyWith(color: surCarteDoux),
            ),
            const SizedBox(height: 16),
            Container(height: 1, color: surCarte.withAlpha(60)),
            const SizedBox(height: 16),
          ],
          Text(
            'PROCHAIN COURS',
            style: texte.labelMedium?.copyWith(
              color: surCarteDoux,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (prochain == null)
            Row(
              children: [
                Icon(Icons.event_note_outlined, color: surCarte, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Ajoutez votre premier cours pour le voir ici.',
                    style: texte.bodyLarge?.copyWith(color: surCarte),
                  ),
                ),
              ],
            )
          else ...[
            Text(
              prochain.cours.intitule,
              style: texte.headlineSmall?.copyWith(
                color: surCarte,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Puce(icone: Icons.schedule, texte: prochain.cours.plage),
                _Puce(
                  icone: Icons.meeting_room_outlined,
                  texte: 'Salle ${prochain.cours.salle}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: surCarte,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.hourglass_top_rounded,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      viewModel.libelleQuand(prochain),
                      style: texte.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _heure(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _Puce extends StatelessWidget {
  const _Puce({required this.icone, required this.texte});

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    final surCarte = Theme.of(context).colorScheme.onPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: surCarte.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: surCarte),
          const SizedBox(width: 6),
          Text(
            texte,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: surCarte,
                ),
          ),
        ],
      ),
    );
  }
}

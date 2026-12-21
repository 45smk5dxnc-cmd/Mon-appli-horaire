import 'package:flutter/material.dart';

/// Affiché quand un jour n'a aucun cours.
class EtatVide extends StatelessWidget {
  const EtatVide({super.key, required this.jour, required this.onAjouter});

  final String jour;
  final VoidCallback onAjouter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texte = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_available_outlined,
              size: 40,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Journée libre',
            style: texte.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Aucun cours le $jour.',
            textAlign: TextAlign.center,
            style: texte.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: onAjouter,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un cours'),
          ),
        ],
      ),
    );
  }
}

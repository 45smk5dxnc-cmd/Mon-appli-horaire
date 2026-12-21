import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/models/catalogue_cours.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/viewmodels/horaire_viewmodel.dart';
import 'package:mon_appli_horaire/views/style.dart';

/// Écran 2 : formulaire d'ajout / modification d'un cours, avec validation.
class CoursFormPage extends StatefulWidget {
  const CoursFormPage({super.key, required this.viewModel, this.cours});

  final HoraireViewModel viewModel;

  /// Le cours à modifier, ou null pour un nouveau cours.
  final Cours? cours;

  @override
  State<CoursFormPage> createState() => _CoursFormPageState();
}

class _CoursFormPageState extends State<CoursFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _intitule = '';
  int _jour = 1;
  int? _debut;
  int? _fin;
  String _salle = '';
  String? _erreur;

  bool get _modification => widget.cours != null;

  @override
  void initState() {
    super.initState();
    final c = widget.cours;
    _intitule = c?.intitule ?? '';
    _jour = c?.jour ?? widget.viewModel.jourSelectionne;
    _debut = c?.debut;
    _fin = c?.fin;
    _salle = c?.salle ?? '';
  }

  Future<void> _enregistrer() async {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();

    final cours = Cours(
      id: widget.cours?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      intitule: _intitule,
      jour: _jour,
      debut: _debut!,
      fin: _fin!,
      salle: _salle,
    );

    final erreur = await widget.viewModel.enregistrer(cours);
    if (!mounted) return;
    if (erreur != null) {
      setState(() => _erreur = erreur);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texte = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modification ? 'Modifier le cours' : 'Nouveau cours',
          style: texte.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Section(
              titre: 'Cours',
              icone: Icons.menu_book_outlined,
              enfant: LayoutBuilder(
                builder: (context, contraintes) => Autocomplete<String>(
                  initialValue: TextEditingValue(text: _intitule),
                  optionsBuilder: (valeur) {
                    final saisie = valeur.text.trim().toLowerCase();
                    if (saisie.isEmpty) return catalogueCours;
                    return catalogueCours
                        .where((c) => c.toLowerCase().contains(saisie));
                  },
                  optionsViewBuilder: (context, onSelected, options) => Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: 240,
                          maxWidth: contraintes.maxWidth,
                        ),
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (context, index) {
                            final option = options.elementAt(index);
                            return ListTile(
                              dense: true,
                              leading: Icon(
                                Icons.circle,
                                size: 12,
                                color: Style.couleurCours(option),
                              ),
                              title: Text(option),
                              onTap: () => onSelected(option),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  fieldViewBuilder: (context, controller, focusNode, _) {
                    return TextFormField(
                      controller: controller,
                      focusNode: focusNode,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: Style.champ(
                        context,
                        libelle: 'Intitulé du cours',
                        indice: 'Choisissez ou saisissez un cours',
                        icone: Icons.edit_outlined,
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return "Saisissez l'intitulé du cours";
                        if (t.length < 2) return 'Intitulé trop court';
                        return null;
                      },
                      onSaved: (v) => _intitule = (v ?? '').trim(),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Section(
              titre: 'Jour',
              icone: Icons.calendar_today_outlined,
              enfant: FormField<int>(
                initialValue: _jour,
                onSaved: (v) => _jour = v ?? _jour,
                builder: (state) => Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var i = 1; i <= 7; i++)
                      ChoiceChip(
                        label: Text(Cours.nomsJours[i - 1]),
                        selected: state.value == i,
                        showCheckmark: false,
                        onSelected: (_) => state.didChange(i),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Section(
              titre: 'Horaire',
              icone: Icons.schedule,
              enfant: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ChampHeure(
                      libelle: 'Début',
                      initialValue: _debut,
                      heureParDefaut: 8,
                      onChanged: (v) => _debut = v,
                      validator: (v) => v == null ? "Choisissez l'heure" : null,
                      onSaved: (v) => _debut = v,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ChampHeure(
                      libelle: 'Fin',
                      initialValue: _fin,
                      heureParDefaut: 10,
                      onChanged: (v) => _fin = v,
                      validator: (v) {
                        if (v == null) return "Choisissez l'heure";
                        final debut = _debut;
                        if (debut != null && v <= debut) {
                          return "Après l'heure de début";
                        }
                        return null;
                      },
                      onSaved: (v) => _fin = v,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Section(
              titre: 'Lieu',
              icone: Icons.meeting_room_outlined,
              enfant: TextFormField(
                initialValue: _salle,
                textCapitalization: TextCapitalization.characters,
                decoration: Style.champ(
                  context,
                  libelle: 'Salle',
                  indice: 'Ex. : B12, Amphi 2',
                  icone: Icons.place_outlined,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Saisissez la salle'
                    : null,
                onSaved: (v) => _salle = (v ?? '').trim(),
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _erreur!,
                        style: texte.bodyMedium?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _enregistrer,
              icon: const Icon(Icons.check),
              label: Text(_modification ? 'Mettre à jour' : 'Enregistrer'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: texte.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloc arrondi avec un titre et une icône, pour regrouper des champs.
class _Section extends StatelessWidget {
  const _Section({
    required this.titre,
    required this.icone,
    required this.enfant,
  });

  final String titre;
  final IconData icone;
  final Widget enfant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                titre.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          enfant,
        ],
      ),
    );
  }
}

/// Champ de formulaire qui ouvre un sélecteur d'heure (24 h).
/// La valeur est en minutes depuis minuit.
class _ChampHeure extends FormField<int> {
  _ChampHeure({
    required String libelle,
    required int heureParDefaut,
    required ValueChanged<int> onChanged,
    super.initialValue,
    super.validator,
    super.onSaved,
  }) : super(
          builder: (state) {
            final valeur = state.value;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                final base = valeur ?? heureParDefaut * 60;
                final choix = await showTimePicker(
                  context: state.context,
                  initialTime: TimeOfDay(hour: base ~/ 60, minute: base % 60),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(alwaysUse24HourFormat: true),
                    child: child!,
                  ),
                );
                if (choix != null) {
                  final minutes = choix.hour * 60 + choix.minute;
                  state.didChange(minutes);
                  onChanged(minutes);
                }
              },
              child: InputDecorator(
                decoration: Style.champ(
                  state.context,
                  libelle: libelle,
                  erreur: state.errorText,
                  suffixe: const Icon(Icons.access_time),
                ),
                child: Text(
                  valeur == null ? 'Choisir' : Cours.formaterHeure(valeur),
                ),
              ),
            );
          },
        );
}

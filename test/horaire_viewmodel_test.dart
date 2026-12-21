import 'package:flutter_test/flutter_test.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/repositories/cours_repository.dart';
import 'package:mon_appli_horaire/viewmodels/horaire_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Lundi 21 décembre 2026, 09:00.
  final maintenant = DateTime(2026, 12, 21, 9, 0);

  const analyse = Cours(
    id: 'analyse',
    intitule: 'Analyse Informatique',
    jour: 1,
    debut: 8 * 60,
    fin: 10 * 60,
    salle: 'A101',
  );
  const java = Cours(
    id: 'java',
    intitule: 'Langage JAVA',
    jour: 1,
    debut: 10 * 60 + 15,
    fin: 12 * 60 + 15,
    salle: 'B2',
  );

  HoraireViewModel creer() => HoraireViewModel(
        CoursRepository(),
        horloge: () => maintenant,
        lancerMinuteur: false,
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test("démarre avec le jour d'aujourd'hui et une liste vide", () async {
    final vm = creer();
    await vm.charger();

    expect(vm.cours, isEmpty);
    expect(vm.jourSelectionne, 1);
    expect(vm.prochainCours, isNull);
  });

  test('enregistrer ajoute le cours et le trie par heure', () async {
    final vm = creer();
    await vm.charger();

    expect(await vm.enregistrer(java), isNull);
    expect(await vm.enregistrer(analyse), isNull);

    expect(vm.cours.map((c) => c.id), ['analyse', 'java']);
    expect(vm.coursEnCours?.id, 'analyse');
    expect(vm.prochainCours?.cours.id, 'java');
  });

  test("les cours restent après « fermeture » de l'application", () async {
    final vm = creer();
    await vm.charger();
    await vm.enregistrer(analyse);

    // Nouveau ViewModel = application relancée : il relit le stockage.
    final relance = creer();
    await relance.charger();

    expect(relance.cours.length, 1);
    expect(relance.cours.first.intitule, 'Analyse Informatique');
  });

  test('refuse un cours qui chevauche un autre', () async {
    final vm = creer();
    await vm.charger();
    await vm.enregistrer(analyse);

    const conflit = Cours(
      id: 'conflit',
      intitule: 'Bases de Données',
      jour: 1,
      debut: 9 * 60,
      fin: 11 * 60,
      salle: 'D4',
    );
    final erreur = await vm.enregistrer(conflit);

    expect(erreur, isNotNull);
    expect(erreur, contains('Analyse Informatique'));
    expect(vm.cours.length, 1);
  });

  test("refuse une heure de fin avant l'heure de début", () async {
    final vm = creer();
    await vm.charger();

    const invalide = Cours(
      id: 'x',
      intitule: 'Test',
      jour: 1,
      debut: 10 * 60,
      fin: 9 * 60,
      salle: 'A1',
    );

    expect(await vm.enregistrer(invalide), isNotNull);
    expect(vm.cours, isEmpty);
  });

  test("modifier un cours existant le remplace sans erreur de conflit",
      () async {
    final vm = creer();
    await vm.charger();
    await vm.enregistrer(analyse);

    const modifie = Cours(
      id: 'analyse',
      intitule: 'Analyse Informatique',
      jour: 1,
      debut: 8 * 60,
      fin: 10 * 60,
      salle: 'Amphi 2',
    );

    expect(await vm.enregistrer(modifie), isNull);
    expect(vm.cours.length, 1);
    expect(vm.cours.first.salle, 'Amphi 2');
  });

  test('supprimer retire le cours et met à jour le stockage', () async {
    final vm = creer();
    await vm.charger();
    await vm.enregistrer(analyse);
    await vm.supprimer('analyse');

    final relance = creer();
    await relance.charger();

    expect(vm.cours, isEmpty);
    expect(relance.cours, isEmpty);
  });

  test('libelleQuand décrit le prochain cours', () async {
    final vm = creer();
    await vm.charger();
    await vm.enregistrer(analyse);
    await vm.enregistrer(java);

    final prochain = vm.prochainCours!;
    expect(vm.libelleQuand(prochain), "Aujourd'hui à 10:15 · dans 1 h 15 min");
  });
}

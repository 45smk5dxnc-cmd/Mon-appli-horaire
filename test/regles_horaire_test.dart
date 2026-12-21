import 'package:flutter_test/flutter_test.dart';
import 'package:mon_appli_horaire/models/cours.dart';
import 'package:mon_appli_horaire/models/regles_horaire.dart';

/// Tests de la règle du sujet 14 : « prochain cours selon l'heure actuelle ».
///
/// Repères de dates (décembre 2026) :
/// lundi 21, mardi 22, mercredi 23, vendredi 25, dimanche 27.
void main() {
  const analyse = Cours(
    id: 'analyse',
    intitule: 'Analyse Informatique',
    jour: 1, // lundi
    debut: 8 * 60,
    fin: 10 * 60,
    salle: 'A101',
  );
  const java = Cours(
    id: 'java',
    intitule: 'Langage JAVA',
    jour: 1, // lundi
    debut: 10 * 60 + 15,
    fin: 12 * 60 + 15,
    salle: 'B2',
  );
  const web = Cours(
    id: 'web',
    intitule: 'Programmation Web 2',
    jour: 3, // mercredi
    debut: 14 * 60,
    fin: 16 * 60,
    salle: 'Labo 1',
  );
  const reseaux = Cours(
    id: 'reseaux',
    intitule: 'Réseaux Informatiques',
    jour: 5, // vendredi
    debut: 8 * 60,
    fin: 10 * 60,
    salle: 'C3',
  );
  final horaire = [analyse, java, web, reseaux];

  DateTime lundi(int h, int m) => DateTime(2026, 12, 21, h, m);

  group('prochainCours', () {
    test("retourne le cours suivant du même jour s'il en reste", () {
      final r = ReglesHoraire.prochainCours(horaire, lundi(7, 0));

      expect(r, isNotNull);
      expect(r!.cours.id, 'analyse');
      expect(r.dansMinutes, 60);
      expect(r.joursEcart, 0);
    });

    test("ignore le cours en cours et retourne celui d'après", () {
      final r = ReglesHoraire.prochainCours(horaire, lundi(9, 0));

      expect(r!.cours.id, 'java');
      expect(r.dansMinutes, 75);
      expect(r.joursEcart, 0);
    });

    test("passe aux jours suivants quand il n'y a plus de cours aujourd'hui",
        () {
      // Lundi 12:30 : plus rien le lundi, prochain = mercredi 14:00.
      final r = ReglesHoraire.prochainCours(horaire, lundi(12, 30));

      expect(r!.cours.id, 'web');
      expect(r.dansMinutes, 2 * 1440 + 14 * 60 - (12 * 60 + 30));
      expect(r.joursEcart, 2);
    });

    test('revient au début de la semaine suivante après le dernier cours', () {
      // Vendredi 11:00 : prochain = lundi 08:00, dans 3 jours.
      final r = ReglesHoraire.prochainCours(
        horaire,
        DateTime(2026, 12, 25, 11, 0),
      );

      expect(r!.cours.id, 'analyse');
      expect(r.joursEcart, 3);
      expect(r.dansMinutes, 3 * 1440 - 3 * 60);
    });

    test('dimanche soir : le prochain cours est lundi matin (demain)', () {
      final r = ReglesHoraire.prochainCours(
        horaire,
        DateTime(2026, 12, 27, 23, 59),
      );

      expect(r!.cours.id, 'analyse');
      expect(r.dansMinutes, 481);
      expect(r.joursEcart, 1);
    });

    test('un cours qui commence pile maintenant est "en cours", pas "prochain"',
        () {
      final r = ReglesHoraire.prochainCours(horaire, lundi(8, 0));

      expect(r!.cours.id, 'java');
    });

    test("avec un seul cours déjà commencé, il revient la semaine suivante",
        () {
      final r = ReglesHoraire.prochainCours([analyse], lundi(9, 0));

      expect(r!.cours.id, 'analyse');
      expect(r.dansMinutes, 7 * 1440 - 60);
      expect(r.joursEcart, 7);
    });

    test('retourne null quand la liste est vide', () {
      expect(ReglesHoraire.prochainCours([], lundi(9, 0)), isNull);
    });
  });

  group('coursEnCours', () {
    test("retourne le cours qui a lieu à l'heure actuelle", () {
      expect(ReglesHoraire.coursEnCours(horaire, lundi(9, 0))!.id, 'analyse');
      expect(ReglesHoraire.coursEnCours(horaire, lundi(8, 0))!.id, 'analyse');
    });

    test("l'heure de fin est exclue", () {
      expect(ReglesHoraire.coursEnCours(horaire, lundi(10, 0)), isNull);
    });

    test('retourne null un jour sans cours', () {
      expect(
        ReglesHoraire.coursEnCours(horaire, DateTime(2026, 12, 22, 9, 0)),
        isNull,
      );
    });
  });

  group('coursDuJour', () {
    test('filtre par jour et trie par heure de début', () {
      final desordre = [java, web, analyse];
      final lundiListe = ReglesHoraire.coursDuJour(desordre, 1);

      expect(lundiListe.map((c) => c.id), ['analyse', 'java']);
    });
  });

  group('conflit', () {
    const autre = Cours(
      id: 'autre',
      intitule: 'Bases de Données',
      jour: 1,
      debut: 9 * 60,
      fin: 11 * 60,
      salle: 'D4',
    );

    test('détecte un chevauchement le même jour', () {
      expect(ReglesHoraire.conflit([analyse], autre)?.id, 'analyse');
    });

    test('deux cours qui se suivent ne sont pas en conflit', () {
      const suite = Cours(
        id: 'suite',
        intitule: 'Autre',
        jour: 1,
        debut: 10 * 60,
        fin: 11 * 60,
        salle: 'E5',
      );
      expect(ReglesHoraire.conflit([analyse], suite), isNull);
    });

    test("un cours n'est pas en conflit avec lui-même (modification)", () {
      expect(ReglesHoraire.conflit([analyse], analyse), isNull);
    });
  });

  group('formaterDuree', () {
    test('minutes, heures, jours', () {
      expect(ReglesHoraire.formaterDuree(45), '45 min');
      expect(ReglesHoraire.formaterDuree(60), '1 h');
      expect(ReglesHoraire.formaterDuree(75), '1 h 15 min');
      expect(ReglesHoraire.formaterDuree(1440), '1 j');
    });
  });
}

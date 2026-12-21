import 'package:flutter_test/flutter_test.dart';
import 'package:mon_appli_horaire/models/cours.dart';

void main() {
  const cours = Cours(
    id: '1',
    intitule: 'Langage JAVA',
    jour: 2,
    debut: 8 * 60 + 30,
    fin: 10 * 60,
    salle: 'B12',
  );

  test('formaterHeure et plage', () {
    expect(Cours.formaterHeure(510), '08:30');
    expect(Cours.formaterHeure(0), '00:00');
    expect(cours.plage, '08:30 – 10:00');
    expect(cours.nomJour, 'Mardi');
  });

  test('toJson puis fromJson redonne le même cours', () {
    final copie = Cours.fromJson(cours.toJson());

    expect(copie.id, cours.id);
    expect(copie.intitule, cours.intitule);
    expect(copie.jour, cours.jour);
    expect(copie.debut, cours.debut);
    expect(copie.fin, cours.fin);
    expect(copie.salle, cours.salle);
  });
}

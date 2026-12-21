# TP Flutter-Programmation Mobile
# L3 Informatique-UNIKIN
# Année Académique 2026-2027
# Sujet N°14 : HORAIRE DES COURS 
# Nom de l'application : MON APPLI HORAIRE

## Groupe


| Nom | Postnom   | Rôle   |
|-----|---------|------|
| KANKOLONGO   |MBAYI |cheffe du groupe |
| KONGOLO |KONI |membre |
| SOUMANI | BIBOY|membre |

# Explication du sujet
 L'application enrégistre les cours de chaque jour avec la salle et l'heure, et affiche le prochain cours selon l'heure actuelle.
## Fonctionnalités

- Écran **Horaire** : carte « En cours / Prochain cours », choix du jour
  (Lun à Dim), liste des cours du jour.
- Écran **Formulaire** : ajout et modification d'un cours, avec validation
  (intitulé, jour, heure de début, heure de fin après le début, salle,
  refus des chevauchements).
- Suggestions d'intitulés tirées du tableau des cours du parcours Informatique.
- Suppression d'un cours avec bouton « Annuler ».
- Les cours sont enregistrés sur le téléphone (`shared_preferences`) et
  restent après la fermeture de l'application.

## Architecture MVVM

```
lib/
├── models/         Données et règles métier (sans Flutter)
│   ├── cours.dart              Le modèle Cours
│   ├── regles_horaire.dart     Prochain cours, cours en cours, conflits
│   └── catalogue_cours.dart    Suggestions d'intitulés
├── repositories/   Lecture / écriture sur le téléphone
│   └── cours_repository.dart
├── viewmodels/     État de l'écran + appels aux règles et au stockage
│   └── horaire_viewmodel.dart  (ChangeNotifier)
├── views/          Écrans Flutter, sans logique métier
│   ├── horaire_page.dart
│   └── cours_form_page.dart
└── main.dart
```

Les vues écoutent le ViewModel (`ListenableBuilder`) et lui envoient les
actions de l'utilisateur. Le ViewModel appelle `ReglesHoraire` (règles) et
`CoursRepository` (stockage).

## Règle testée

`ReglesHoraire.prochainCours(cours, maintenant)` : le premier cours qui commence
**strictement après** l'heure actuelle, en passant aux jours suivants puis à la
semaine suivante si besoin. Un cours qui commence pile maintenant est « en
cours ». L'heure est passée en paramètre, ce qui permet de tester sans dépendre
de l'heure réelle.

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Lancer les tests

```bash
flutter test
```

## Générer l'APK
L'APK est téléchargeable dans la page **Releases** du dépôt.
Release : https://github.com/45smk5dxnc-cmd/Mon-appli-horaire/releases

## Captures d'écran

## Test
![Test](screenshots/test.png.png)

## Validité
![Validite](screenshots/validité.png.png)

## Suppression et Annulation
![Suppression et Annulation](screenshots/suppression%20et%20annulation.png)

## Chevauchement
![chevauchement](screenshots/chevauchement.png.png)

## Enregistrer
![Enregistrer](screenshots/enregistrer.png)


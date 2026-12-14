
# 🚌 BusWatch Campus

Application collaborative de suivi des bus universitaires.

## 🎓 Informations académiques

- Université : Université Mohammed Premier – Oujda
- Établissement : École Supérieure de Technologie – Nador
- Département : Innovation Technologique et Ingénierie Informatique (IT2I)
- Filière : Ingénierie Logicielle et Cybersécurité (ILCS)
- Semestre : S3
- Module : Développement Mobile
- Professeur encadrant : Rabhi Ouzayr
- Année universitaire : 2026-2027

## 👥 Membres du groupe

| Nom et prénom | Responsabilité |
|---|---|
| Amri Anasse | Models, Data et SQLite |
| Zaoui Adam | screens, widgets, stats |
| Salsouli Mohamed | logique, variables |

## 📖 Présentation du projet

BusWatch Campus est une application mobile collaborative permettant aux étudiants de consulter les lignes de bus universitaires, de signaler le passage des bus et de connaître leur heure d'arrivée estimée (ETA).

## 🚀 Fonctionnalités prévues

- Consultation des lignes de bus.
- Recherche par ligne ou arrêt.
- Affichage des arrêts de chaque ligne.
- Signalement du passage d'un bus.
- Signalement des retards, pannes et bus complets.
- Indication du niveau d'affluence.
- Calcul de l'heure d'arrivée estimée (ETA).
- Système anti-spam de 2 minutes.
- Stockage local avec SQLite.

## 🛠️ Technologies utilisées

- Flutter
- Dart
- SQLite
- Sqflite
- Path
- Intl
- Android Studio
- Git & GitHub

## 📂 Architecture du projet

```text
lib/
├── models/
│   ├── bus_line.dart
│   ├── bus_stop.dart
│   └── report.dart
├── data/
│   ├── db_helper.dart
│   ├── demo_seeder.dart
│   └── bus_repository.dart
├── services/
│   └── eta_calculator.dart
├── screens/
│   ├── home_screen.dart
│   ├── line_detail_screen.dart
│   └── add_report_screen.dart
├── widgets/
└── main.dart
```

## ⚙️ Installation et exécution

Cloner le dépôt :

```bash
git clone https://github.com/AmriAnasse1444/buswatch_campus.git
cd buswatch_campus
```

Installer les dépendances :

```bash
flutter pub get
```

Lancer l'application sur un appareil Android :

```bash
flutter run
```

## 🌿 Organisation Git

- `main` : branche principale.
- `feat/models-data` : modèles et base de données.
- `feat/services` : logique métier et calcul ETA.
- `feat/ui` : interfaces utilisateur.

Chaque fonctionnalité est développée dans une branche dédiée avant sa fusion dans la branche principale.

## 📌 État du projet

🚧 Projet en cours de développement.

Projet académique réalisé dans le cadre du module
Développement Mobile — ILCS S3, EST Nador.

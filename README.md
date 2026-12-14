# BusWatch Campus

Application mobile Flutter de suivi collaboratif des bus pour les étudiants du campus de Nador.
Les utilisateurs signalent où se trouve un bus, son état et son affluence ; l'application en
déduit l'heure d'arrivée estimée aux arrêts suivants.

## Sommaire

1. [Contexte, problématique et objectif](#1-contexte-problématique-et-objectif)
2. [Fonctionnalités](#2-fonctionnalités)
3. [Technologies](#3-technologies)
4. [Architecture](#4-architecture)
5. [Fonctionnement détaillé](#5-fonctionnement-détaillé)
6. [Répartition des responsabilités](#6-répartition-des-responsabilités)
7. [Installation et exécution](#7-installation-et-exécution)
8. [Tests et analyse statique](#8-tests-et-analyse-statique)
9. [Générer l'APK release](#9-générer-lapk-release)
10. [État d'avancement et limites connues](#10-état-davancement-et-limites-connues)

---

## 1. Contexte, problématique et objectif

**Contexte.** Les étudiants se déplacent entre les quartiers de la ville et les sites
universitaires (Gare, Centre-Ville, EST Nador, FPN Nador, Cité Universitaire…) en bus. Les
données de démonstration du projet reprennent quatre lignes de Nador.

**Problématique.** Les passages des bus sont irréguliers et l'information en temps réel manque :
un étudiant ne sait pas si le bus est déjà passé, s'il est en retard, complet ou en panne.

**Objectif.** Permettre aux étudiants de partager ces informations eux-mêmes. Un signalement
indique la ligne, l'arrêt, l'état du bus et l'affluence. À partir du dernier signalement,
l'application estime l'heure d'arrivée du bus aux arrêts suivants. Un mécanisme anti-spam limite
la fréquence des signalements pour garder des données exploitables.

## 2. Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| Consultation des lignes | Liste des lignes de bus, avec leurs arrêts dans l'ordre du trajet. |
| Recherche | Recherche par nom de ligne **ou** par nom d'arrêt. |
| Derniers signalements | Les signalements les plus récents sont affichés sur l'écran d'accueil. |
| Détail d'une ligne | Parcours de la ligne avec le dernier arrêt où le bus a été signalé et les heures estimées (ETA) aux arrêts suivants. |
| Signalement | Formulaire : ligne, arrêt, état (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et affluence (1 faible, 2 moyenne, 3 élevée). |
| Anti-spam | Un nouveau signalement sur la même ligne est refusé pendant 2 minutes. |
| Calcul de l'ETA | Heures d'arrivée estimées, calculées en cumulant les durées entre arrêts. |
| Stockage local | Les données sont conservées sur le téléphone dans une base SQLite. |

## 3. Technologies

| Technologie | Version | Rôle |
|---|---|---|
| **Flutter** / **Dart** | SDK Dart `^3.14.0` | Interface mobile et logique applicative. |
| **SQLite** | — | Base de données locale embarquée. |
| **sqflite** | `^2.3.3` | Accès à SQLite depuis Flutter (Android, iOS, macOS). |
| **path** | `^1.9.0` | Construction du chemin du fichier de base de données. |
| **intl** | `0.20.3` | Dépendance déclarée pour le formatage des dates et heures. |
| **material_ui** | `^1.1.0` | Composants d'interface (Material). |

## 4. Architecture

Le code est organisé en quatre couches. Les écrans ne parlent jamais directement à SQLite : ils
passent par le repository.

```
lib/
├── main.dart                  Point d'entrée, thème de l'application
├── models/                    MODELS : objets métier
│   ├── bus_line.dart            BusLine   (id, name)
│   ├── bus_stop.dart            BusStop   (id, lineId, name, stopOrder, minsFromPrev)
│   └── report.dart              Report    (id, lineId, stopId, status, crowdLevel, createdAt)
├── data/                      DATA : persistance SQLite
│   ├── db_helper.dart           Ouverture et création de la base buswatch.db
│   ├── bus_repository.dart      Point d'accès unique aux données
│   └── demo_seeder.dart         Données de démonstration (4 lignes de Nador)
├── services/                  SERVICES : règles métier, sans accès au stockage
│   ├── anti_spam.dart           Règle des 2 minutes entre deux signalements
│   └── eta_calculator.dart      Calcul des heures d'arrivée estimées
├── screens/                   UI : écrans et accès aux données du formulaire
│   ├── home_screen.dart                     Accueil : recherche, lignes, derniers signalements
│   ├── line_detail_screen.dart              Détail d'une ligne et ETA
│   ├── add_report_screen.dart               Formulaire de signalement
│   ├── report_form_gateway.dart             Contrat de données du formulaire + version en mémoire (tests)
│   └── repository_report_form_gateway.dart  Implémentation branchée sur BusRepository
└── widgets/                   UI : composants réutilisables
    └── crowd_indicator, line_card, report_tile, status_badge, stop_timeline_tile
```

### Base de données

Fichier `buswatch.db` (version 1, clés étrangères activées), trois tables :

- `bus_lines(id, name)`
- `bus_stops(id, line_id, name, stop_order, mins_from_prev)`
- `reports(id, line_id, stop_id, status, crowd_level, created_at)`

`created_at` est stocké en texte ISO 8601 (`DateTime.toIso8601String()`), `status` en texte
(`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`).

### BusRepository

| Méthode | Rôle |
|---|---|
| `getAllLines()` | Toutes les lignes. |
| `searchLines(String query)` | Recherche par nom de ligne ou d'arrêt. |
| `getStopsByLine(int lineId)` | Arrêts d'une ligne, triés par `stop_order`. |
| `getLatestReports({int limit = 5})` | Derniers signalements, du plus récent au plus ancien. |
| `getLastReportForLine(int lineId)` | Dernier signalement d'une ligne (ETA et anti-spam). |
| `insertReport(Report report)` | Enregistre un signalement et renvoie son identifiant. |

## 5. Fonctionnement détaillé

### Signalement

`AddReportScreen` est un formulaire en français adapté aux smartphones.

1. L'utilisateur choisit une **ligne**, puis un **arrêt** de cette ligne. Changer de ligne
   réinitialise l'arrêt. Un `lineId` optionnel permet de présélectionner la ligne.
2. Il choisit l'**état** du bus et l'**affluence** avec des `ChoiceChip`.
3. Les quatre champs sont obligatoires ; une erreur s'affiche sous chaque champ manquant.
4. À l'envoi, le bouton est verrouillé pour empêcher les doubles soumissions.
5. L'écran lit le dernier signalement de la ligne et interroge l'anti-spam. Si l'envoi est
   autorisé, le signalement est inséré dans SQLite, un message de confirmation s'affiche et
   l'écran se ferme avec `Navigator.pop(context, true)` pour que l'écran précédent se rafraîchisse.

L'accès aux données passe par l'interface `ReportFormGateway`. `RepositoryReportFormGateway`
(utilisée par défaut) s'appuie sur le vrai `BusRepository` ; `InMemoryReportFormGateway`
permet de tester le formulaire sans base de données.

### Anti-spam

`AntiSpam` est un service **sans état** : il ne garde aucun historique en mémoire. L'appelant lui
fournit la date du dernier signalement de la ligne, lue dans SQLite via
`getLastReportForLine(...).createdAt`, ou `null` s'il n'y en a pas.

| Méthode | Résultat |
|---|---|
| `canReport(DateTime? lastReportAt, {DateTime? now})` | `true` s'il n'y a pas de signalement précédent ou si au moins 2 minutes se sont écoulées (exactement 2 minutes suffisent). |
| `remainingSeconds(DateTime? lastReportAt, {DateTime? now})` | Secondes restantes, arrondies à la seconde supérieure ; `0` si l'envoi est autorisé. |

Le blocage est propre à chaque ligne. Comme il repose sur la date enregistrée en base, il survit
à un redémarrage de l'application. Si l'envoi est bloqué, le formulaire affiche
« Réessayez dans X secondes » et n'enregistre rien.

### Calcul de l'ETA

`EtaCalculator.compute(List<BusStop> stops, Report report)` est une méthode statique qui renvoie
une `Map<int, DateTime>` : identifiant de l'arrêt → heure d'arrivée estimée.

1. Les arrêts sont triés par `stopOrder`.
2. On repère l'arrêt du signalement (`report.stopId`).
3. Pour chaque arrêt **suivant**, on additionne cumulativement les `minsFromPrev` et on ajoute ce
   total à `report.createdAt`.

Exemple : signalement à 08h10 ; durées de 6, 8 et 4 minutes vers les arrêts suivants → ETA à
**08h16**, **08h24** et **08h28**. Le passage de minuit est géré (les heures passent au jour
suivant).

Cas limites : aucun ETA pour l'arrêt signalé ni pour les arrêts déjà dépassés ; résultat vide si la
liste d'arrêts est vide ou si l'arrêt signalé n'y figure pas ; un arrêt sans identifiant n'apparaît
pas dans le résultat, mais sa durée reste comptée. Côté interface, le détail d'une ligne ignore un
signalement vieux de plus de 90 minutes (`kReportMaxAge`).

## 6. Répartition des responsabilités

Le projet est réalisé par un groupe de trois étudiants, chacun sur une branche dédiée.

| Membre | Branche | Responsabilités |
|---|---|---|
| **Membre 1** : interface | `feat/ui-home` | Thème et `main.dart`, écran d'accueil (recherche, lignes, derniers signalements), détail d'une ligne, widgets réutilisables (`line_card`, `report_tile`, `status_badge`, `crowd_indicator`, `stop_timeline_tile`). |
| **Membre 2** : données | `feat/sqlite-data` | Modèles `BusLine`, `BusStop` et `Report`, `DbHelper` (schéma SQLite), `BusRepository`, `DemoSeeder` (données de Nador), dépendances `sqflite`, `path` et `intl`. |
| **Membre 3** : signalement et ETA | `feat/report-eta` | Formulaire de signalement (`AddReportScreen` et son accès aux données), service `AntiSpam`, service `EtaCalculator`, tests unitaires et de widget associés. |

## 7. Installation et exécution

### Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) avec un SDK Dart compatible `^3.14.0`
  (vérifier avec `flutter --version`).
- Android Studio (SDK Android) et un émulateur ou un téléphone Android.
- Git.

### Installation

```bash
git clone https://github.com/ayada625/buswatch-campus.git
cd buswatch-campus
flutter pub get
flutter doctor        # vérifie l'environnement
```

### Exécution

```bash
flutter devices                   # liste les appareils disponibles
flutter emulators --launch <id>   # démarre un émulateur Android, si besoin
flutter run -d <id_appareil>
```

> `sqflite` fonctionne sur Android, iOS et macOS. Les cibles Windows, Linux et web ne sont pas
> prises en charge par la configuration actuelle (il faudrait ajouter `sqflite_common_ffi`).

## 8. Tests et analyse statique

```bash
flutter analyze lib test    # analyse statique
flutter test                # tous les tests
```

Tests ciblés :

```bash
flutter test test/anti_spam_test.dart
flutter test test/eta_calculator_test.dart
flutter test test/add_report_screen_test.dart
flutter test test/repository_report_form_gateway_test.dart
```

| Fichier de test | Contenu |
|---|---|
| `anti_spam_test.dart` | Aucun signalement précédent, après 1 minute, exactement 2 minutes, après 3 minutes, arrondi des secondes. |
| `eta_calculator_test.dart` | Exemple 08h10, dernier arrêt, liste vide, arrêt intermédiaire, minuit, arrêt inconnu, désordre, arrêt sans identifiant. |
| `add_report_screen_test.dart` | Validation des champs, présélection de la ligne, réinitialisation de l'arrêt, envoi réussi, blocage anti-spam, double soumission. |
| `repository_report_form_gateway_test.dart` | Conversion lignes et arrêts, `createdAt` pour l'anti-spam, insertion du `Report` (avec un faux repository, sans base SQLite). |

## 9. Générer l'APK release

```bash
flutter build apk --release
```

Le fichier est produit dans `build/app/outputs/flutter-apk/app-release.apk`.

> La configuration actuelle signe l'APK release avec la clé de **debug** (réglage par défaut du
> modèle Flutter). Il convient pour des tests et une démonstration, pas pour une publication sur
> le Play Store, qui demanderait une clé de signature dédiée.

## 10. État d'avancement et limites connues

- **Données locales uniquement.** Les signalements sont stockés dans la base SQLite de chaque
  téléphone. Il n'y a **pas de synchronisation en ligne** : une synchronisation (par exemple avec
  Firebase) n'est **pas implémentée** et reste une piste d'évolution.
- **Anti-spam local.** Il s'appuie sur la base du téléphone ; il ne peut pas empêcher un même
  utilisateur de signaler depuis un autre appareil.
- **Initialisation de la base.** `DemoSeeder.seedIfEmpty()` doit être appelé au démarrage
  (`WidgetsFlutterBinding.ensureInitialized()` puis le seeder, avant `runApp`) pour que la base
  contienne les données de démonstration. `main.dart` ne le fait pas encore.
- **Intégration en cours entre les branches.** Les écrans du Membre 1 s'appuient sur des
  éléments qui ne sont pas encore tous présents dans le dépôt (par exemple `ui_deps.dart`,
  `ui_utils.dart`, et des champs de `BusLine` tels que `code` ou `colorHex`).
- **Test par défaut obsolète.** `test/widget_test.dart` est le test du compteur généré par
  Flutter ; il ne correspond plus à l'application et doit être remplacé.

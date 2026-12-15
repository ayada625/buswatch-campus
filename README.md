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
10. [Limites connues et évolutions possibles](#10-limites-connues-et-évolutions-possibles)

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
| Recherche | Un champ de recherche filtre la liste des lignes par numéro ou nom de ligne **et** par nom d'arrêt (insensible à la casse, sensible aux accents). |
| Derniers signalements | Les signalements de moins de 30 minutes sont affichés sur l'écran d'accueil. |
| Lignes favorites | L'étoile d'une carte met la ligne en favori : les favorites sont affichées en premier (table SQLite `favorites`). |
| Détail d'une ligne | Parcours de la ligne avec le dernier arrêt où le bus a été signalé et les heures estimées (ETA) aux arrêts suivants. Un signalement de plus de **30 minutes** est périmé : il ne sert plus à l'ETA et l'écran affiche « Aucun signalement récent ». |
| Signalement | Formulaire : ligne, arrêt, état (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et affluence (1 faible, 2 moyenne, 3 élevée). |
| Anti-spam | Un nouveau signalement sur la même ligne est refusé pendant 2 minutes, avec un compte à rebours « Réessayez dans 1:42 ». |
| Calcul de l'ETA | Heures d'arrivée estimées, calculées en cumulant les durées entre arrêts. |
| Menu et historique | Menu latéral (accueil, nouveau signalement, historique, statistiques). L'historique liste tous les signalements enregistrés, regroupés par jour (Aujourd'hui, Hier, date) et filtrables par état. |
| Statistiques | Camembert des états de tous les signalements enregistrés, avec nombres et pourcentages (`fl_chart`). |
| Actualisation | Tirer vers le bas recharge l'accueil, le détail d'une ligne, l'historique et les statistiques. |
| Français et arabe | Choix de la langue dans le menu latéral, mémorisé sur le téléphone ; l'arabe s'affiche de droite à gauche. |
| Carte | Arrêts et itinéraire d'une ligne sur Google Maps (voir « Clé Google Maps »). |
| Mode clair et sombre | L'application suit le réglage du téléphone. |
| Icône | Icône de bus propre à l'application (`flutter_launcher_icons`). |
| Design animé | Thème bleu, cartes en verre dépoli, logos de bus, en-tête qui se réduit au défilement, apparition en cascade des listes, transitions de pages avec animation Hero, boutons réactifs au toucher. Les animations se coupent si l'option « réduire les animations » du téléphone est active. |
| Stockage local | Les données sont conservées sur le téléphone dans une base SQLite, créée et remplie avec 4 lignes de Nador au premier lancement. |

## 3. Technologies

| Technologie | Version | Rôle |
|---|---|---|
| **Flutter** / **Dart** | SDK Dart `^3.14.0` | Interface mobile et logique applicative. |
| **SQLite** | — | Base de données locale embarquée. |
| **sqflite** | `^2.3.3` | Accès à SQLite depuis Flutter (Android, iOS, macOS). |
| **path** | `^1.9.0` | Construction du chemin du fichier de base de données. |
| **intl** | `0.20.3` | Formatage des heures à l'écran (`DateFormat('HH:mm')`, par exemple « 08:16 » pour une ETA), dans `widgets/ui_utils.dart`. |
| **material_ui** | `^1.1.0` | Composants d'interface (Material). |
| **google_maps_flutter** | `^2.20.1` | Carte intégrée. |
| **url_launcher** | `^6.3.3` | Ouverture des arrêts dans Google Maps. |
| **shared_preferences** | `^2.5.6` | Mémorisation de la langue. |
| **fl_chart** | `^1.3.2` | Camembert de l'écran Statistiques. |
| **flutter_launcher_icons** | `^0.14.4` (développement) | Génération de l'icône Android. |

## 4. Architecture

Le code est organisé en quatre couches. Les écrans ne parlent jamais directement à SQLite : ils
passent par le repository.

```
lib/
├── main.dart                  Point d'entrée : initialise SQLite et DemoSeeder, puis thème et HomeScreen
├── l10n/
│   ├── app_strings.dart       Textes français et arabes (context.tr)
│   └── locale_controller.dart Langue choisie
├── theme/
│   ├── app_theme.dart         Thèmes clair et sombre (AppTheme) et couleurs communes
│   └── app_palette.dart       Couleurs propres à chaque mode (context.palette)
├── models/                    MODELS : objets métier
│   ├── bus_line.dart            BusLine   (id, name)
│   ├── bus_stop.dart            BusStop   (id, lineId, name, stopOrder, minsFromPrev)
│   └── report.dart              Report    (id, lineId, stopId, status, crowdLevel, createdAt)
├── data/                      DATA : persistance SQLite
│   ├── db_helper.dart           Ouverture et création de la base buswatch.db
│   ├── bus_repository.dart      Point d'accès unique aux données
│   ├── stop_locations.dart      Coordonnées des arrêts et liens Google Maps
│   └── demo_seeder.dart         Données initiales : 4 lignes de Nador (5 à 6 arrêts chacune) + 2 signalements
├── services/                  SERVICES : règles métier, sans accès au stockage
│   ├── anti_spam.dart           Règle des 2 minutes entre deux signalements
│   ├── report_freshness.dart    Un signalement expire après 30 minutes
│   └── eta_calculator.dart      Calcul des heures d'arrivée estimées
├── screens/                   UI : écrans et accès aux données du formulaire
│   ├── home_screen.dart                     Accueil : en-tête animé, recherche, lignes, derniers signalements
│   ├── history_screen.dart                  Historique des signalements (par jour, filtre par état)
│   ├── statistics_screen.dart               Camembert des états
│   ├── map_screen.dart                      Carte d'une ligne
│   ├── line_detail_screen.dart              Détail d'une ligne et ETA
│   ├── add_report_screen.dart               Formulaire de signalement
│   ├── report_form_gateway.dart             Contrat de données du formulaire + version en mémoire (tests)
│   └── repository_report_form_gateway.dart  Implémentation branchée sur BusRepository
└── widgets/                   UI : composants réutilisables
    ├── line_card.dart           Carte d'une ligne (code, nom, nombre d'arrêts)
    ├── report_tile.dart         Ligne d'un signalement récent
    ├── status_badge.dart        Pastille d'état (PASSAGE, COMPLET, RETARD, PANNE)
    ├── crowd_indicator.dart     Indicateur d'affluence (1 à 3)
    ├── stop_timeline_tile.dart  Arrêt dans la frise du parcours (avec ETA)
    ├── ui_utils.dart            Code et couleur d'une ligne, formatHm, relativeTime
    ├── app_background.dart      Fond dégradé et GradientScaffold
    ├── glass_card.dart          Carte en verre dépoli
    ├── bus_mark.dart            Logo de bus dessiné en code et pastille BusLogoTile
    ├── route_animation.dart     Bus animé le long d'un trajet (en-tête de l'accueil)
    ├── glow_button.dart         Bouton lumineux (halo qui pulse)
    ├── pressable.dart           Effet d'appui et retour haptique
    ├── fade_slide_in.dart       Apparition en cascade des listes
    ├── pulse.dart               Anneau pulsant (point « en direct », bus signalé)
    ├── app_route.dart           Transition de page (fondu, glissement, zoom)
    └── app_drawer.dart          Menu latéral
```

### Données initiales

`DemoSeeder.seedIfEmpty()` est appelé dans `main()` avant `runApp`. Il ne remplit la base que si
elle est vide : 4 lignes (Gare — Centre-Ville — EST Nador, Selouane — Centre-Ville — FPN,
Beni Ensar — Corniche — FPN, Cité Universitaire — EST Nador), avec 5 ou 6 arrêts par ligne et
2 signalements de démonstration.

### Base de données

Fichier `buswatch.db` (version 2, clés étrangères activées), quatre tables. Une base créée en
version 1 est mise à niveau sans perte : seule la table `favorites` est ajoutée.

- `bus_lines(id, name)`
- `bus_stops(id, line_id, name, stop_order, mins_from_prev)`
- `reports(id, line_id, stop_id, status, crowd_level, created_at)`
- `favorites(line_id)`

`created_at` est stocké en texte ISO 8601 (`DateTime.toIso8601String()`), `status` en texte
(`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`).

### BusRepository

| Méthode | Rôle |
|---|---|
| `getAllLines()` | Toutes les lignes. |
| `searchLines(String query)` | Lignes dont le nom **ou** dont un arrêt correspond à la requête (SQL `LIKE`). |
| `getStopsByLine(int lineId)` | Arrêts d'une ligne, triés par `stop_order`. |
| `getLatestReports({int limit = 5})` | Derniers signalements, du plus récent au plus ancien. |
| `getLastReportForLine(int lineId)` | Dernier signalement d'une ligne (ETA et anti-spam). |
| `getFavoriteLineIds()` / `setFavorite(int lineId, bool favorite)` | Lire et modifier les lignes favorites. |
| `getStatusCounts()` | Nombre de signalements par état (statistiques). |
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
pas dans le résultat, mais sa durée reste comptée.

**Durée de validité.** Côté interface, le détail d'une ligne ignore un signalement vieux de plus
de 30 minutes (`kReportMaxAge`, dans `services/report_freshness.dart`) : sans signalement récent, aucune
ETA n'est affichée.

## 6. Répartition des responsabilités

Le projet est réalisé par un groupe de trois étudiants, chacun sur une branche dédiée.

| Membre | Branche | Responsabilités |
|---|---|---|
| **Aya Dahmani** : interface | `feat/ui-home` | Thème et `main.dart`, écran d'accueil (recherche, lignes, derniers signalements), détail d'une ligne, widgets réutilisables et `ui_utils.dart`. |
| **Fatima zahrae kerroum** : données | `feat/sqlite-data` | Modèles `BusLine`, `BusStop` et `Report`, `DbHelper` (schéma SQLite), `BusRepository`, `DemoSeeder` (données de Nador), dépendances `sqflite`, `path` et `intl`. |
| **Mohammad sammari** : signalement et ETA | `feat/report-eta` | Formulaire de signalement (`AddReportScreen` et son accès aux données), service `AntiSpam`, service `EtaCalculator`, tests unitaires et de widget associés. |

sur la branche fix/integration(PR #4), puis les améliorations surfeat/ui-redesign (PR #5).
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

Au premier lancement, l'application crée la base `buswatch.db` et y insère les données initiales.
Pour repartir d'une base vierge, effacer les données de l'application (par exemple
`adb shell pm clear com.example.buswatch_campus`).

> `sqflite` fonctionne sur Android, iOS et macOS. Les cibles Windows, Linux et web ne sont pas
> prises en charge par la configuration actuelle (il faudrait ajouter `sqflite_common_ffi`).

### Clé Google Maps

Sans clé, l'écran Carte liste les arrêts et les ouvre dans l'application Google Maps. Pour
afficher la carte dans BusWatch :

1. Sur [Google Cloud Console](https://console.cloud.google.com/), créer un projet, activer la
   facturation, puis l'API **Maps SDK for Android**.
2. Créer une clé API et la restreindre à l'application Android
   (`com.example.buswatch_campus` et l'empreinte SHA-1 de la clé de signature).
3. Ajouter dans `android/local.properties` (ignoré par Git) :

   ```properties
   MAPS_API_KEY=votre_cle
   ```

4. Relancer `flutter run`.

Les coordonnées des arrêts (`lib/data/stop_locations.dart`) viennent d'OpenStreetMap
(© contributeurs OpenStreetMap). Plusieurs sont approximatives et quatre arrêts n'en ont pas :
à vérifier et compléter.

## 8. Tests et analyse statique

```bash
flutter analyze             # analyse statique
flutter test                # tous les tests
```

Tests ciblés :

```bash
flutter test test/anti_spam_test.dart
flutter test test/eta_calculator_test.dart
flutter test test/add_report_screen_test.dart
flutter test test/repository_report_form_gateway_test.dart
flutter test test/widget_test.dart
flutter test test/home_history_screens_test.dart
```

| Fichier de test | Contenu |
|---|---|
| `anti_spam_test.dart` | Aucun signalement précédent, après 1 minute, exactement 2 minutes, après 3 minutes, arrondi des secondes. |
| `eta_calculator_test.dart` | Exemple 08h10, dernier arrêt, liste vide, arrêt intermédiaire, minuit, arrêt inconnu, désordre, arrêt sans identifiant. |
| `add_report_screen_test.dart` | Validation des champs, présélection de la ligne, réinitialisation de l'arrêt, envoi réussi, blocage anti-spam et compte à rebours, double soumission. |
| `repository_report_form_gateway_test.dart` | Conversion lignes et arrêts, `createdAt` pour l'anti-spam, insertion du `Report` (avec un faux repository, sans base SQLite). |
| `widget_test.dart` | Code de ligne, `formatHm`, `relativeTime`, format du compte à rebours, expiration et widget `LineCard`. |
| `home_history_screens_test.dart` | Accueil (lignes, recherche par ligne et par arrêt, aucun résultat, menu), favoris, expiration à 30 minutes, statistiques, historique, mode clair, arabe et carte, avec un faux repository et les animations réduites. |

## 9. Générer l'APK release

Pour régénérer l'icône après une modification du logo :

```bash
flutter test tool/generate_icon_test.dart
dart run flutter_launcher_icons
```

Puis, pour l'APK :

```bash
flutter build apk --release
```

Le fichier est produit dans `build/app/outputs/flutter-apk/app-release.apk`.

> La configuration actuelle signe l'APK release avec la clé de **debug** (réglage par défaut du
> modèle Flutter). Il convient pour des tests et une démonstration, pas pour une publication sur
> le Play Store, qui demanderait une clé de signature dédiée.

## 10. Limites connues et évolutions possibles

- **Données locales uniquement.** Les signalements sont stockés dans la base SQLite de chaque
  téléphone, sans synchronisation en ligne. Une synchronisation (par exemple avec Firebase) n'est
  **pas implémentée** : elle n'est pas obligatoire pour ce projet et reste une piste d'évolution.
- **Anti-spam local.** Il s'appuie sur la base du téléphone ; il ne peut pas empêcher un même
  utilisateur de signaler depuis un autre appareil.
- **Recherche sensible aux accents.** La recherche ignore la casse, mais « hopital » ne trouve pas
  « Hôpital Hassani ».
- **Plateformes.** Seuls Android, iOS et macOS sont pris en charge par `sqflite` (voir section 7).
- **Couche SQLite non testée automatiquement.** `DbHelper`, `DemoSeeder` et `BusRepository` sont
  vérifiés à la main sur l'émulateur ; les tests automatiques utilisent un faux repository.
- **Signature de l'APK.** Clé de debug (voir section 9).

# Color Sort Puzzle Kids

Application mobile Flutter de puzzle de tri de couleurs.

## Prérequis

- Flutter SDK 3.2+
- Android Studio / SDK Android (min SDK 23)

## Installation

```bash
cd Puzzle
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

## Structure

- `lib/core` — constantes, services (AdMob, stockage, sons)
- `lib/features` — écrans et logique de jeu
- `lib/shared` — widgets réutilisables
- `assets/levels/levels.json` — 100 niveaux

## AdMob

Les IDs de test Google sont configurés par défaut dans `lib/core/constants/ad_unit_ids.dart`.
Remplacez-les par vos IDs de production avant publication.

## Sons

Des fichiers WAV silencieux de développement sont inclus dans `assets/sounds/`.
Remplacez-les par de vrais effets sonores (tap, pour, success, error, victory) avant publication.

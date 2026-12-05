# Songo

Jeu traditionnel du Songo (Songo'o) : solo contre l'IA ou à deux joueurs, avec tutoriel, règles et profil/statistiques. Application Flutter hors-ligne (Android, Web) et PWA.

## Prérequis

- Flutter 3.47+ (Dart 3.13+)
- Android SDK (pour le build APK)

## Lancer en développement

```bash
flutter pub get
flutter run -d linux              # bureau : rechargement à chaud complet
flutter run -d chrome --release   # aperçu Chrome (le mode debug peut échouer avec Chrome récent)
flutter build web                 # puis servir build/web
```

> Note : sur Flutter 3.47.5, `flutter run -d chrome` en mode **debug** peut échouer
> (`Failed to establish connection with the web debug service` / `WebkitDebugger.enable`),
> car le service de debug DWDS n'est pas compatible avec les Chrome très récents.
> Utilise `flutter run -d chrome --release`, `flutter run -d linux`, ou mets Flutter à jour.
> Pense aussi à garder de l'espace disque libre : Gradle et dart2js ont besoin de plusieurs Go.

## Vérifications

```bash
flutter analyze
flutter test
flutter build web
flutter build apk --release
```

## Structure

- `lib/engine/` : moteur de jeu pur (règles, IA) + tests
- `lib/features/` : accueil, tutoriel, règles, profil, partie
- `lib/data/` : modèles et repositories (SharedPreferences)
- `assets/` : polices embarquées (Poppins, Fraunces), images, sons
- `pwa/` : version web installable (PWA) déployée sur Vercel
- `.github/workflows/` : CI (analyse + tests) et release APK sur tag `v*`

## Publication

- PWA : déployer le dossier `pwa/` sur Vercel.
- APK : créer un tag `v*` pour déclencher la release GitHub (artefact `songo.apk`).

## Licence

Projet privé (`publish_to: none`).

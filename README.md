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

### PWA (Vercel, intégration Git)

Le dossier `pwa/` est statique et prêt à être servi tel quel ; `pwa/vercel.json`
porte les en-têtes (service worker non mis en cache, manifest, `X-Frame-Options`).

Configuration du projet dans le dashboard Vercel :

| Réglage | Valeur |
| --- | --- |
| Import | `stevetelecom/songo`, branche `main` |
| Root Directory | `pwa` |
| Framework Preset | `Other` |
| Build Command | *vide* |
| Output Directory | `.` |

Chaque push sur `main` qui touche `pwa/` redéploie automatiquement. Pour forcer
le renouvellement du cache hors-ligne, incrémenter `VERSION` dans `pwa/sw.js`.

### APK

Créer un tag `v*` pour déclencher la release GitHub (artefact `songo.apk`).

## Licence

Projet privé (`publish_to: none`).

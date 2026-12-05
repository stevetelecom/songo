# Songo

Jeu traditionnel du Songo (Songo'o) : solo contre l'IA ou à deux joueurs, avec tutoriel, règles et profil/statistiques. Application Flutter hors-ligne (Android, Web) et PWA.

- **PWA (iPhone, Android, ordinateur)** : https://songo-pwa.vercel.app/
- **APK Android** : https://github.com/stevetelecom/songo/releases/latest/download/songo.apk
- **Empreinte SHA-256** : https://github.com/stevetelecom/songo/releases/latest/download/songo.apk.sha256
- **Toutes les versions** : https://github.com/stevetelecom/songo/releases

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
flutter build apk --release --target-platform android-arm,android-arm64
```

## Structure

- `lib/engine/` : moteur de jeu pur (règles, IA) + tests
- `lib/core/i18n/` : traductions français / anglais et provider de langue
- `lib/features/` : accueil, tutoriel, règles, profil, partie
- `lib/data/` : modèles et repositories (SharedPreferences)
- `assets/google_fonts/` : polices embarquées (Poppins, Fraunces) chargées hors-ligne
- `assets/images/`, `assets/sounds/` : icônes et effets sonores
- `pwa/` : version web installable (PWA) déployée sur Vercel
- `.github/workflows/` : CI (analyse + tests) et release APK sur tag `v*`

## Publication

### APK Android (version 1.0.2)

Le build est limité aux architectures réellement utilisées (`android-arm` et
`android-arm64`) : l'APK ne contient plus les bibliothèques `x86_64`, ce qui
réduit fortement sa taille.

```bash
flutter build apk --release --target-platform android-arm,android-arm64
```

Le fichier produit est `build/app/outputs/flutter-apk/app-release.apk`.
Le workflow `.github/workflows/release.yml` exécute la même commande, renomme
l'artefact en `songo.apk`, publie son empreinte `songo.apk.sha256` puis crée la
release GitHub. Un tag `v*` suffit à déclencher l'envoi ; le dépôt doit rester
public pour que le lien `releases/latest/download` soit accessible sans compte.

### Installer l'APK sur Android

1. Ouvrir le lien APK ci-dessus depuis le téléphone et télécharger le fichier.
2. Autoriser l'installation depuis cette source : Android demande « Autoriser
   depuis cette source » (Paramètres > Applications > Accès spéciaux >
   Installer des applications inconnues). Sur certains téléphones, Play Protect
   affiche un avertissement : choisir « Installer quand même » après avoir
   vérifié l'empreinte.
3. Ouvrir `songo.apk` puis « Installer ». L'application apparaît sous le nom
   **Songo**.

Vérifier l'intégrité du fichier avant installation :

```bash
# Linux / macOS
sha256sum songo.apk        # ou : shasum -a 256 songo.apk
# Windows PowerShell
Get-FileHash songo.apk -Algorithm SHA256
```

Le résultat doit être identique au contenu de `songo.apk.sha256`.

### Installer sur iPhone (PWA)

L'App Store n'est pas nécessaire et aucun fichier IPA n'est distribué : la PWA
s'installe depuis Safari.

1. Ouvrir https://songo-pwa.vercel.app/ dans **Safari** (pas Chrome).
2. Toucher le bouton **Partager**, puis **Sur l'écran d'accueil**.
3. Valider : l'icône Songo apparaît comme une application. Le service worker
   (`songo-v3`) conserve le jeu en cache ; après la première ouverture, il
   fonctionne en mode avion.

### Mettre à jour la PWA (Vercel, intégration Git)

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

### Deux joueurs : même appareil uniquement

Le mode « Deux joueurs » se joue à deux sur le **même** téléphone ou le même
navigateur. Il n'y a ni serveur, ni compte, ni connexion réseau : un joueur sur
la PWA ne peut pas affronter un joueur sur l'APK. Une partie en ligne
inter-plateformes demanderait un backend et sort du périmètre de la version 1.0.

## Licence

Projet privé (`publish_to: none`).

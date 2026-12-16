<p align="center">
  <img src=".github/readme/banner.jpg" alt="Save Status, keep what matters" width="100%">
</p>

# Save Status

Une app Android pour voir et enregistrer les statuts WhatsApp et WhatsApp Business directement dans la galerie du téléphone. Développée par **Altplus**, avec Flutter.

**[Télécharger l'APK](https://github.com/dimitrimabom/save-status/releases/latest)**

## Aperçu

<p align="center">
  <img src=".github/readme/01-statuts.jpg" alt="Tous les statuts dans une galerie" width="19%">
  <img src=".github/readme/02-visionneuse.jpg" alt="Visionneuse avec zoom" width="19%">
  <img src=".github/readme/03-selection.jpg" alt="Sélection multiple" width="19%">
  <img src=".github/readme/04-telechargements.jpg" alt="Page Téléchargements" width="19%">
  <img src=".github/readme/05-mode-sombre.jpg" alt="Mode sombre" width="19%">
</p>

<sub>Visuels issus des maquettes du projet.</sub>

## Fonctionnalités

- Affiche les statuts photo et vidéo déjà consultés dans WhatsApp ou WhatsApp Business
- Enregistre un ou plusieurs statuts dans la galerie (album `SaveStatus`)
- Visionneuse intégrée : zoom sur les photos, lecture des vidéos
- Partage des statuts vers d'autres apps
- Page « Téléchargements » pour retrouver ce qui a été enregistré
- Thème clair et sombre
- Français et anglais, selon la langue du téléphone ou au choix

## Vie privée

L'accès se limite aux dossiers que tu autorises. Les statuts sont lus et copiés sur le téléphone, sans compte à créer.

## Stack

- [Flutter](https://flutter.dev) / Dart 3, Material 3
- [Riverpod](https://riverpod.dev) pour l'état, [go_router](https://pub.dev/packages/go_router) pour la navigation
- [Drift](https://drift.simonbinder.eu) (SQLite) pour la base locale
- Kotlin et Storage Access Framework pour la lecture des dossiers Android

## Lancer le projet

Il faut Flutter 3.47+ et le SDK Android.

```sh
flutter pub get
flutter run
```

Les builds de debug s'installent sous le nom **Save Status Test** (`com.altplus.savestatus.test`), à côté de la version de production.

Tests et analyse :

```sh
flutter analyze
flutter test
```

## Build de production

Crée `android/key.properties` avec ta propre clé de signature (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`). Ce fichier et les keystores sont exclus de git.

```sh
# Google Play
flutter build appbundle --release

# APK compressé, pour un envoi direct
flutter build apk --release --split-per-abi -P compressLibs=true
```

## Structure

| Dossier | Contenu |
|---|---|
| `lib/app` | App, routeur, navigation, thème |
| `lib/core` | Services, modèles, base de données, traductions, composants |
| `lib/features` | Un dossier par écran ou fonctionnalité |
| `android` | Projet Android et pont Kotlin |
| `design` | Maquettes et design tokens |
| `doc` | Spécifications et suivi du projet |

iOS est en cours : le projet existe, mais seule la version Android est testée.

---

Save Status n'est ni affilié à WhatsApp ou à Meta, ni approuvé par eux. Respecte les personnes qui publient les statuts avant de les réutiliser.

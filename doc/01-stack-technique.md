# 01 — Stack technique

> Save Status — *Keep what matters.* — Développé par **Altplus**
> Application mobile **Android + iOS** pour découvrir, prévisualiser, enregistrer, organiser et partager
> les statuts (photos / vidéos) WhatsApp et WhatsApp Business. **Tout est traité sur l'appareil.**

## 1. Choix principal : Flutter

| Critère | Pourquoi Flutter |
|---|---|
| Une seule base de code | Android + iOS partagent 90 % de l'UI et de la logique (bibliothèque, viewer, réglages, pipeline d'enregistrement). |
| Design déjà prêt | Le handoff fournit `design/tokens/save_status_theme.dart` (ThemeData Material 3). |
| Déjà installé | Flutter **3.47.9 stable** + JDK 25 présents sur la machine. |
| Accès natif ciblé | Les parties impossibles en Dart pur (SAF Android, Share Extension iOS) passent par de petits modules natifs. |

Alternatives possibles (non retenues) : Kotlin/Compose + SwiftUI (2 bases de code), React Native.
Les règles du handoff restent valables quelle que soit la stack.

## 2. Vue d'ensemble

| Couche | Technologie |
|---|---|
| Langage | Dart 3 (null safety) |
| Framework UI | Flutter stable, **Material 3**, thème `ssTheme(Brightness)` |
| Gestion d'état | **Riverpod** (`flutter_riverpod` + `riverpod_annotation` / `riverpod_generator`) |
| Navigation | **go_router** — `StatefulShellRoute` pour les 4 onglets |
| Base de données locale | **Drift** (SQLite) — tables `SavedMedia`, `SourceConnection` |
| Fichiers | `path_provider` (stockage privé de l'app : `filesDir/media`, `Application Support/media`) |
| Hash / doublons | `crypto` (SHA-1 calculé en streaming pendant la copie) |
| Lecture vidéo | `video_player` (+ `chewie` facultatif pour les contrôles) |
| Zoom photo / swipe | `InteractiveViewer` + `PageView` (ou `photo_view`) |
| Import photos/vidéos | `image_picker` (Photo Picker Android 13+ / PHPicker iOS, sans permission) |
| Import fichiers | `file_picker` (ACTION_OPEN_DOCUMENT / UIDocumentPicker en copie) |
| Partage sortant | `share_plus` |
| Export galerie | `gal` (MediaStore Android / Photos *add-only* iOS, album « Save Status ») |
| Préférences | `shared_preferences` (thème, scan auto, notifications…) |
| Notifications (Android, opt-in) | `flutter_local_notifications` + `workmanager` (scan ≥ 1 h) |
| Haptique / Reduce Motion | `HapticFeedback`, `MediaQuery.disableAnimationsOf` |
| Icônes & splash | `flutter_launcher_icons`, `flutter_native_splash` (fond `#142D24`) |
| Polices | **Manrope** (titres) + **Inter** (UI), **embarquées en .ttf** dans `assets/fonts/` |
| i18n | `flutter_localizations` + `intl` (fichiers ARB) — anglais, français à confirmer |
| Canaux natifs | **Pigeon** (canaux typés Dart ↔ Kotlin / Swift) |

> Les polices sont embarquées (pas de `google_fonts` en téléchargement) : l'app ne doit faire
> **aucun appel réseau** hors ouverture de pages (confidentialité, support, store) dans le navigateur.

## 3. Modules natifs

### Android (Kotlin, via Pigeon)
| Service | Rôle |
|---|---|
| `SafService` | `ACTION_OPEN_DOCUMENT_TREE` avec `EXTRA_INITIAL_URI` sur `.Statuses`, `takePersistableUriPermission`, validation du dossier, liste des URIs persistées |
| `StatusScanner` | `DocumentsContract.buildChildDocumentsUriUsingTree` → nom, mime, taille, date ; miniatures (`loadThumbnail`) et durées (`MediaMetadataRetriever`) en cache |
| `DocumentCopier` | Copie en streaming d'un `content://` vers `filesDir/media/` + SHA-1 |
| `PackageDetector` | Présence de `com.whatsapp` / `com.whatsapp.w4b` (`<queries>` dans le manifeste) |
| Réception de partage | Intent filters `ACTION_SEND` / `ACTION_SEND_MULTIPLE` (`image/*`, `video/*`) → boîte d'import |

Interdits : `MANAGE_EXTERNAL_STORAGE`, `READ_EXTERNAL_STORAGE` sur API 30+.

### iOS (Swift)
| Élément | Rôle |
|---|---|
| **Share Extension** (cible SwiftUI) | Images + vidéos, max 20 éléments, copie en streaming vers l'**App Group** `group.<bundle-id>/Inbox/` + manifeste JSON |
| `ShareInbox` (app principale) | Import de l'Inbox au lancement et à `sceneWillEnterForeground`, puis vidage |
| Export Photos | `PHPhotoLibrary.requestAuthorization(for: .addOnly)` — géré par `gal` |

Interdit : tout scan du stockage WhatsApp, toute mention de détection automatique sur iOS.

## 4. Architecture applicative

```
UI (screens / widgets)
 └─ Controllers Riverpod (1 par écran : Notifier / AsyncNotifier)
     └─ Repositories
         ├─ StatusSourceRepository   (Android uniquement : SAF + scan)
         ├─ ImportRepository         (pickers, inbox de partage)
         ├─ LibraryRepository        (médias enregistrés, favoris, export, suppression)
         └─ SettingsRepository
     └─ Services de plateforme (Pigeon) : Saf, MediaStoreExport, PhotosExport, ShareInbox, FileHasher
Drift (SQLite) + stockage privé de fichiers
```

### Arborescence cible

```
SAVE-STATUS/
├─ doc/                      ← cette documentation
├─ design/                   ← tokens, captures, artboards HTML (référence)
├─ assets/                   ← marque, icônes, logo Altplus (+ fonts/ à ajouter)
├─ lib/
│  ├─ main.dart
│  ├─ app/                   ← App, router, thème (save_status_theme.dart)
│  ├─ core/                  ← tokens, extensions, utils (nommage, espace libre), widgets communs
│  ├─ data/
│  │  ├─ db/                 ← Drift : tables, DAO
│  │  ├─ platform/           ← API Pigeon générées
│  │  └─ repositories/
│  ├─ features/
│  │  ├─ splash/  onboarding/  sources/  home/  explorer/
│  │  ├─ import/  viewer/  downloads/  settings/
│  │  └─ states/             ← les 15 états UX (empty, erreurs, chargement)
│  └─ l10n/                  ← fichiers ARB
├─ pigeons/                  ← définitions Pigeon
├─ android/  ios/            ← dont ShareExtension/ (cible iOS)
└─ test/  integration_test/
```

## 5. Qualité & outillage

| Sujet | Outil |
|---|---|
| Lint | `flutter_lints` (ou `very_good_analysis` pour plus strict) |
| Tests unitaires | `flutter_test` + `mocktail` — scanner, pipeline d'enregistrement, repositories |
| Tests widget | Chaque écran + chaque état UX |
| Tests d'intégration | `integration_test` — 1 parcours principal par plateforme |
| Génération de code | `build_runner` (Drift, Riverpod, Pigeon via sa propre commande) |
| Versionnage | Git + GitHub ; CI GitHub Actions (`flutter analyze`, `flutter test`) |
| Crash reporting | Optionnel, **sans chemins de fichiers** ni métadonnées média |

## 6. Cibles et identifiants

| Paramètre | Proposition (à valider) |
|---|---|
| Android minimum | 7.0 — API 24 |
| iOS minimum | 16 |
| Orientation | Portrait uniquement |
| Package / Bundle ID | `com.altplus.savestatus` (placeholder) |
| App Group iOS | `group.com.altplus.savestatus` |
| Thème | Clair / sombre, suit le système, modifiable dans Réglages |

## 7. Décisions ouvertes (propriétaire)

1. Valider Flutter et les versions OS minimales (API 24 / iOS 16).
2. Identifiant de package/bundle définitif et compte développeur des stores (Altplus).
3. Exclure ou inclure les médias enregistrés des sauvegardes iCloud / Google.
4. Langues au lancement : anglais seul ou anglais + **français** ?
5. URLs de la politique de confidentialité et du support.

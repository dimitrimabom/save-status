# 03 — Étapes de création

Ordre strict : **ne pas commencer un jalon avant que le précédent passe ses critères.**
Référence détaillée (anglais) : [`handoff/05-build-plan.md`](handoff/05-build-plan.md).
À la fin de chaque jalon : lister ce qui est fait, ce qui ne l'est pas, et comment c'est vérifié.

Toutes les commandes se lancent depuis la racine du projet.

---

## M0 — Mise en place du projet

### 0.1 Vérifier l'environnement
```powershell
flutter doctor -v
```
- Android Studio + SDK Android + un émulateur (référence 412 × 915).
- **iOS : un Mac avec Xcode est obligatoire** pour compiler, lancer le simulateur et créer la Share Extension.
  Depuis Windows, on développe et teste Android ; iOS se fait sur Mac (ou CI macOS, ex. Codemagic / GitHub Actions macOS).

### 0.2 Créer le projet Flutter (dans le dossier existant)
```powershell
flutter create --org com.altplus --project-name save_status --platforms android,ios .
```
```powershell
git init
```

### 0.3 Ajouter les dépendances
```powershell
flutter pub add flutter_riverpod riverpod_annotation go_router drift drift_flutter path_provider path crypto video_player share_plus gal image_picker file_picker shared_preferences flutter_local_notifications workmanager intl
```
```powershell
flutter pub add --dev build_runner riverpod_generator drift_dev pigeon mocktail flutter_launcher_icons flutter_native_splash flutter_lints
```
Ajouter aussi `flutter_localizations` (sdk) dans `pubspec.yaml` et `generate: true`.

### 0.4 Thème et polices
1. Copier `design/tokens/save_status_theme.dart` → `lib/app/theme/save_status_theme.dart`.
2. Compléter : `SsSpace` (48, 64), `SsText.iosLargeTitle`, `SsText.wordmark`, couleurs `warningOnLight`, `scrim`, viewer, snackbar (voir [02-design-tokens.md](02-design-tokens.md)).
3. Télécharger **Inter** et **Manrope** (.ttf : 400, 500, 600, 700, 800) dans `assets/fonts/` et les déclarer dans `pubspec.yaml`.
4. `MaterialApp.router(theme: ssTheme(Brightness.light), darkTheme: ssTheme(Brightness.dark), themeMode: …)`.
5. Verrouiller en portrait (`SystemChrome.setPreferredOrientations`).

### 0.5 Icônes et splash
- `flutter_launcher_icons` : iOS `assets/app-icon/app-icon-1024.png`, Android adaptive foreground + monochrome, fond `#142D24`.
- `flutter_native_splash` : fond `#142D24`, logo `save-status-mark-on-dark`.
- Écran Splash Flutter avec crédit « Developed by Altplus » (`altplus-logo-on-dark.png`).
```powershell
dart run flutter_launcher_icons
```
```powershell
dart run flutter_native_splash:create
```

### 0.6 Squelette de navigation
- `go_router` + `StatefulShellRoute.indexedStack`, 4 onglets :
  - Android : Home · **Status** · Downloads · Settings
  - iOS : Home · **Import** · Library · Settings
- Écrans vides avec titre pour chaque route.

**✅ Terminé quand :** l'app tourne sur émulateur Android et simulateur iOS, thèmes clair/sombre OK, icônes et splash corrects.

---

## M1 — Cœur de la bibliothèque (les deux plateformes)

1. **Base Drift** : table `SavedMedia` (id uuid, kind, origin, fileName, localPath, sha1, sizeBytes, width, height, durationMs?, sourceDate?, savedAt, isFavorite, exportedAt?) + index sur `sha1`.
2. **Stockage** : `filesDir/media/` (Android), `Application Support/media/` (iOS).
3. **Pipeline d'enregistrement** (`SaveService`) :
   1. Vérifier l'espace libre ≥ taille totale + 20 Mo → sinon état *Storage full*.
   2. Copie en streaming + SHA-1 simultané.
   3. SHA-1 déjà présent → dialogue *Duplicate detected* (« Skip » / « Keep both »).
   4. Nommage `SaveStatus_YYYYMMDD_HHMMSS[_n].ext` (heure locale, extension d'origine).
   5. Insertion DB → snackbar « Saved to Downloads » + « View » ; échec → « Couldn't save {n} item(s) » + « Retry ».
4. **Écran Downloads** : onglets, tri, grille/liste (Android), sélection multiple, partage, export galerie (album « Save Status »), favoris, suppression (fichier + ligne DB, copies galerie intactes).
5. **Viewer** : fond toujours sombre, zoom + swipe photo, lecture vidéo, actions.
6. **États UX** 8, 9, 10, 11, 14, 15 ([handoff/03-ux-states.md](handoff/03-ux-states.md)).
7. **Tests unitaires** : doublons, espace libre, nommage, repository.

**✅ Terminé quand :** des fichiers de test importés peuvent être enregistrés, vus, mis en favori, partagés, exportés, supprimés ; doublons et stockage plein gérés ; tests du pipeline au vert.

---

## M2 — Sources Android (SAF)

1. Définitions **Pigeon** (`pigeons/saf.dart`) → génération Dart + Kotlin.
2. Manifeste : `<queries>` pour `com.whatsapp` et `com.whatsapp.w4b` ; `READ_EXTERNAL_STORAGE` avec `maxSdkVersion="29"` uniquement.
3. Détection des apps installées → états *No WhatsApp / No WhatsApp Business installed*.
4. `ACTION_OPEN_DOCUMENT_TREE` avec URI initiale sur `.Statuses`, permission persistée, validation (« That folder doesn't hold statuses » → « Pick again »).
5. Vérifier `persistedUriPermissions` à chaque lancement → état *Permission revoked*.
6. Scanner + miniatures + durées en cache ; cible < 500 ms pour 100 statuts ; skeletons pendant le chargement.
7. Écran **Status explorer** : filtres, tri, pull-to-refresh, sélection, enregistrement par lot.
8. Écran **Connect sources**, cartes source sur Home, Réglages › Sources (table `SourceConnection`).
9. États 2, 3, 4, 5, 7, 12, 13.

**✅ Terminé quand :** sur un vrai téléphone avec WhatsApp, les statuts vus apparaissent < 1 s ; l'enregistrement fonctionne après expiration du statut ; révoquer l'accès affiche l'état 13 ; **aucun `MANAGE_EXTERNAL_STORAGE` dans le manifeste fusionné**.

---

## M3 — Import (les deux plateformes)

**Android**
- ~~Écran *Import media*~~ (retiré sur Android, voir `04-avancement.md`). Sur iOS : Photo Picker (`image_picker`) et sélecteur de documents (`file_picker`) via l'onglet Import.
- Intent filters `ACTION_SEND` / `ACTION_SEND_MULTIPLE` → boîte d'import → section « Shared to Save Status ».

**iOS (sur Mac / Xcode)**
1. Créer la cible **Share Extension** (SwiftUI personnalisé, pas `SLComposeServiceViewController`), règle d'activation images + vidéos, max 20.
2. Activer l'**App Group** `group.com.altplus.savestatus` sur l'app et l'extension.
3. L'extension copie en streaming dans `Inbox/` + manifeste JSON (origin, favori, date).
4. L'app importe l'Inbox au lancement et au retour au premier plan, puis la vide.
5. Onglet Import : PHPicker (`selectionLimit = 0`), document picker en copie ; écran *Add your statuses*.
6. `Info.plist` : `NSPhotoLibraryAddUsageDescription` = « Save Status saves the photos and videos you choose to your library. »

**✅ Terminé quand :** sur iOS, partager 3 éléments depuis Photos vers Save Status les affiche sous « Shared to Save Status » à l'ouverture ; aucun code ne lit hors des conteneurs app / App Group.

---

## M4 — Home, onboarding, réglages, finitions

1. **Home** par plateforme (cartes sources Android, raccourcis d'import iOS).
2. **Onboarding** 3 étapes (variante de texte iOS — jamais de « détection automatique »).
3. Premier lancement → onboarding → sources/import → Home ; lancements suivants → Home.
4. **Réglages** complets : thème (système/clair/sombre), scan auto, notifications, gestion du stockage (vider caches sans toucher aux médias), liens confidentialité/support, crédit Altplus en pied.
5. Notifications Android opt-in (`POST_NOTIFICATIONS` demandé seulement à l'activation) + WorkManager ≥ 1 h.
6. Haptique, animations des tokens, **Reduce Motion** (fondus 150 ms).
7. État 1, état 6, inbox vide iOS.

**✅ Terminé quand :** le parcours premier lancement fonctionne sur les deux plateformes et les lancements suivants ouvrent Home.

---

## M5 — Qualité

- **Accessibilité** : TalkBack, VoiceOver, police à 200 %, contrastes, labels sur chaque bouton icône et tuile (« Video, 24 seconds, from WhatsApp, saved »), annonce « {n} selected ».
- **Écrans** : petits (360 dp), grands, pliables/tablettes (3 / 4 / 5 colonnes).
- **Performance** : grille Status à 60 fps avec 300 éléments ; démarrage à froid < 1,5 s sur Android milieu de gamme ; miniatures décodées à la taille des tuiles.
- **Tests** : unitaires (pipeline, scanner, repositories), widget (chaque écran + chaque état), 1 test d'intégration par plateforme.

---

## Checklist globale de livraison

- [ ] Chaque écran correspond à sa capture (mise en page, textes, couleurs) en clair et en sombre.
- [ ] Les 15 états UX (+ équivalents iOS) sont atteignables et testés.
- [ ] iOS ne prétend ni ne tente jamais une détection automatique des statuts.
- [ ] Android utilise uniquement SAF ; aucun accès « tous les fichiers ».
- [ ] Un média enregistré survit à la suppression du statut d'origine.
- [ ] Rien ne quitte l'appareil ; pas de compte ; pas de tracking.
- [ ] « Developed by Altplus » + logo sur splash et Réglages, bonne version selon le thème.
- [ ] Cibles tactiles 48 dp / 44 pt ; labels sur tous les boutons icône et tuiles.
- [ ] Fiches store : app présentée comme indépendante, aucune marque WhatsApp dans le nom ou l'icône.

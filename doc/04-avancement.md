# 04 — Avancement et écarts par rapport au plan

État au 9 décembre 2026. Les jalons M0 à M4 sont implémentés côté Dart et Android. Le reste est
listé honnêtement plus bas.

## Ce qui est fait

| Jalon | Contenu | Vérifié |
|---|---|---|
| M0 | Projet, thème complet (clair/sombre/système), polices Inter + Manrope, icônes, splash natif, splash Flutter, navigation 4 onglets par plateforme | Pixel 7, tests |
| M1 | Base Drift (`SavedMedia`), pipeline d'enregistrement (espace libre, copie en flux + SHA-1, doublons, nommage `SaveStatus_YYYYMMDD_HHMMSS[_n]`), Downloads (onglets, tri, grille/liste, sélection, partage, export galerie, favoris, suppression), visionneuse photo/vidéo | tests unitaires + widgets |
| M2 | Détection WhatsApp / Business, SAF avec URI initiale et permission persistée, validation du dossier, scan, miniatures et durées natives, Status (filtres, tri, recherche, rafraîchir, sélection, sauvegarde en lot), Connect sources, cartes de sources sur Home, états 2, 3, 4, 5, 7, 12, 13 | tests unitaires + widgets (pas encore sur un téléphone avec WhatsApp) |
| M3 | Import Android (Photo Picker, sélecteur de fichiers, réception des partages), « Shared to Save Status », écran iOS Import / Add your statuses | Android : code. iOS : code Dart seulement |
| M4 | Home Android et iOS, onboarding (variante iOS), écran d'accueil de premier lancement, Réglages complets, Stockage, pages d'information, notifications opt-in (1 par heure max), haptique | tests |

Tests : 32 (pipeline, détection des sources, onboarding, états 1-5 et 8-15, réglages, dialogues).

## Décisions produit (9 décembre 2026)

- **Nom** : l'app s'écrit « Save Status » (deux mots, avec espace) partout : tiroir d'applications Android, écran iOS, textes de l'app, notifications, docs. Les identifiants techniques (`com.altplus.savestatus`, paquet `save_status`) ne changent pas.
- **Navigation** : deux onglets seulement (Status, Downloads ; Import et Downloads sur iOS). Les réglages s'ouvrent par les trois points en haut à droite. La page Home est supprimée.
- **Écran « Import media » Android supprimé** : la réception par le menu Partager reste. Sur iOS, l'onglet Import reste (seul moyen d'alimenter l'app).
- **Masquer des statuts** et **mise à jour en direct** (vérification toutes les 3 s au premier plan) ajoutés. Favoris retirés.

## Écarts assumés

- **Canal natif** : `MethodChannel` Kotlin (`MainActivity.kt`) à la place de Pigeon. Même surface
  (SAF, copie + SHA-1, miniatures, réception des partages), moins d'outillage. Migrable plus tard.
- **Badge « déjà enregistré »** : un statut est rapproché de sa copie par la clé `nom:taille`
  (colonne `sourceKey`), pas par un SHA-1 recalculé à chaque scan. Le SHA-1 reste la référence
  pour les doublons au moment de l'enregistrement.
- **Polices variables** : `FontVariation.weight` + `fontWeight` (voir `save_status_theme.dart`).
- **Identifiants** : `com.altplus.savestatus` (namespace Android `com.altplus.save_status`).
- **compileSdk 37** et *core library desugaring* activés (exigés par `flutter_local_notifications`
  et `androidx.core 1.19`). `android.suppressUnsupportedCompileSdk=37` masque l'avertissement AGP.
- **Réseau lent** : délais HTTP Gradle allongés dans `android/gradle.properties`.
- **Langues** : anglais uniquement (chaînes centralisées à externaliser avant d'ajouter le français).
- **Pages Support / Politique de confidentialité / Noter l'app** : pages ou dialogues locaux. Les
  URLs sont une décision ouverte du propriétaire ; aucune dépendance `url_launcher` pour l'instant.

## Ce qui reste

1. **iOS natif (Mac requis)** : Share Extension SwiftUI + App Group + import de l'inbox au
   `sceneWillEnterForeground`, `PHPicker` côté natif si besoin, `NSPhotoLibraryAddUsageDescription`.
   Le code Dart de l'onglet Import et de l'écran « Add your statuses » est prêt.
2. **Test sur appareil avec WhatsApp** : scan < 1 s, enregistrement après expiration du statut,
   révocation de l'accès dans les paramètres système (état 13), manifeste sans
   `MANAGE_EXTERNAL_STORAGE`.
3. **M5** : passe accessibilité (TalkBack, VoiceOver, police 200 %), petits écrans 360 dp,
   pliables/tablettes, performance (60 fps à 300 éléments, démarrage à froid < 1,5 s), tests
   d'intégration par plateforme.
4. ~~Scan en arrière-plan~~ : fait en 1.0.1, en natif (`StatusScanWorker.kt`, WorkManager, toutes
   les 30 min environ, au plus une notification par heure). Le paquet Dart `workmanager` ne sert plus.
5. **Décisions ouvertes** : exclusion de la sauvegarde cloud, URLs, langues supplémentaires.

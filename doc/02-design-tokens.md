# 02 — Design tokens

Source de vérité : [`design/tokens/tokens.json`](../design/tokens/tokens.json).
Implémentation Flutter : [`design/tokens/save_status_theme.dart`](../design/tokens/save_status_theme.dart).
Visuels : `design/screenshots/tokens__Tokens.png`, `components__Components.png`, `brand__Brand.png`.

**Règle absolue : aucune couleur, taille ou espacement en dehors de ces tokens.**
Valeurs en dp (Android) = pt (iOS). Couleurs en hex sRGB.

---

## 1. Couleurs

### 1.1 Thème clair

| Token | Valeur | Usage |
|---|---|---|
| `forest` | `#142D24` | Fond splash, icône d'app, éléments de marque |
| `primary` | `#168C55` | Icônes, remplissages, texte ≥ 24 px uniquement |
| `primary700` | `#127A4A` | **Boutons pleins et liens texte** (contraste 5,5:1) |
| `secondary` | `#23865A` | Accent secondaire |
| `onPrimary` | `#FFFFFF` | Texte/icône sur primary |
| `background` | `#F5F7F6` | Fond des écrans |
| `surface` | `#FFFFFF` | Cartes, barres, feuilles |
| `surfaceSecondary` | `#E8F2EC` | Sélection, indicateur de nav actif, chips actifs, boutons tonals |
| `outline` | `#DCE4DF` | Bordures 1 px, séparateurs |
| `textPrimary` | `#18221C` | Texte principal |
| `textSecondary` | `#68746D` | Texte secondaire (pas sur `surfaceSecondary`) |
| `textDisabled` | `#A0AAA4` | Texte désactivé |
| `success` | `#168C55` | Succès |
| `error` | `#BA1A1A` | Erreurs |
| `warning` | `#E5A000` | Avertissement (jamais en texte sur clair) |
| `warningOnLight` | `#8A5F00` | Texte/icônes d'avertissement sur fond clair |
| `info` | `#3278B7` | Information |
| `fill` | `rgba(118,128,122,0.12)` | Pistes, fonds neutres (Flutter `0x1F76807A`) |
| `scrim` | `rgba(20,45,36,0.40)` | Voile derrière dialogues / feuilles |

### 1.2 Thème sombre

| Token | Valeur |
|---|---|
| `forest` | `#030504` |
| `primary` | `#4CC08A` |
| `primary700` | `#4CC08A` |
| `onPrimary` | `#06261A` |
| `background` | `#050807` |
| `surface` | `#0C1210` |
| `surfaceSecondary` | `#132019` |
| `outline` | `#1B2621` |
| `textPrimary` | `#E6EEE9` |
| `textSecondary` | `#97A59D` |
| `textDisabled` | `#55625B` |
| `success` | `#4CC08A` |
| `error` | `#FFB4AB` |
| `warning` | `#F5C451` |
| `info` | `#9CC9F5` |
| `fill` | `rgba(160,175,166,0.12)` (Flutter `0x1FA0AFA6`) |
| `scrim` | `rgba(0,0,0,0.55)` |

### 1.3 Viewer (toujours sombre, quel que soit le thème)

| Token | Valeur |
|---|---|
| `viewer.background` (Android) | `#050806` |
| `viewer.iosBackground` | `#000000` |
| `viewer.controlFill` | `rgba(255,255,255,0.10)` |
| `viewer.overlay` | `rgba(10,16,13,0.55)` |
| `viewer.accent` | `#4CC08A` |

### 1.4 Snackbar

| Token | Valeur |
|---|---|
| `snackbar.background` | `#18221C` |
| `snackbar.text` | `#E4ECE7` |
| `snackbar.actionSuccess` | `#4CC08A` |
| `snackbar.actionError` | `#FFB4AB` |

### 1.5 Tons des placeholders média

`#C9D9CF` · `#DCCFBF` · `#C3CEDA` · `#D9C8D0` · `#CAD5C0` · `#D3D1BE` · `#BFCCC7` · `#DAD3C6`

### 1.6 Règles d'accessibilité couleur

- `primary` (`#168C55`) = 4,3:1 sur blanc → icônes, remplissages et texte ≥ 24 px seulement.
  Liens texte et boutons pleins : `primary700` (`#127A4A`, 5,5:1).
- `textSecondary` passe sur `background` et `surface`, **pas** sur `surfaceSecondary` → y utiliser `textPrimary`.
- `warning` (`#E5A000`) n'est jamais une couleur de texte sur clair → `warningOnLight`.
- Connecté / non connecté : icône (check-circle / link-off) + contour (plein / pointillé) + libellé — **jamais la couleur seule**.
- Interdit : logos WhatsApp/Meta, vert WhatsApp `#25D366`, icône bulle de discussion comme icône d'app.

---

## 2. Typographie

Familles : **Manrope** (marque, titres) · **Inter** (UI) · repli Android `Roboto` · repli iOS `SF Pro`.

| Token | Famille | Graisse | Taille | Interligne | Espacement | Flutter `TextTheme` |
|---|---|---|---|---|---|---|
| `display` | Manrope | 800 | 40 | 48 | -0,5 | `displayMedium` |
| `headline` | Manrope | 800 | 28 | 34 | -0,3 | `headlineMedium` |
| `titleL` | Manrope | 700 | 22 | 28 | 0 | `titleLarge` |
| `title` | Manrope | 700 | 16 | 24 | 0 | `titleMedium` |
| `body` | Inter | 400 | 16 | 24 | 0 | `bodyLarge` |
| `bodyS` | Inter | 400 | 14 | 20 | 0 | `bodyMedium` |
| `label` | Inter | 600 | 14 | 20 | 0,1 | `labelLarge` |
| `caption` | Inter | 500 | 12 | 16 | 0,2 | `bodySmall` (couleur `textSecondary`) |
| `iosLargeTitle` | Manrope | 800 | 34 | 41 | -0,3 | à créer (`SsText.iosLargeTitle`) |
| `wordmark` | Manrope | 800 | 15 | 20 | 1,8 · MAJUSCULES | à créer (`SsText.wordmark`) |

Flutter : `height = lineHeight / fontSize`. Mise à l'échelle jusqu'à **200 %** : les lignes grandissent,
les chips passent à la ligne, rien n'est tronqué sauf les noms de fichiers (ellipse au milieu).

---

## 3. Espacements

| Token | `xxs` | `xs` | `s` | `m` | `l` | `xl` | `2xl` | `3xl` | `4xl` | `5xl` |
|---|---|---|---|---|---|---|---|---|---|---|
| Valeur | 4 | 8 | 12 | 16 | 20 | 24 | 32 | 40 | 48 | 64 |

> Le fichier Dart actuel s'arrête à `xxxl = 40` : ajouter `xxxxl = 48` et `xxxxxl = 64` (ou renommer en `s4xl`, `s5xl`).

## 4. Layout

| Token | Valeur |
|---|---|
| Marge écran | 20 (défaut) · 16 (compact, ≤ 360 dp) |
| Gouttière grille | Android 4 · iOS 2 |
| Colonnes grille | ≤ 599 dp → **3** · 600–839 → **4** · ≥ 840 → **5** (largeur max 840) |
| Ratio tuile média | **3:4** (tuile ≥ 104 dp sur petits écrans) |
| Cible tactile | Android **48** · iOS **44** |
| Top app bar Android | 64 |
| Barre de navigation Android | 80 (+ inset gestuel) |
| Tab bar iOS | 49 (+ indicateur home) |
| Barre de navigation iOS | 44 (+ large title 34/41) |
| Écrans de référence | Android 412 × 915 · iOS 390 × 844 |

## 5. Rayons

| Token | `chip` | `tile` | `iosList` | `card` | `sheet` | `dialog` | `full` |
|---|---|---|---|---|---|---|---|
| Valeur | 8 | 10 | 12 | 16 | 28 | 28 | 999 (pilule) |

## 6. Élévation

| Niveau | Valeur |
|---|---|
| `level0` | Aucune ombre ; les cartes ont un contour 1 px `outline` |
| `level1` | `0 1 3 rgba(20,45,36,0.18)` (bouton d'enregistrement rapide) |
| `level3` | `0 8 24 rgba(20,45,36,0.16)` |

## 7. Motion

| Moment | Durée | Courbe | Notes |
|---|---|---|---|
| `pageTransition` | 300 ms | emphasized | Android shared-axis X ; iOS push natif |
| `selection` | 150 ms | standard | anneau + check, scale 0,8 → 1 |
| `downloadConfirm` | 400 ms | emphasizedDecelerate | flèche → check, puis snackbar |
| `sourceConnected` | 250 ms | standard | pointillé → plein, fondu du libellé |
| `sheetEnter` / `sheetExit` | 300 / 200 ms | emphasized / emphasizedAccelerate | bottom sheet |
| `skeletonPulse` | 1400 ms (boucle) | linear | opacité 0,55 ↔ 1, décalage 80 ms ; pas de spinner sur le contenu |

| Courbe | cubic-bezier | Flutter |
|---|---|---|
| `standard` | `(0.2, 0, 0, 1)` | `Cubic(0.2, 0, 0, 1)` |
| `emphasized` | `(0.2, 0, 0, 1)` | `Cubic(0.2, 0, 0, 1)` |
| `emphasizedDecelerate` | `(0.05, 0.7, 0.1, 1)` | `Cubic(0.05, 0.7, 0.1, 1)` |
| `emphasizedAccelerate` | `(0.3, 0, 0.8, 0.15)` | `Cubic(0.3, 0, 0.8, 0.15)` |

**Reduce Motion / « Supprimer les animations »** : remplacer toutes les animations par des fondus de 150 ms.

---

## 8. Composants (dp / pt)

| Composant | Spécification |
|---|---|
| Bouton principal | 48 h (56 pour les CTA pleine largeur en pied), pilule, label Inter 600 15, icône 20 + écart 8, fond `primary700` |
| Bouton secondaire (tonal) | fond `surfaceSecondary`, même forme |
| Bouton outline | contour 1 px `outline`, transparent |
| Bouton texte | label `primary700`, padding horizontal 12 |
| Bouton icône | cercle 48 × 48, icône 24, **label sémantique obligatoire** |
| Sélecteur de source | segmenté 40 h, pilule, 3 segments égaux, sélectionné = `surfaceSecondary` + check 16 |
| Chip filtre | 34 h (zone tactile 48), rayon 8, contour 1 px ; actif = `surfaceSecondary`, graisse 600, check en tête |
| Segmenté iOS | piste 34 h `fill`, rayon 9 ; segment actif `surface` + ombre 0 1 3 / 14 % |
| Tuile média | 3:4, rayon 8–10 ; badge source 22 (blanc 92 %) ; badge « enregistré » 22 (`#127A4A`) ; pastille durée 20 h (noir 66 %, blanc 11/600) ; sélection = anneau intérieur 3 `primary` + badge check |
| Bouton enregistrement rapide | cercle 40, `surface`, ombre level1, icône download 20 `primary700` |
| Carte source | padding 14/16, boîte icône 44 rayon 12, nom 15/600, statut 13/600, légende 12, bouton 40 h à droite |
| Carte permission | bloc `surfaceSecondary`, rayon 16, cadenas dans cercle 40, deux actions |
| Barre nav Android | 80 + inset, 4 items, pilule active 56 × 30 `surfaceSecondary`, label 12 (actif 700) |
| Tab bar iOS | 49 + indicateur home, icônes 25, label 10,5, actif `primary700` |
| Top app bar Android | 64 h, titre Manrope 700 22 |
| Nav bar iOS | 44 h + large title 34/41 |
| Dialogue | rayon 28, padding 24, icône 24 en haut, titre 22/28, actions boutons texte alignées à droite |
| Bottom sheet | rayon 28 en haut, poignée 32 × 4, lignes 52 h avec icône 24 |
| Snackbar | `#18221C`, rayon 8, min 48 h, icône de statut en tête, action bouton texte |
| Switch | piste 52 × 32, pouce 24 (on) / 20 (off, piste contourée) |
| État vide | icône dans cercle 68–72 `surfaceSecondary`, titre 18–20 Manrope 700, texte 13–14 `textSecondary`, bouton principal 44 |
| Skeleton | tuiles `surfaceSecondary`, pulsation 0,55 ↔ 1, 1,4 s, décalage 80 ms |

## 9. Marque

| Élément | Règle |
|---|---|
| Logo (marque) | Deux cartes arrondies décalées + encoche marque-page. Clair : arrière `#168C55`, avant `#142D24`, ruban `#F5F7F6`. Sombre : arrière `#4CC08A`, avant `#F5F7F6`, ruban `#142D24`. Zone de protection ≥ ¼ du logo, minimum 20 px. |
| Wordmark | « Save Status », Manrope 800, majuscules, tracking 0,12–0,16 em |
| Icône d'app | Fond forest `#142D24`, logo variante sombre à 64 % (iOS 1024, Play 512, adaptive Android zone 66 dp + couche monochrome) |
| Crédit Altplus | « Developed by » + logo Altplus, toujours plus petit que le logo Save Status, couleurs d'origine. Splash + pied de Réglages uniquement. `altplus-logo.png` (clair) / `altplus-logo-on-dark.png` (sombre) |

## 10. Correspondance fichiers d'assets

| Usage | Fichier |
|---|---|
| Logo clair | `assets/brand/save-status-mark.svg` / `-512.png` |
| Logo sombre | `assets/brand/save-status-mark-on-dark.svg` / `-512.png` |
| Logo mono blanc | `assets/brand/save-status-mark-mono-white.svg` / `-512.png` |
| Icône iOS | `assets/app-icon/app-icon-1024.png` |
| Icône Play Store | `assets/app-icon/play-store-icon-512.png` |
| Adaptive Android | `assets/app-icon/android-adaptive-foreground(-432).png/.svg` + `android-adaptive-monochrome…` |
| Altplus | `assets/altplus/altplus-logo.png`, `altplus-logo-on-dark.png` |

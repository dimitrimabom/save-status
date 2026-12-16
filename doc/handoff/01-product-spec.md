# 01 — Product specification

## 1. Product

| | |
|---|---|
| Name | SAVE STATUS |
| Tagline | Keep what matters. |
| Category | Media utility / status saver |
| Platforms | Android (min API 24 recommended), iOS (min 16 recommended) |
| Developer | Altplus |
| Content | Images, videos, imported media files |
| Language | English at launch; all strings externalised for translation (Language setting exists) |

**Promise:** find statuses, keep the ones that matter, find them again later. Fast, private, offline.

**Platform reality (drives the whole product):**
- **Android** can read the WhatsApp and WhatsApp Business `.Statuses` folders once the user grants
  folder access through the system picker.
- **iOS** cannot read another app's storage. Media is *added* by the user: Share Extension, Photos
  picker or Files picker. The iOS UI says so plainly.

## 2. Information architecture

Four bottom tabs on both platforms.

| Tab | Android | iOS |
|---|---|---|
| 1 | Home | Home |
| 2 | **Status** — live gallery of detected statuses | **Import** — share inbox, Photos, Files, recent imports |
| 3 | Downloads — saved library (Favorites is a tab inside) | Downloads |
| 4 | Settings | Settings |

Secondary screens: Splash, Onboarding, Connect sources (Android) / Add your statuses (iOS),
Media viewer, Import media (Android, from Home), Share extension (iOS).

### Navigation flow

```
Splash ─► Onboarding (first launch only, skippable) ─► Connect sources (Android)
                                                    └► Add your statuses (iOS)
        ─► Home (every later launch)

Android: Home ─► Status ─► Media viewer      iOS: Home ─► Import ─► Media viewer
         Home ─► Downloads ─► Media viewer         Any app ─► Share sheet ─► Share extension
         Home ─► Import media                      Home ─► Downloads ─► Media viewer
         Settings ─► Connect sources               Settings ─► Add your statuses
```

Back always returns to where the user came from. The viewer opens on the tapped item and swipes
through the list it was opened from, in that list's current order and filter.

## 3. Screens

Each screen lists its screenshot in `design/screenshots/` and its source in
`design/source-artboards/`. Copy in quotes is final unless marked as sample data.

### 3.1 Splash — `android__Splash.png` (shared by iOS)
- Forest green background `#142D24`, mark on dark (104 dp), "SAVE STATUS" (Manrope 800, 26, tracking 0.16 em), "Keep what matters." in `#A9C7B6`.
- 64 × 3 dp loading bar, 40 % segment sliding (1.1 s loop).
- Bottom: "Developed by" (12, `#A9C7B6`) + Altplus logo on dark, 22 dp high.
- Visible ≤ 1 s, only while the app initialises. Use the native splash API (Android 12 SplashScreen, iOS launch screen) for the first frame, then this screen if init takes longer.

### 3.2 Onboarding — `android__Onboarding.png` (shared)
Three steps, shown once. "Skip" (top-right) goes to Connect sources / Add your statuses.

| Step | Title | Body |
|---|---|---|
| 1 | "Discover statuses" | "See photos and videos from your WhatsApp and WhatsApp Business statuses in one clean gallery." |
| 2 | "Save what you love" | "Keep any photo or video with one tap. Saved copies stay even after the status expires." |
| 3 | "Everything in one place" | "Your saved media is sorted by type, with favorites always one tap away." |

- Illustration area 340 dp, page dots (active = 24 dp pill), privacy line with shield icon: "Media is processed on your phone. Nothing is uploaded."
- Button: "Continue" (steps 1–2), "Get started" (step 3). Swipe between steps.
- **iOS copy for step 1:** replace "See photos and videos from your WhatsApp…" with "Bring in photos and videos from WhatsApp and other apps, and keep them in one clean gallery." (iOS must not promise discovery.)

### 3.3 Connect sources (Android) — `android__Permissions.png`
- App bar "Connect sources" with back.
- Intro: "SAVE STATUS shows statuses that WhatsApp already keeps on this phone. Pick each folder once and Android remembers your choice."
- One card per source (WhatsApp, WhatsApp Business):
  - **Connected:** solid outline, check-circle + "Connected · {n} statuses", folder path in monospace, "Change folder" / "Disconnect".
  - **Not connected:** dashed outline, link-off icon + "Not connected", "Grant access" filled button.
- Guidance block "How folder access works": 1) Tap Grant access. Android opens its folder picker. 2) The .Statuses folder is already selected for you. 3) Tap Use this folder, then Allow.
- Footer: "Continue" → Home; "I'll do this later" → Home.
- If a source app isn't installed, its card shows the "No WhatsApp / No Business" state (see 03).

### 3.4 Add your statuses (iOS) — `ios__Setup.png`
- "Not now" top-right → Home. Title "Add your statuses".
- "iPhone keeps WhatsApp's files private, so SAVE STATUS can't browse them. Instead, you send media here in a few taps."
- Numbered steps: 1) Find the status in WhatsApp — open the photo or video and use Share or Save where WhatsApp offers it. 2) Send it to SAVE STATUS — in the share sheet tap SAVE STATUS; not listed? scroll the app row and tap More to turn it on. 3) Or import it here — already in Photos or Files? pick it straight from SAVE STATUS.
- Photos access card: "Choose Limited Access to share only the items you pick."
- Buttons: "Import from Photos" (filled), "Browse Files" (tonal).

### 3.5 Home — `android__Home.png`, `ios__Home.png`, dark: `android__HomeDark.png`
- Header: mark 28 + "SAVE STATUS" wordmark; settings icon button → Settings.
- Greeting by time of day ("Good morning / afternoon / evening") + one-line summary: Android "{n} new statuses since your last visit."; iOS "{n} items are waiting from the share sheet." (hide the line when n = 0).
- Stats card, 3 columns: Photos · Videos · Saved (Android: available statuses; iOS: imported items).
- **Android — Sources:** WhatsApp and WhatsApp Business cards: icon, status (connected / not connected), count, "Last scan {relative time}", button "Open" (→ Status filtered to that source) or "Connect" (→ Connect sources).
- **Android — Quick actions** (3 tonal tiles): Explore statuses, Open downloads, Import media.
- **iOS — Add media** (inset list): Shared to SAVE STATUS (badge with count), Photos & Videos, Files.
- **Recent** horizontal row (Android: "Recent statuses", iOS: "Recent imports"), tiles 104 × 139, quick-save round button (40 dp) on Android tiles, "See all".
- No other statistics.

### 3.6 Status explorer (Android) — `android__Explorer.png`, dark: `android__ExplorerDark.png`
- App bar "Status" + Search, Refresh, "Select".
- Source selector (segmented, single choice): All · WhatsApp · Business.
- Type filter chips: All · Photos · Videos. Sort toggle: Newest / Oldest.
- Meta line: "{n} statuses · Updated {relative time}".
- 3-column grid, 4 dp gap, 3:4 tiles, 8 dp radius. Tile overlays: source badge (top-left), downloaded badge (top-right, green with download glyph), video duration pill (bottom-left).
- Tap → Media viewer. Long-press or "Select" → selection mode:
  - Top bar becomes contextual: close, "{n} selected", "Select all" / "Clear".
  - Tiles show empty ring / filled check; selected tile gets a 3 dp inner ring.
  - Bottom bar replaces nav: "Share", "Save {n} items" (filled).
- Pull to refresh = Refresh. Search filters by date text and source (statuses have no captions in the file system).

### 3.7 Import (iOS tab) — `ios__Import.png`
- Large title "Import", nav action "How it works" → Add your statuses.
- "Add from": Shared to SAVE STATUS ("{n} items from the share sheet", badge), Photos & Videos ("Pick from your library"), Files ("iCloud Drive, On My iPhone and more").
- Footer: "iPhone doesn't let apps read WhatsApp's storage. Statuses arrive only when you share or import them."
- "Recent imports" 3-column grid (2 pt gap) with origin badge (Share / Photos / Files), "Select".

### 3.8 Import media (Android) — `android__Import.png`
- App bar "Import media" with back.
- Intro: "Add photos and videos from anywhere on this phone. Imports are copied into Downloads, so the originals stay untouched."
- Option cards: Shared to SAVE STATUS (badge), Photos & videos ("Android photo picker · no permission needed"), Files ("Phone storage, SD card, Drive and other providers").
- Tip: "In any app, tap Share and pick SAVE STATUS to send media here."
- Recent imports grid.

### 3.9 Share extension (iOS) — `ios__ShareExtension.png`
- Sheet over the host app: "Cancel" · "Save to SAVE STATUS" · "Save" (bold).
- Previews of the shared items (up to 3, then "+{n}"), video duration pill.
- Rows: "Add to Favorites" (switch), "Save to" → Downloads.
- Footnote: "{n} items · {size}. Saved on this iPhone only; nothing is uploaded."
- On Save: copy files into the App Group container, close; the app imports them on next launch/foreground and shows them under "Shared to SAVE STATUS".

### 3.10 Media viewer — `android__Viewer.png`, `android__ViewerVideo.png`, `ios__Viewer.png`, `ios__ViewerVideo.png`
Always dark. Photos: pinch-to-zoom (1–4×), double-tap zoom, swipe left/right for previous/next, swipe down to close. Tap toggles controls.
- **Android:** top: back, source + relative time + "{i} of {n}", More. Side arrows (44 dp) on photos; "Pinch to zoom" hint chip shown on first use only. Video: centre play/pause 72 dp, scrubber with knob, elapsed / total. Bottom actions (icon in 52 dp circle + label): **Save** (filled green), Share, Favorite, More.
- **iOS:** nav "‹ Downloads", centre date + time + origin, "Select". Thumbnail strip above the toolbar. Toolbar: Share, Favorite, **Save** (pill), Info, Delete. Video: centre play/pause 64 pt, scrubber "elapsed / -remaining".
- Save on an already-saved item → "Already saved" dialog (see 03). Favorite on an unsaved status saves it first.
- More / Info: File information (name, size, dimensions, duration, source, date saved), Export to gallery, Delete (saved items only).

### 3.11 Downloads — `android__Downloads.png`, `ios__Library.png`
- Title "Downloads" + "{n} saved · {size} on this phone". Search. Select.
- Tabs (Android primary tabs / iOS segmented): All · Photos · Videos · Favorites.
- Sort: Date saved (default), Date of status, Size. Layout toggle grid / list (Android; iOS grid only).
- Banner (Android, dismissible): "Saved media stays here even after the status expires."
- Grid tiles show favorite heart and duration. List rows: thumbnail 48 × 64, file name, "{source} · {size} · {day}", favorite, More.
- Selection actions: Share, Export to gallery, Favorite, Delete (confirmation dialog).
- Empty states: Empty downloads, Empty favorites (see 03).

### 3.12 Settings — `android__Settings.png`, `ios__Settings.png`
| Section | Android | iOS |
|---|---|---|
| General | Language · Theme (Follow system / Light / Dark) · Notifications (switch: "New statuses after each scan") · Storage ("{size} used by saved media" → storage screen: clear cache, delete by type) | Language · Appearance · Notifications · Storage |
| Sources / Import | WhatsApp (status + Connected) · WhatsApp Business (Off/Connected) · Folder configuration · Scan automatically (switch: "When you open the app") | Photos access (Limited/Full/None → opens iOS Settings) · Share extension (On → guidance) · Files ("Ask each time") + footer explaining no WhatsApp access |
| Privacy | Privacy policy · Local storage ("Media never leaves this phone") · Data management ("Clear cache or delete saved media") | Privacy policy · On-device storage · Manage data |
| Application | About SAVE STATUS (version) · Support · Rate the app (Google Play) | Version · About · Support · Rate on the App Store |
| Footer | "Developed by" + Altplus logo · "SAVE STATUS is an independent app and is not affiliated with WhatsApp or Meta." | same, centred |

Rows with a switch: the whole row toggles the switch; the row is not a separate button around it.

## 4. Behaviour rules

- **Detected vs saved:** a status in the Status tab is a *reference* to a file in WhatsApp's folder and can vanish at any time. Saving copies it into SAVE STATUS storage.
- **Downloaded badge** on a status = a saved copy with the same content hash exists.
- **Notifications (Android, optional):** after a background or foreground scan finds new statuses: "{n} new statuses" → opens Status. Never more than one per hour. Off by default until the user enables it in Settings (Android 13+ needs POST_NOTIFICATIONS).
- **Haptics:** light tick on selection, success on save.
- **Relative time:** "just now", "{n} min ago", "{n} h ago", "Yesterday", then date.

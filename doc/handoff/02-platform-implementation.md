# 02 — Platform implementation

These are constraints, not suggestions. They keep the app within store policies and honest about
what each OS allows.

## 1. Architecture (any stack)

```
UI (screens, widgets)
  └─ ViewModels / state (per screen)
       └─ Repositories
            ├─ StatusSourceRepository   (Android only: SAF scanning)
            ├─ ImportRepository         (pickers, share inbox)
            ├─ LibraryRepository        (saved media, favorites)
            └─ SettingsRepository
       └─ Platform services (native): Saf, MediaStoreExport, PhotosExport, ShareInbox, FileHasher
Local DB (SQLite / Drift / Room / GRDB) + app-private file storage
```

No network layer. The only network use: opening the privacy policy, support and store pages in
the browser.

## 2. Data model

```text
SavedMedia
  id            uuid
  kind          photo | video
  origin        whatsapp | whatsappBusiness | photos | files | shareSheet
  fileName      SaveStatus_YYYYMMDD_HHMMSS[_n].jpg|.mp4  (keep original extension: jpg, jpeg, png, webp, mp4, 3gp…)
  localPath     path in app storage
  sha1          hex — duplicate detection
  sizeBytes     int
  width, height int
  durationMs    int? (video)
  sourceDate    datetime? (status/file modified time)
  savedAt       datetime
  isFavorite    bool
  exportedAt    datetime? (last export to gallery)

DetectedStatus (Android, in memory or cache table, rebuilt on scan)
  documentUri   content:// URI
  source        whatsapp | whatsappBusiness
  kind, sizeBytes, modifiedAt, durationMs?
  thumbnailPath cache path
  savedId       uuid? (matched by sha1)

SourceConnection (Android)
  source, treeUri, grantedAt, lastScanAt, lastCount, state: connected | notConnected | revoked | folderMissing
```

## 3. Android

### 3.1 Status folders
| Source | Package | Folder (Android 11+) | Legacy (≤ 10) |
|---|---|---|---|
| WhatsApp | `com.whatsapp` | `Android/media/com.whatsapp/WhatsApp/Media/.Statuses` | `WhatsApp/Media/.Statuses` |
| WhatsApp Business | `com.whatsapp.w4b` | `Android/media/com.whatsapp.w4b/WhatsApp Business/Media/.Statuses` | `WhatsApp Business/Media/.Statuses` |

Paths are on primary external storage. They can change with WhatsApp updates: never hard-fail on a
path; fall back to letting the user pick the folder.

### 3.2 Access with the Storage Access Framework
- Launch `Intent.ACTION_OPEN_DOCUMENT_TREE` with `DocumentsContract.EXTRA_INITIAL_URI` =
  `DocumentsContract.buildDocumentUri("com.android.externalstorage.documents", "primary:<folder path>")`
  so the picker opens on `.Statuses`.
- On result: `contentResolver.takePersistableUriPermission(uri, FLAG_GRANT_READ_URI_PERMISSION)`;
  store the tree URI per source.
- Validate the pick: the tree's document id must end with `.Statuses` (or contain media files). If
  the user picked another folder, show "That folder doesn't hold statuses" with "Pick again".
- On every launch, check `contentResolver.persistedUriPermissions`; if gone → state **Permission revoked**.
- **Do not** use `MANAGE_EXTERNAL_STORAGE` or `READ_EXTERNAL_STORAGE` on API 30+. On API ≤ 29 you may
  read the legacy path directly with `READ_EXTERNAL_STORAGE` (maxSdkVersion 29) as a fallback.
- Detect app installation with `PackageManager` (declare `<queries>` for both packages) → states
  **No WhatsApp installed / No WhatsApp Business installed**.

### 3.3 Scanning
- `DocumentsContract.buildChildDocumentsUriUsingTree` + query (`_display_name`, `mime_type`,
  `_size`, `last_modified`). Ignore `.nomedia` and non-media files.
- Kinds: `image/*` → photo; `video/*` → video.
- Thumbnails: `ContentResolver.loadThumbnail` (API 29+) or decode/`MediaMetadataRetriever` into a
  disk cache keyed by URI + modified time.
- Durations from `MediaMetadataRetriever`, cached.
- Scan on app open (if "Scan automatically"), on pull-to-refresh and on Refresh. Target < 500 ms
  for 100 statuses on a mid-range phone; show skeletons meanwhile (state **Loading media**).
- Optional background scan with WorkManager (≥ 1 h interval) only if notifications are on.

### 3.4 Saving
1. Check free space (`StatFs` on app storage) ≥ total size + 20 MB margin → else **Storage full**.
2. Stream-copy the document into `filesDir/media/` while computing SHA-1.
3. If SHA-1 already exists → **Duplicate detected** dialog ("Skip" / "Keep both").
4. Insert `SavedMedia`, show snackbar "Saved to Downloads" with "View". On failure: snackbar "Couldn't save {n} item(s)" with "Retry".
Batch saves run in a foreground-safe coroutine with a progress indicator in the action bar.

### 3.5 Export to gallery, share, import
- Export: `MediaStore` insert into `Pictures/SAVE STATUS` or `Movies/SAVE STATUS` (no permission on API 29+; `WRITE_EXTERNAL_STORAGE` maxSdk 28 below).
- Share: `FileProvider` URIs + `ACTION_SEND` / `ACTION_SEND_MULTIPLE`.
- Import: Photo Picker (`PickMultipleVisualMedia`, no permission), `ACTION_OPEN_DOCUMENT` for files.
- Receive shares: intent filters `ACTION_SEND` / `ACTION_SEND_MULTIPLE` for `image/*` and `video/*`
  → copy into the import inbox → shows under "Shared to SAVE STATUS".

### 3.6 Manifest essentials
`<queries>` for `com.whatsapp` and `com.whatsapp.w4b`; `POST_NOTIFICATIONS` (API 33+, requested
only when the user enables notifications); share intent filters; `FileProvider`. Predictive back
enabled. Splash via `androidx.core:core-splashscreen`, background `#142D24`, icon = adaptive foreground.

## 4. iOS

### 4.1 What is impossible and must not be attempted
No access to WhatsApp's container, no folder scanning, no background detection. App Store text and
in-app copy must not claim otherwise.

### 4.2 Share Extension
- Target type: Share Extension, activation rule: images and movies, max 20 items.
- UI per `ios__ShareExtension.png` (custom SwiftUI view, not SLComposeServiceViewController).
- Copies files into the **App Group** container (`group.<bundle-id>`) under `Inbox/` with a small
  JSON manifest (origin, favorite flag, date). Respect the extension memory limit: stream-copy,
  never load videos into memory.
- The main app imports the inbox on launch and on `sceneWillEnterForeground`, then clears it.

### 4.3 Pickers and Photos
- Photos & Videos: `PHPickerViewController` (no permission prompt), `selectionLimit = 0`.
- Files: `UIDocumentPickerViewController(forOpeningContentTypes: [.image, .movie], asCopy: true)`.
- Export to Photos: `PHPhotoLibrary.requestAuthorization(for: .addOnly)`; create album "SAVE STATUS".
- Info.plist: `NSPhotoLibraryAddUsageDescription` = "SAVE STATUS saves the photos and videos you choose to your library." Add `NSPhotoLibraryUsageDescription` only if full-library reading is ever needed (it should not be).

### 4.4 Saving
Same pipeline as Android: free-space check (`volumeAvailableCapacityForImportantUsage`), stream
copy into `Application Support/media/` (excluded from iCloud backup is optional — ask the owner),
SHA-1, duplicate dialog, DB insert.

## 5. Shared rules
- File naming: `SaveStatus_YYYYMMDD_HHMMSS.ext`, local time of saving; add `_2`, `_3` on collision.
- Deleting a saved item deletes the file and the DB row; exported gallery copies are not touched.
- Thumbnails and metadata caches can be cleared from Settings › Storage without touching saved media.
- Privacy: no analytics SDKs that collect media or file names. Crash reporting, if added, must strip paths.
- Store listings: describe the app as independent; do not use WhatsApp trademarks in the app name
  or icon. Have the owner review the listing against WhatsApp's brand guidelines and each store's policies.

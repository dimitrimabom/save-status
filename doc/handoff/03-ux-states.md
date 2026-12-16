# 03 — UX states

Visual reference: `design/screenshots/android__States.png` (all 15) and the snackbar/dialog/empty
components in `components__Components.png`. Every state explains what happened in plain words and
offers one clear next action. Icons sit in a 68 dp circle; colours per the table.

| # | State | Trigger | Where | Icon · tone | Title | Message | Primary action | Secondary |
|---|---|---|---|---|---|---|---|---|
| 1 | First launch | No onboarding done | Full screen | SAVE STATUS mark · green | Welcome to SAVE STATUS | Connect a source to see statuses already on this phone. | Get started → Onboarding | — |
| 2 | No permissions | Source never granted (Android) | Status tab, source card | lock · green | Folder access needed | Allow access to the status folder. Nothing leaves your phone. | Grant access → SAF picker | Learn more → guidance |
| 3 | No WhatsApp installed | `com.whatsapp` absent | Status tab / source card | speech bubble · neutral | WhatsApp isn’t installed | Install WhatsApp and view some statuses, then come back. | Check again | Use Business (if installed) |
| 4 | No WhatsApp Business | `com.whatsapp.w4b` absent | Business source | briefcase · neutral | Business isn’t installed | You can still browse statuses from WhatsApp. | Switch to WhatsApp | — |
| 5 | No statuses found | Folder readable, 0 media | Status tab | image · green | No statuses yet | Statuses appear after you view them in WhatsApp. Watch a few, then refresh. | Refresh | Open WhatsApp (launch intent) |
| 6 | No internet | Offline AND user opens a network action (support, policy, rate) | Inline / that screen | wifi-off · neutral | You’re offline | Browsing and saving still work. Support and app updates need a connection. | Try again | — |
| 7 | Loading media | Scan or import in progress | Grid area | skeleton tiles (pulse 1.4 s) + "Looking for statuses…" | — | — | — | — |
| 8 | Download successful | Save finished | Snackbar, 4 s | check-circle · green | — | Saved to Downloads (or "Saved {n} items") | View → Downloads | — |
| 9 | Download failed | Copy/IO error | Snackbar, until dismissed | alert · error | — | Couldn’t save {n} item(s) | Retry | — |
| 10 | Duplicate detected | SHA-1 already saved | Dialog | copy · green | Already saved | This video is already in Downloads. Save another copy? | Keep both | Skip (default) |
| 11 | Storage full | Free space < needed + 20 MB | Dialog or full card | storage · warning (`#8A5F00` on `#FCEFCC`) | Not enough space | Free at least {MB} MB to save these {n} videos. | Manage storage → Settings › Storage | Save photos only (when mixed selection) |
| 12 | Source folder unavailable | Stored tree URI no longer resolves | Status tab / source card | folder · error | Folder not found | WhatsApp may have moved it after an update. Pick it again. | Select folder → SAF picker | — |
| 13 | Permission revoked | Persisted permission missing | Status tab / source card | lock · error | Access was turned off | Android removed folder access. Grant it again to keep browsing. | Grant again → SAF picker | — |
| 14 | Empty downloads | 0 saved items | Downloads | download · green | Nothing saved yet | Tap Save on any status to keep it here, even after it expires. | Explore statuses → Status (iOS: Import) | — |
| 15 | Empty favorites | Favorites tab, 0 items | Downloads › Favorites | heart · green | No favorites yet | Tap the heart on a saved photo or video to pin it here. | Browse downloads → All tab | — |

## iOS equivalents
States 2, 3, 4, 12, 13 do not exist on iOS. Use instead:
- **Empty import inbox:** title "Nothing imported yet", message "Share a photo or video to SAVE STATUS, or pick one from Photos or Files.", actions "Import from Photos" / "How it works".
- **Photos access denied** (only matters for export): "Allow SAVE STATUS to add to Photos in Settings." → open app settings.

## Rules
- A state replaces only the area it concerns (e.g. one source card), not the whole screen, unless nothing else can show.
- States 8–10 never block browsing. Snackbars sit above the nav bar.
- Every state has a test (widget/UI test) that renders it from fake data.

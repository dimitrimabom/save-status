# Brief for the coding agent

Copy everything below the line into your coding agent, with this folder attached or in the repo.

---

You are building **SAVE STATUS**, a production-quality mobile app for **Android and iOS**, from a
finished design. The full handoff is in this folder. Read, in this order:

1. `README.md` — map of the package.
2. `docs/01-product-spec.md` — screens, navigation, behaviour, copy.
3. `docs/02-platform-implementation.md` — the platform rules. **These are hard constraints.**
4. `docs/03-ux-states.md` and `docs/04-design-system.md`.
5. `docs/05-build-plan.md` — work milestone by milestone; each one ends with its acceptance checks.

Look at `design/screenshots/*.png` for every screen you build and match them closely. Exact
spacing, sizes and copy are in `design/source-artboards/**/*.dc.html` (HTML with inline CSS).
Colours, type and spacing come **only** from `design/tokens/tokens.json` (Flutter: use
`design/tokens/save_status_theme.dart`). Do not invent new colours.

## Stack

Recommended: **Flutter (stable) + Dart**, Material 3, with small native modules:
- Android (Kotlin, MethodChannel): Storage Access Framework folder access and listing, MediaStore export.
- iOS (Swift): Share Extension target + App Group, PHPicker, UIDocumentPicker, Photos add-only export.

If the owner asks for another stack (Kotlin/Compose + SwiftUI, React Native), keep every rule in
the docs; only the code changes.

## Non-negotiable rules

- **iOS never scans WhatsApp storage.** On iOS, media arrives only through the Share Extension,
  the Photos picker and the Files picker. Never imply automatic status detection on iOS — in code,
  copy, onboarding or App Store text.
- **Android uses the Storage Access Framework** (`ACTION_OPEN_DOCUMENT_TREE` with persisted URI
  permission). Do **not** request `MANAGE_EXTERNAL_STORAGE`.
- **Everything stays on the device.** No backend, no analytics that upload media, no account.
- Saved files are **copies** in the app's own storage: they must survive the original status
  disappearing (statuses expire after 24 h).
- The brand is independent: never use WhatsApp/Meta logos or WhatsApp's green. Sources are shown
  with generic icons (speech bubble, briefcase) and plain names.
- Credit "Developed by Altplus" with the Altplus logo on the splash and at the bottom of Settings
  (`assets/altplus/`, light and dark versions).
- Accessibility: 48 dp / 44 pt touch targets, text contrast ≥ 4.5:1, labels on every icon-only
  button and every media tile, Dynamic Type / font scale up to 200 %, Reduce Motion respected.
- Support light and dark themes (follow system by default, overridable in Settings).
- Portrait only.

## How to work

- Ask the owner before changing navigation, adding screens or dropping a feature.
- Build the 15 UX states from `docs/03-ux-states.md` as real UI, not TODOs.
- Write unit tests for the scanner, the save pipeline (duplicate check, free-space check, naming)
  and the repository layer; widget tests for each screen's main states.
- At the end of each milestone, list what is done, what is not, and how you checked it.

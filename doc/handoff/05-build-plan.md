# 05 — Build plan and acceptance criteria

Work in this order. Do not start a milestone before the previous one passes its checks.

## M0 — Project setup
- Flutter project (or chosen stack), package id / bundle id from the owner (placeholder `com.altplus.savestatus`).
- Theme from `save_status_theme.dart`, fonts Inter + Manrope, light/dark/system.
- App icons and splash from `assets/`.
- Navigation shell with the 4 tabs per platform (Android: Status; iOS: Import).
**Done when:** app runs on an Android emulator and an iOS simulator, both themes, icons and splash correct.

## M1 — Library core (both platforms)
- DB schema (`SavedMedia`), file storage, save pipeline (free-space check, stream copy + SHA-1, duplicate dialog, naming), delete.
- Downloads screen: tabs, sort, grid/list (Android), selection, share, export to gallery, favorites.
- Media viewer: photo zoom/swipe, video playback, actions.
- States 8, 9, 10, 11, 14, 15.
**Done when:** imported test files can be saved, viewed, favorited, shared, exported and deleted; duplicates and low storage are handled; unit tests for the pipeline pass.

## M2 — Android sources
- Package detection, SAF grant with initial URI, persisted permissions, validation.
- Scanner, thumbnails, durations, cache. Status explorer with filters, sort, refresh, selection, batch save.
- Connect sources screen, Home source cards, Settings › Sources.
- States 2, 3, 4, 5, 7, 12, 13.
**Done when:** on a real device with WhatsApp, viewed statuses appear within 1 s of opening Status; saving works after the status expires; revoking access in system settings shows state 13; no `MANAGE_EXTERNAL_STORAGE` in the merged manifest.

## M3 — Import (both platforms)
- Android: Import media screen, Photo Picker, document picker, receive-share intents.
- iOS: Import tab, PHPicker, document picker, Share Extension + App Group inbox, Add your statuses screen.
**Done when:** on iOS, sharing 3 items from Photos to SAVE STATUS shows them under "Shared to SAVE STATUS" after opening the app; no code path reads outside the app/App Group containers.

## M4 — Home, onboarding, settings, polish
- Home per platform, onboarding (iOS copy variant), splash with Altplus credit, full Settings incl. storage management.
- Notifications (Android, opt-in), haptics, motion, Reduce Motion.
- State 1, 6, iOS empty inbox.
**Done when:** first launch → onboarding → sources/import → Home works on both platforms; later launches open Home.

## M5 — Quality
- Accessibility pass (TalkBack, VoiceOver, 200 % font, contrast).
- Small (360 dp) and large phones; foldable/tablet column counts.
- Performance: Status grid scrolls at 60 fps with 300 items; cold start < 1.5 s on mid-range Android.
- Tests: unit (pipeline, scanner, repositories), widget (every screen + every state), one integration test per platform for the main flow.

## Global acceptance checklist
- [ ] Every screen matches its screenshot (layout, copy, colours) in light and dark.
- [ ] All 15 states (and iOS equivalents) reachable and tested.
- [ ] iOS never claims or attempts automatic status detection.
- [ ] Android uses SAF only; no all-files access.
- [ ] Saved media survives the original status being deleted.
- [ ] Nothing leaves the device; no account; no tracking.
- [ ] "Developed by Altplus" with logo on splash and Settings, correct version per theme.
- [ ] Touch targets 48 dp / 44 pt; labels on all icon buttons and tiles.

## Open decisions for the owner
1. Final stack (Flutter recommended) and minimum OS versions (proposed Android 7.0 / API 24, iOS 16).
2. Package / bundle identifier and store developer account (Altplus).
3. Exclude saved media from iCloud/Google backup, or include it?
4. Languages beyond English at launch (French?).
5. Privacy policy and support URLs.

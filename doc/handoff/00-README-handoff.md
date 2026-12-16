# SAVE STATUS — Developer handoff package

*Keep what matters.* — Developed by **Altplus**.

SAVE STATUS is a mobile media utility (Android + iOS) to discover, preview, save, organise and share
WhatsApp and WhatsApp Business status photos and videos. Everything is processed on the device.

This folder is everything a developer (human or coding agent) needs to build the app from the
approved design. **Start with `AGENT_PROMPT.md`** if you are handing it to an agent.

## What's inside

| Path | What it is | Read it when |
|---|---|---|
| `AGENT_PROMPT.md` | Ready-to-paste brief for a coding agent | First |
| `docs/01-product-spec.md` | Product, navigation, every screen: content, behaviour, copy | Building any screen |
| `docs/02-platform-implementation.md` | Android SAF scanning, iOS import & Share Extension, storage, export, data model | Building the data layer |
| `docs/03-ux-states.md` | The 15 non-ideal states: trigger, copy, actions | Building error/empty/loading |
| `docs/04-design-system.md` | Tokens, components, motion, accessibility, responsive rules | Styling |
| `docs/05-build-plan.md` | Milestones and acceptance criteria (definition of done) | Planning and QA |
| `design/tokens/tokens.json` | Source of truth for colours, type, spacing, radius, motion | Always |
| `design/tokens/save_status_theme.dart` | Flutter `ThemeData` built from the tokens | If you use Flutter |
| `design/screenshots/` | PNG of every artboard (1× scale) | To see the target |
| `design/source-artboards/` | HTML/CSS source of every artboard | To read exact sizes, spacing, copy |
| `assets/brand/` | SAVE STATUS mark (SVG + PNG) on light, dark, mono | Splash, headers |
| `assets/app-icon/` | iOS 1024 icon, Play Store 512, Android adaptive foreground + monochrome | App icons |
| `assets/altplus/` | Altplus logo, for light and dark backgrounds | Splash + Settings credit |

Live design canvas (interactive prototype): https://claude.ai/artifact/BJ3FYWfLRmkaKjyCHs8XkZ

## Screens at a glance

**Android** (Material 3, 412 × 915 reference): Splash · Onboarding (3 steps) · Connect sources ·
Home · Status explorer · Media viewer (photo / video) · Downloads · Settings · Import media ·
dark-theme versions of Home and Status · 15 UX states.

**iOS** (390 × 844 reference): Add your statuses (import guidance) · Home · Import · Share extension ·
Downloads · Settings · Media viewer (photo / video). Splash and onboarding are shared with Android.

## Notes on the design files

- Screenshots were rendered without network fonts and without uploaded images: the **Altplus logo
  appears blank in `android__Splash.png` and both `Settings` screenshots** — use the files in
  `assets/altplus/`. Final type is Manrope (headings) and Inter (UI).
- Grey/green/beige rectangles with a mountain glyph are **placeholders for real media thumbnails**.
- Numbers on screens (41 statuses, 412 MB…) are sample data.
- `design/source-artboards/*.dc.html` use a small templating layer (`{{hole}}`, `<sc-for>`,
  `<sc-if>`, a `Component` class). Read them as HTML + inline CSS; the template parts show list
  data and interactive state, not production code.

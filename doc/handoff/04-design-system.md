# 04 — Design system

Source of truth: `design/tokens/tokens.json`. Visuals: `tokens__Tokens.png`,
`components__Components.png`, `brand__Brand.png`.

## 1. Brand
- **Mark:** two offset rounded cards (collection) with a bookmark notch (kept). Files in `assets/brand/`.
  - On light: back `#168C55`, front `#142D24`, ribbon `#F5F7F6`.
  - On dark: back `#4CC08A`, front `#F5F7F6`, ribbon `#142D24`.
  - Clear space ≥ ¼ of the mark on all sides; minimum 20 px.
- **Wordmark:** "SAVE STATUS", Manrope 800, uppercase, tracking 0.12–0.16 em.
- **App icon:** forest `#142D24` background, dark-variant mark at 64 % (iOS 1024, Play 512, Android adaptive foreground in the 66 dp safe zone + monochrome layer for themed icons). Files in `assets/app-icon/`.
- **Altplus credit:** "Developed by" + Altplus logo, always smaller than the SAVE STATUS mark, original colours (`altplus-logo.png` on light, `altplus-logo-on-dark.png` on dark). Used on splash and Settings footer only.
- Never use WhatsApp/Meta logos, WhatsApp green (`#25D366`) or speech-bubble app icons.

## 2. Colour
See tokens. Key rules:
- Filled buttons and text links: `primary700` (light) / `primary` (dark) with `onPrimary` text.
- Selection, active nav indicator, chips on: `surfaceSecondary`.
- Cards: `surface` + 1 px `outline`, no shadow.
- Connected vs not connected: icon (check-circle vs link-off) + outline (solid vs dashed) + label — never colour alone.
- Viewer is always dark (`#050806` Android, `#000000` iOS) with `#4CC08A` accent.

## 3. Typography
Manrope for brand and headings, Inter for UI. Scale in tokens (`display` → `caption`). iOS large
titles 34/41 Manrope 800. Support font scaling to 200 %: rows grow, chips wrap, nothing truncates
except file names (middle ellipsis).

## 4. Components (sizes in dp/pt)

| Component | Spec |
|---|---|
| Primary button | 48 h (56 for full-width footer CTAs), pill, label Inter 600 15, icon 20 + 8 gap |
| Secondary (tonal) | `surfaceSecondary` fill, same shape |
| Outline | 1 px `outline`, transparent |
| Text button | `primary700` label, 12 horizontal padding |
| Icon button | 48 × 48 circle, icon 24, `aria/semantic label` required |
| Source selector | Segmented, 40 h, full pill, 3 equal segments, selected = `surfaceSecondary` + check 16 |
| Filter chip | 34 h (48 touch), radius 8, 1 px outline; on = `surfaceSecondary`, weight 600, leading check |
| iOS segmented | 34 h track `fill`, radius 9; selected segment `surface` + shadow 0 1 3 /14 % |
| Media tile | 3:4, radius 8–10, source badge 22 (white 92 %), saved badge 22 (`#127A4A`), duration pill 20 h (black 66 %, white 11/600), selected = 3 inner ring `primary` + check badge |
| Quick-save button | 40 circle, `surface`, Level 1 shadow, download icon 20 `primary700` |
| Source card | padding 14/16, icon box 44 radius 12, name 15/600, status 13/600, caption 12, trailing 40 h button |
| Permission card | `surfaceSecondary` block, radius 16, lock icon in 40 circle, two actions |
| Android nav bar | 80 + gesture inset, 4 items, active pill 56 × 30 `surfaceSecondary`, label 12 (active 700) |
| iOS tab bar | 49 + home indicator, icons 25, label 10.5, active `primary700` |
| Android top app bar | 64 h, title Manrope 700 22 |
| iOS nav bar | 44 h + large title 34/41 |
| Dialog | radius 28, padding 24, icon 24 top, title 22/28, actions right-aligned text buttons |
| Bottom sheet | radius 28 top, drag handle 32 × 4, rows 52 h with icon 24 |
| Snackbar | `#18221C`, radius 8, min 48 h, leading status icon, action text button |
| Switch | 52 × 32 track, thumb 24 (on) / 20 (off, outlined track) |
| Empty state | icon in 68–72 circle `surfaceSecondary`, title 18–20 Manrope 700, body 13–14 `textSecondary`, primary button 44 |
| Skeleton | `surfaceSecondary` tiles, opacity pulse 0.55 ↔ 1, 1.4 s, staggered 80 ms |

## 5. Motion
| Moment | Duration | Easing | Notes |
|---|---|---|---|
| Page transition | 300 ms | emphasized | Android shared-axis X; iOS native push |
| Media selection | 150 ms | standard | ring + check scale 0.8 → 1 |
| Download confirm | 400 ms | emphasized decelerate | download arrow morphs into check, then snackbar |
| Source connected | 250 ms | standard | dashed outline → solid, label cross-fade |
| Bottom sheet | 300 / 200 ms | emphasized | enter / exit |
| Loading | 1400 ms loop | linear | skeleton pulse; no spinner over content |
Respect Reduce Motion / "Remove animations": replace with 150 ms cross-fades.

## 6. Layout & responsive
- Portrait only. Respect safe areas; draw nothing under the status bar or home indicator except backgrounds.
- Grid columns: ≤ 599 dp → 3; 600–839 → 4; ≥ 840 → 5 with max content width 840.
- Small phones (≤ 360 dp): margins 16, tiles ≥ 104 dp, Home quick actions may wrap to 2 lines.
- Lists use `ListView`/lazy grids; thumbnails decoded at tile size.

## 7. Accessibility
- Contrast ≥ 4.5:1 text, 3:1 large text and icons.
- Semantic labels: tiles "Video, 24 seconds, from WhatsApp, saved"; icon buttons by action.
- Selection mode announces "{n} selected".
- Switch rows: whole row toggles, exposes switch role and state.
- Focus order follows visual order; TalkBack/VoiceOver tested on every screen.

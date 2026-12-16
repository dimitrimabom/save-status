# Save Status — Documentation

*Keep what matters.* — Développé par **Altplus**

Application mobile Android + iOS pour enregistrer et organiser les statuts photo/vidéo WhatsApp et
WhatsApp Business, **100 % sur l'appareil** (pas de backend, pas de compte, pas de tracking).

## Documents projet (FR)

| # | Document | Contenu |
|---|---|---|
| 01 | [Stack technique](01-stack-technique.md) | Flutter, paquets, modules natifs, architecture, arborescence, décisions ouvertes |
| 02 | [Design tokens](02-design-tokens.md) | Toutes les couleurs, typo, espacements, rayons, ombres, motion, composants, marque |
| 03 | [Étapes de création](03-etapes-de-creation.md) | Jalons M0 → M5 avec commandes et critères de validation |
| 04 | [Avancement](04-avancement.md) | Ce qui est fait, écarts assumés par rapport au plan, ce qui reste |

## Handoff d'origine (EN, issu de Claude Design)

| Document | Contenu |
|---|---|
| [00-README-handoff.md](handoff/00-README-handoff.md) | Carte du package de handoff |
| [AGENT_PROMPT.md](handoff/AGENT_PROMPT.md) | Brief prêt à coller pour un agent de code + règles non négociables |
| [01-product-spec.md](handoff/01-product-spec.md) | Produit, navigation, chaque écran (contenu, comportement, textes) — **cahier des charges** |
| [02-platform-implementation.md](handoff/02-platform-implementation.md) | SAF Android, Share Extension iOS, stockage, export, modèle de données |
| [03-ux-states.md](handoff/03-ux-states.md) | Les 15 états non idéaux (déclencheur, texte, actions) |
| [04-design-system.md](handoff/04-design-system.md) | Design system de référence |
| [05-build-plan.md](handoff/05-build-plan.md) | Jalons et critères d'acceptation |

## Ressources design

| Dossier | Contenu |
|---|---|
| [`../design/tokens/`](../design/tokens/) | `tokens.json` (source de vérité) + `save_status_theme.dart` |
| `../design/screenshots/` | PNG de chaque écran (Android, iOS, tokens, composants, flow) |
| `../design/source-artboards/` | HTML/CSS de chaque écran (tailles, espacements, textes exacts) |
| `../assets/` | Logo Save Status, icônes d'app, logo Altplus |

Prototype interactif : https://claude.ai/artifact/BJ3FYWfLRmkaKjyCHs8XkZ

## Règles non négociables (rappel)

1. **iOS ne scanne jamais le stockage WhatsApp** — import uniquement via Share Extension, Photos, Fichiers.
2. **Android = Storage Access Framework** — jamais `MANAGE_EXTERNAL_STORAGE`.
3. Tout reste sur l'appareil ; les médias enregistrés sont des **copies** qui survivent à l'expiration (24 h).
4. Marque indépendante : pas de logo/vert WhatsApp.
5. Crédit « Developed by Altplus » sur le splash et en bas des Réglages.
6. Accessibilité : 48 dp / 44 pt, contraste ≥ 4,5:1, labels partout, police 200 %, Reduce Motion.
7. Thèmes clair + sombre ; portrait uniquement.

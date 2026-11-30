# ADR-002 — Couleurs pilotées par le thème (interdiction de forçage hors thème)

- **Statut** : Accepté
- **Date** : 2026-11-20

## Décision

Les couleurs de marque et d’action (primaire, secondaire, états) doivent provenir du **thème** (tokens `--bui-color-*` / `boilerplates-ui`, variantes de composants). Il est **interdit de forcer des couleurs hors thème** sur les composants d’interface (ex. hex en dur, classes locales de couleur, `!important` contournant le thème).

- Utiliser les composants/variantes `boilerplates-ui` (ex. `bui-button--primary`, `<Button>`) pilotés par le thème.
- Les décors de mise en scène (overlays/fonds photo) peuvent être locaux mais ne doivent pas redéfinir les couleurs sémantiques d’action ; préférer `var(--bui-color-primary)` pour les accents.

## Conséquences

Homogénéité entre pages (hero, formulaires, contact), maintenance et personnalisation par thème facilitées. Voir ADR commun (poc-micro-saas ADR-006).

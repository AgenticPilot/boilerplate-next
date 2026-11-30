# ADR-001 — Grille de 12 colonnes obligatoire

- **Statut** : Accepté
- **Date** : 2026-11-20

## Décision

Toutes les mises en page utilisent une **grille de 12 colonnes** comme référence.

- Implémentation CSS : `display: grid; grid-template-columns: repeat(12, minmax(0, 1fr));` ; positionnement des enfants via `grid-column` (spans/début-fin) avec adaptations responsive.
- Les bannières/médias peuvent être pleine largeur viewport, mais le contenu s’aligne sur la grille 12 colonnes du conteneur.
- Utiliser les primitives/layouts de `boilerplates-ui` lorsqu’ils existent ; sinon, respecter cette grille dans les CSS modules/composants.

## Conséquences

Alignements cohérents, personnalisation et responsive prévisibles sur tous les projets dérivés du boilerplate.

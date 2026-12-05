---
name: art-styles
description: Art direction for Blender models in one of three styles - low-poly (PS1/PS2 look, minimal polygons, flat materials, strong atmosphere), cartoon (bold colours, squash-and-stretch shapes, graphic silhouettes) or stylized (shape language, exaggeration, colour harmony, hand-painted look). Use before modelling any prop, character, building or environment piece, so every asset in a game shares one look.
---

# Art styles

1. Read the style in the game's `GAME.md`. If it names none, ask the user to pick one before modelling, and write the answer into `GAME.md`.
2. Read only the guide for that style. Paths inside a guide are relative to the guide's own folder.

| Style | Guide | Fits |
|---|---|---|
| Low-poly | `lowpoly/GUIDE.md` | Horror, retro, moody worlds, very cheap on phones |
| Cartoon | `cartoon/GUIDE.md` | Simulators, kids' and trend games, bright and bouncy |
| Stylized | `stylized/GUIDE.md` | Adventure and fantasy, painted look, more detail |

3. Keep one style per game. Mixing styles is the fastest way to make a game look cheap.
4. Triangle budgets for every style are in `../references/polycount-budgets.md`.

The guides mention each other by their old names: `lowpoly-style` is `lowpoly/GUIDE.md`, `cartoon-style` is `cartoon/GUIDE.md`, `stylized-style` is `stylized/GUIDE.md`.

# References for {{GAME_NAME}}

Examples of what the owner likes, and does not like, for this game. Each folder has its own `INDEX.md`; open only the ones a task needs.

| Folder | What goes in it | Subfolders |
|---|---|---|
| [`_inbox/`](_inbox/) | Drop anything here unsorted. Claude sorts, renames and indexes it (`game-references` skill). | - |
| [`own-art/`](own-art/INDEX.md) | The owner's own sketches and concept art. The only art that may be recreated 1:1. | `sketches`, `concept-art`, `characters`, `ui` |
| [`style/`](style/INDEX.md) | The game's overall look. | `palette`, `mood`, `lighting`, `art-style` |
| [`gameplay/`](gameplay/INDEX.md) | How other games play: real screenshots and key frames of clips. | `first-minute`, `core-loop`, `progression`, `social`, `monetization-moments` |
| [`ui/`](ui/INDEX.md) | Menus, HUD, buttons, popups. | `hud`, `menus`, `shop`, `rewards-popups`, `buttons-icons`, `loading-title`, `mobile-layouts` |
| [`vfx/`](vfx/INDEX.md) | Effects. | `hits-impacts`, `pickups-rewards`, `abilities`, `ambient-world`, `ui-effects` |
| [`animation/`](animation/INDEX.md) | Motion of characters, objects, creatures and cameras. | `characters`, `objects`, `creatures`, `cameras-cutscenes` |
| [`models/`](models/INDEX.md) | Models and how they look. | `characters`, `animals-pets`, `props`, `weapons-tools`, `vehicles`, `nature`, `buildings` |
| [`maps/`](maps/INDEX.md) | Map layout and look. | `layouts`, `zones-biomes`, `surfaces-materials`, `hubs-lobbies`, `landmarks`, `obstacles` |
| [`sound/`](sound/INDEX.md) | Sounds and music. Usually links or Roblox asset ids, listed here rather than files. | `sfx`, `music`, `ambience`, `ui-sounds` |
| [`store/`](store/INDEX.md) | Store page graphics of other games: icons, thumbnails and ads. | `icons`, `thumbnails`, `ads` |
| [`marketing/`](marketing/INDEX.md) | Promo of other games: short videos, posts, trailers. | `short-videos`, `social-posts`, `trailers` |
| [`bad/`](bad/INDEX.md) | What to avoid. Make a subfolder named like the area (bad/ui, bad/maps) when the first one comes in. | - |

Rules:
- Real gameplay only for other games (screenshots, clip frames), never their thumbnails or promo art, except in `store/` and `marketing/`, which are about exactly that.
- Other games are for feel, timing, palette and mood. Never recreate their assets. Only `own-art/` may be recreated.
- Video clips stay out of git (`.gitignore`); their key frames are saved as stills next to them and indexed.
- File names: `<source>-<what>.<ext>`, lowercase with dashes.

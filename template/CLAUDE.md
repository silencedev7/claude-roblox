# {{GAME_NAME}}

@GAME.md

## The game summary

`GAME.md` (above) is this game's summary, and it is loaded into every session. If it still has empty sections or `OPEN` items that the current task needs, load the `new-game-setup` skill and fill them in first.
When the owner settles something about the game (a feature, a product or price, a name, a rule), add it to `GAME.md` under the right heading in the same session, and say in one line that you did. Never delete from it without asking.

## How the game is kept

- Rojo builds the place from this folder (`default.project.json`): code in `src/`, the map in `map/`, assets in `assets/`. Studio is for building, testing and capturing, never for keeping the only copy of anything.
- Anything made in Studio (parts, maps, UI, meshes) is saved back into this folder as files and committed, or it is lost.
- Plans and notes are in `plan/`: `roadmap.md` (stage and next steps), `decisions.md`, `ideas.md`, `approvals.md` (every visual design the owner approved), `playtests/`, `updates/`.
- Visual concepts for the owner to pick from are in `concepts/`. Nothing visual goes into the game without an entry in `plan/approvals.md`.
- Animation specs, previews and exports are in `animations/`.
- References (images, clip frames and written descriptions of what the owner wants) are in `references/`, in folders by area with subfolders, each folder with its own `INDEX.md`. Drop new ones in `references/_inbox/` and ask Claude to sort them (`game-references`). Video clips stay out of git.
- The owner's own gameplay recordings of this game (playtests, bugs, feel) are in `recordings/`, each listed in `recordings/INDEX.md`. Videos stay out of git.
- Tests go in `tests/` as `Name.test.luau` and run with Lune.

## The setup

The skills, hooks and rules in `.claude/` are copies from the Claude Roblox setup folder. Do not edit them here: change them there, then update this game with `node setup-game.js update <this folder>`, run in the setup folder. The rules for game work are in `.claude/rules/game-work.md`.

# Claude Roblox setup

This folder is the master copy of every skill, hook, rule and template used to build Roblox games. `setup-game.js` uses it to create each new game. Each game gets its own copy, so a game works on its own.

## How it is laid out

- Skill folders follow a game's life: `game-creation/`, `game-design/`, `coding/`, `animations/`, `modelling/`, `building/`, `ui/`, `vfx/`, `audio/`, `monetization/`, `testing-qa/`, `release/`, `promotion/`, `post-release/`, `always-on/`. A skill is `<folder>/<skill-name>/SKILL.md`. Skill names must be unique across all folders.
- `template/` is the exact game folder a new game starts from: Rojo project, `src/`, `plan/`, `references/`, `animations/`, `tools/`, and `.claude/` (hooks, rules, settings). `{{GAME_NAME}}` in text files is filled in when a game is made.
- `template/.claude/rules/game-work.md` holds the rules for game work and the table of which skills to load. `template/.claude/hooks/skill-router.js` names skills for each prompt.
- `sound-library/` holds the shared sound files that the `sfx-library` skill picks from. It is not in git. Games find it through `ROBLOX_SOUND_LIBRARY`, which `setup-game.js` writes into each game's settings.
- `setup-game.js` creates a game (`new`) or updates one after a change here (`update`). `update` replaces only what the setup owns and never touches a game's own files.
- `README.md` lists every skill with its source, commit and licence.

## Rules for changing the setup

- Change skills, hooks, rules and the template here, never in a game's copy. Then update each game that should get the change: `node setup-game.js update <game folder>`, and commit in the game.
- A new skill goes in the right lifecycle folder, gets a row in `README.md` (what it does, source repo and commit, licence), and is added to the router (`skill-router.js`) and the table in `game-work.md` if it should be routed to.
- Never put a path to this folder inside a skill. Skills find their own files relative to themselves.
- After changing the router, the template or `setup-game.js`, run both self-checks: `node template/.claude/hooks/skill-router.js --test` and `node setup-game.js test`. The router check fails if it names a skill that does not exist.
- Never use subagents or workflows here either.
- Git is local only. Commit every change as soon as it is done, without asking, with a short message saying what changed. Do not push unless the owner asks. Never commit secrets, API keys, `.env` or `.claude/settings.local.json`; check new files for them first.

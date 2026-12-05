# Claude Roblox setup

## Installation

You need Windows: the tools that build and open test places are PowerShell scripts.

1. Install these:
   - [Claude Code](https://claude.com/claude-code)
   - [Git](https://git-scm.com) and [Node.js](https://nodejs.org) (the LTS version)
   - [Python 3](https://www.python.org) (sound library and image tools)
   - [Roblox Studio](https://create.roblox.com)
   - [Rokit](https://github.com/rojo-rbx/rokit) (it installs Rojo, Selene, StyLua, Luau LSP and Lune for each game)
2. Download this setup (accept the GitHub invite first):
   ```
   git clone https://github.com/silencedev7/claude-roblox.git
   cd claude-roblox
   ```
3. Download the shared sound files (about 150 MB, kept out of git). They go in `sound-library/` here:
   ```
   python audio/sfx-library/scripts/library.py fetch
   ```
4. Turn on Roblox Studio's MCP server in the Assistant settings and connect it to Claude Code: <https://create.roblox.com/docs/studio/mcp>.
5. Make a game. Open a terminal in the setup folder and run these commands one at a time, in this order, using your own folder and game name. Wait for each one to finish before you type the next. `rokit install` may ask you to trust each tool: answer yes. If a command shows an error, stop there and fix it first.
   ```
   node setup-game.js new "C:\Games\My Game" "My Game"
   cd "C:\Games\My Game"
   git init
   rokit install
   rojo plugin install
   ```
6. Open Claude Code in the game folder (`claude`) and say "set up this game". The `new-game-setup` skill asks you about the idea, the name and the Roblox setup, and writes `GAME.md`.

Optional, for some skills:
- 3D models and character animations: [Blender](https://www.blender.org) and [uv](https://docs.astral.sh/uv/). Each game's `.mcp.json` starts the Blender connection with `uvx`. See `modelling/roblox-blender-export/SKILL.md`.
- Picking sounds by listening: `earshot`. See `audio/earshot/SKILL.md`.

To get updates: run `git pull` in the setup folder, then `node setup-game.js update <game folder>` for each game, and commit in the game.

The master copy of every skill used to build Roblox games with Claude. Change skills here, then update the games.

The folders follow a game's life: create, design, build, test, release, promote, run.

## Skills

"Own" means written for this setup. Every other skill was copied from the old setup on 2026-12-01; its source repo, commit and licence are listed. Skills mention other skills by name, and some names come from their source repos and are not in this setup. Those mentions can be ignored.

### game-creation

| Skill | What it does | Source, licence |
|---|---|---|
| `new-game-setup` | New-game checklist: walks the user through every decision and the Roblox setup only they can do, writes `GAME.md` | Own |
| `game-references` | Adds and sorts a game's references: images from `references/_inbox/`, clip key frames (clips stay out of git), `desc:` lines for looks the owner describes, sound links; per-folder `INDEX.md` with Take and Ignore; how tasks use them | Own |
| `visual-approval` | The owner approves every visual design before it goes in: concept options on one labelled sheet (`scripts/concept_sheet.py`, with circle and icon-size previews), logged in `plan/approvals.md`; approved SETs let more of the same kind go in with an overview sheet afterwards | Own |
| `game-creation` | Stages from idea to prototype, MVP, polish and release, with an exit test for each | Own |

### game-design

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-game-design` | Core loop, FTUE, economy, retention, juice | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-trend-game` | Fast trend games (Steal/Grow a ___) under 2026 rules | lihfolk-cy/v2-vault @ 43ba05d, CC BY 4.0 (credit "LihFolk Vault V2") |
| `game-feel` | Screen shake, hit-stop, tweens, squash and stretch | gamedev-skills/awesome-gamedev-agent-skills @ c6ca6c4, Apache-2.0 |
| `roblox-simulator-economy` | Cost curves, income, rebirths, big numbers, egg odds | gamedev-skills/awesome-gamedev-agent-skills @ c6ca6c4, Apache-2.0 |
| `roblox-quest-progression-systems` | Quests, achievements, unlocks, dailies | AshExplained/roblox-skills @ a3a7b94, MIT |
| `roblox-social-systems` | Friends, parties, trading, social features | AshExplained/roblox-skills @ a3a7b94, MIT |
| `roblox-game-systems` | Pets, inventories and common game systems | EL4CTEO/roblox-skills @ 551483f, MIT |
| `onboarding-ftue` | The first 60 seconds to 5 minutes, with timing targets and tests | Own |

### coding

| Skill | What it does | Source, licence |
|---|---|---|
| `luau-expert` | Strict, typed, modern Luau | afrxo/roblox-agent-skills @ ff50be7, MIT; `shared/integration-policy.md` copied in beside it |
| `roblox-studio-workflow` | Editing a place or Rojo project safely and proving changes | gamedev-skills/awesome-gamedev-agent-skills @ c6ca6c4, Apache-2.0 |
| `roblox-data` | Player saves and shared or cross-server data | Merge of `roblox-datastores` (gamedev-skills @ c6ca6c4, Apache-2.0) and `roblox-server-data` (TabooHarmony/roblox-brain @ 35a0503, MIT, now `references/server-data*.md`) |
| `roblox-networking` | Remotes, server authority, replication | gamedev-skills/awesome-gamedev-agent-skills @ c6ca6c4, Apache-2.0 |
| `roblox-security` | Exploit hardening and audits | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-physics` | Forces, constraints, raycasts | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-npc-ai` | NPC behaviour and pathfinding | EL4CTEO/roblox-skills @ 551483f, MIT |
| `roblox-characters` | Character lifecycle, Humanoid, rigs, respawn | gamedev-skills/awesome-gamedev-agent-skills @ c6ca6c4, Apache-2.0 |
| `roblox-lessons` | Measured traps from another developer's shipped games, one reference file per area: UI layout, Studio MCP, saving, purchases, Open Cloud, bones and rigs, custom characters and NPCs, imported assets, world building, economy | rodrigo-guerraa/roblox-hub @ ed54aae, MIT. Changed: the line saying it overrides other skills and the hub-sharing section are gone, the parts of `ai-workflow.md` about parallel sessions, a shared Studio and a Git remote are cut, and a section says what differs in this setup |

### animations

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-player-animations` | Spec in numbers, then Blender build, then GIF approval, then ship | Own; the example spec is the owner's |
| `animate-roblox-characters` | Builds R6/R15 animations in Blender on real Roblox rigs, exports, makes the GIF | dillydog580/animate-roblox-characters @ 9f73625, MIT; bundles Cautioned's `rbx_anims_v2.6.3.zip` (GPL-3.0) |
| `roblox-animation-playback` | Playing animations in the game: Animator, priorities, markers, ownership, fixes | Own |
| `roblox-object-animations` | Animating objects: held items (flips, reloads, twirls) keyed with the character through a Motor6D, world objects and pickups driven by code (`ObjectMotion.luau`, Lune-tested), first-person viewmodels; spec and video approved first | Own |
| `roblox-hero-moments` | Cutscenes, reveals, celebrations: reference, beat sheet, build | Own (from the old setup, 2026-12-01) |

### modelling

| Skill | What it does | Source, licence |
|---|---|---|
| `blender-core` | Base for any Blender task through MCP | EL4CTEO/blender-skills @ ab601e2, MIT; links to dropped Blender skills marked "(not in this setup)" |
| `blender-modeler`, `prop-artist` | Modelling and props | arjun988/blender-skills @ 904f095, MIT |
| `blender-asset-qa`, `blender-game-optimization` | Mesh checks; triangle budgets and reduction | EL4CTEO/blender-skills @ ab601e2, MIT |
| `roblox-blender-export` | Scale, pivot, FBX export, upload to Roblox | jocoding-inc/roblox-skills @ c45000b, MIT |
| `art-styles` | One skill for low-poly, cartoon and stylized; each style is a `GUIDE.md` | Merge of arjun988/blender-skills @ 904f095 (`lowpoly-style`, `cartoon-style`, `stylized-style`), MIT |
| `model-from-reference` | Model from images, with measured validation | Merge of `reference-to-3d` and `reference-analysis-validator` (roble3/cc-blender-skill @ a2634b5, MIT) and `blender-image-to-3d` (majidmanzarpour/blender-game-skills @ f0ef293, MIT) |
| `references/` | Shared modelling references (polycount budgets, naming, pipeline) | arjun988/blender-skills @ 904f095, MIT |

### building

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-building` | Geometry, maps, props in Studio | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-world-level-design` | Layout, flow, landmarks, zones | AshExplained/roblox-skills @ a3a7b94, MIT |
| `roblox-lighting` | Lighting, atmosphere, post-processing | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-map-art` | The map kit: every surface (floor, wall, path, trim, edge) as data in `MapKit.luau` with zone colour families, a grid, parts vs meshes vs textures, budgets, an apply-kit Studio command and zone reviews | Own |

### ui

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-ui-first-pass` | References, mock-ups and the "cool first version" bar | Own (from the old setup) |
| `roblox-controller-menus` | Console navigation built in from the first menu, with a proof table | Own (from the old setup) |
| `roblox-ui` | Building Roblox UI, plus device fit and traps | Merge of `roblox-ui` (gamedev-skills @ c6ca6c4, Apache-2.0) and `roblox-gui` (TabooHarmony/roblox-brain @ 22ea420, MIT, now `references/device-fit-and-traps.md`, licence in `LICENSE-device-fit`) |
| `game-ui-ux` | Layout and HUD design rules | gamedev-skills/awesome-gamedev-agent-skills @ c6ca6c4, Apache-2.0 |
| `roblox-input` | Bindings for touch, gamepad, keyboard | TabooHarmony/roblox-brain @ 22ea420, MIT |
| `roblox-localization` | Translation and text fit | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-image-sizes` | Size, shape, safe area and limits for every graphic (store, monetization icons, in-game images, social), with Gemini size lines and how to check a file before upload | Own; Roblox numbers from the Creator Hub docs, checked 2026-12-01 |

### vfx

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-vfx` | Effects through Studio MCP, with measured numbers and runtime rules | Merge of `roblox-vfx-animation` (adnvli/vfxskill @ f17b9a6, MIT) and `roblox-animation-vfx` (TabooHarmony/roblox-brain @ 35a0503, MIT, now `references/runtime-quickref*.md`). Character animation is sent to `roblox-player-animations` |

### audio

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-audio` | Playback, spatial sound, mixing | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `sfx-library` | Sounds picked by listening: a shared sound library in `sound-library/` here, not in git (Kenney's CC0 packs from OpenGameArt, 2,210 CC0 sounds by role from isaiahagi/roblox-ai, packs the owner adds), ranked with `earshot`, an audition page of trimmed and levelled candidates the owner plays, then only the picks uploaded through the Studio MCP. `scripts/library.py` and `scripts/audition.py`, each with `--test` | Own |
| `roblox-sfx` | Finds and proves sounds from the Creator Store by id. The fallback after `sfx-library`: its picks are blind | SyphoDev-yt/roblox-ai-skills @ 5aad881, SyphoDev free licence (`LICENSE.txt`): free to use, change and share, never sell; credit <https://www.youtube.com/@SyphoDev> when sharing. A note at the top says it is the fallback here and which of its claims are out of date |
| `earshot` | Makes and listens to sounds | Leonxlnx/earshot @ 7a7f7c5, MIT |

### monetization

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-monetization` | Passes, products, ProcessReceipt, pricing | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-retention-monetization` | Retention, live ops and fair monetization planning | AshExplained/roblox-skills @ a3a7b94, MIT |

### testing-qa

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-feature-done` | Proving a feature as a player before reporting | Own (from the old setup) |
| `roblox-playtest-qa` | Playtesting through Studio MCP | AshExplained/roblox-skills @ a3a7b94, MIT |
| `roblox-mobile-playtest` | Phone and tablet testing | AshExplained/roblox-skills @ a3a7b94, MIT |
| `roblox-performance` | FPS, memory, network, low-end devices | TabooHarmony/roblox-brain @ 35a0503, MIT |
| `roblox-code-review` | Roblox code review checklist; reports first, fixes what the user approves | Own |

### release

| Skill | What it does | Source, licence |
|---|---|---|
| `roblox-policy` | Maturity questionnaire, paid random items, chat, age rules, asset rights | Own |
| `roblox-publishing-discovery` | Name, description, icon, thumbnails, store page | AshExplained/roblox-skills @ a3a7b94, MIT |

### promotion

| Skill | What it does | Source, licence |
|---|---|---|
| `thumbnail-prompter` | Gemini prompts for thumbnails and icons, from genre research | Own |
| `roblox-growth-marketing` | Launch campaigns, ads, influencers | AshExplained/roblox-skills @ a3a7b94, MIT |
| `social` | Social posts and short video; plus `references/roblox-viral-video-breakdown.md` (own) | coreyhaines31/marketingskills @ 2bf95ed, MIT |
| `hyperframes`, `hyperframes-cli` | Making videos from code | heygen-com/hyperframes @ 4ea027e, Apache-2.0 |
| `openverse-sfx` | Free music and sound effects for videos | varnan-tech/opendirectory @ caac7cd, MIT |

### post-release

| Skill | What it does | Source, licence |
|---|---|---|
| `live-ops` | Update rhythm, events, patch notes, hotfixes | Own |
| `roblox-growth-design` | Reading stats, retention, A/B tests | TabooHarmony/roblox-brain @ 35a0503, MIT |

### always-on

| Skill | What it does | Source, licence |
|---|---|---|
| `caveman` | Short replies | juliusbrussee/caveman @ e74a11c, Apache-2.0. Its `ultracave`/`megacave` aliases are not in this setup |
| `ponytail` | Smallest complete change | DietrichGebert/ponytail @ ebd8654, MIT |
| `find-skills` | Finding more skills | vercel-labs/skills @ e7fd0e9, MIT |

## Not copied from the old setup

Blender sculpting, texture baking, PBR materials, texturing, geometry nodes, hard-surface, retopology and UV, environment kits, scene setup, workflow recipes, export pipelines, character rigging and blender-animation; `caveman-compress`, `rtk-optimizer`, `ultracave`, `megacave`. They are still in the old setup if a game needs one.

## The rest of the setup

| Path | What it is |
|---|---|
| `template/` | The folder every new game starts from: `CLAUDE.md` (loads `GAME.md`), Rojo project with a baseplate and spawn, `src/server`, `src/client`, `src/shared`, `map/`, `assets/`, `animations/` (specs, previews, exports), `plan/` (roadmap, decisions, ideas, playtests, updates), `references/` with `INDEX.md`, `recordings/` (the owner's own gameplay videos, out of git, listed in `INDEX.md`), `tests/`, `tools/` and `.claude/` |
| `template/.claude/rules/game-work.md` | Rules for game work: efficiency, git, Studio, quality bar, which skills to load, small changes |
| `template/.claude/hooks/modes-on.js` | Turns caveman and ponytail on at the start of every session (also used by this folder) |
| `template/.claude/hooks/skill-router.js` | Names the skills for each prompt (36 areas). Areas marked REQUIRED are enforced: as a PreToolUse hook (`--guard`) it blocks edits, Studio changes and Blender changes until one skill from each required area is loaded (`--mark` records loaded skills, per session, in `.claude/skill-state.json`). `--test` checks 70 example prompts and the guard |
| `template/.claude/hooks/*.luau`, `template/tools/*.ps1` | Studio hooks and tools from the old setup: own Studio window, test place cleanup, Luau format and lint after each edit, heredoc check. `rebuild.ps1` also adds the layout audit to each test place |
| `template/tools/LayoutCheck.luau` | Studio-only layout audit, in every test place as `ReplicatedStorage.LayoutCheck` and never in the game: text under 11 px, text that does not fit, buttons under 44 px, off screen, under the touch controls or top bar, overlaps. From rodrigo-guerraa/roblox-hub @ ed54aae, MIT (`LayoutCheck-LICENSE.txt`); `sweep` takes the windows to open and `watch` is removed. How to use it: `roblox-ui-first-pass` section 3 |
| `template/.claude/settings.json` | Hooks, permissions (Studio, Rojo, Lune tools allowed; push, subagents and workflows blocked) |
| `sound-library/` | The shared sound files `sfx-library` picks from (about 150 MB, not in git; `python audio/sfx-library/scripts/library.py fetch` downloads it again). `SOURCES.md` in it lists each source's licence. Picked sounds are not kept here: they go in each game's `sounds/picked/`, which is the folder the owner approves for uploads in Studio. Games find it through `ROBLOX_SOUND_LIBRARY` in their `.claude/settings.json`, which `setup-game.js` sets |
| `setup-game.js` | `new <folder> "<Name>"` makes a game; `update <folder>` refreshes its skills, hooks, rules, tools and settings; `test` runs its self-check |

A game records which setup commit it has in `.claude/setup-version.json`.

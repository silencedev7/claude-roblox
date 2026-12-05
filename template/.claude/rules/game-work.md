# Rules for game work

These rules come from the Claude Roblox setup folder and are copied into every game. Change them there, then update the game; do not edit a game's copy.

## Working efficiently

- Never use subagents or workflows. Do the work in this session. (They use too much of the owner's usage, and the settings block them.)
- Read only what the task needs: `GAME.md` (already loaded), the skills that match, the code you change and what calls it. Do not read whole folders or every reference "for context".
- Load the skills that match the task before starting it (see "Which skills to load"). A skill that names another skill not installed here: ignore that mention.
- When the owner is stuck or asks what to do: give 2 or 3 options, one line each on what it costs and what it gets, then recommend one.

## Git

- Commit every time a piece of work is done (a feature, a fix, a model, a map change, a settings change), without asking, with a short message saying what changed. Do not leave finished work uncommitted.
- Commits are local only. Do not push and do not open pull requests unless the owner asks in that session.
- Commit only your own work. Leave changes you did not make uncommitted, and say they are there.
- Never commit secrets, API keys, `.env` or `.claude/settings.local.json`. Check new files for them first.

## Roblox Studio

- Everything you do in Studio (testing, viewing, capturing, reading or changing a place) happens in a Studio window of your own, on a test place built from this folder: `powershell -File tools/rebuild.ps1 <name-of-the-work>` builds `build-<name>.rbxl` and opens it. Then call `list_roblox_studios` and use the id whose `file` is that build.
- Never use the owner's main window, or any window you did not open, even to look. A hook refuses it.
- As soon as you are done with a test place, close it and delete it: `powershell -File tools/studio.ps1 done build-<name>.rbxl`. Do this before you report. A hook also does it when you stop.
- A test place is thrown away. Anything made in it that should stay (parts, maps, UI, meshes) is saved into this folder as files before `done`.
- If a tool is not available (Studio, Blender, an upload), stop and say so. Do not swap in another method and present the result as if it were the one asked for.

## Quality bar

- **Done means proved as a player.** Before reporting a feature, do it in Play mode the way a player does, and follow it end to end (a claimed reward shows where it is used; a bought pass changes the number). `roblox-feature-done`.
- **No silent stubs.** A button that does nothing, "coming soon", a product with no id, a quest nothing tracks: build it, or list it under "Not built".
- **Test like the owner's testers:** a brand-new save, zero currency, a second player in the server, a save from before the change.
- **A number on screen comes from the same function the server uses to give it.** Never a second copy of the maths in the UI.
- **Console is built into the first menu, not added after.** `roblox-controller-menus`.
- **No letter shows the background through its hole** (o, a, d, p, e, 8...). A thicker `UIStroke` does not fix it, and a dark plate behind the word shows in open letters (T, L, w): put a small dark shape inside each measured hole, and prove it with `text_holes.py` on the capture. `roblox-ui-first-pass` section 3a.
- **Every UI element is captured on a phone, a PC and a console preset** at its largest animated size, with everything that can show at the same time, and the layout audit is run on each (`ReplicatedStorage.LayoutCheck` in the test place; every flag fixed or explained). `roblox-ui-first-pass` section 3.
- **Look at every piece of visual work before calling it done**: capture it in Studio (`screen_capture`, or `video_capture` for anything that moves), or render it in Blender (`look`). Check it against the brief and the Style section of `GAME.md`, fix what is off, and capture again. Motion is reviewed as video or frames, never one still.
- **The owner approves every visual design before it goes into the game** (`visual-approval`). Something new players see (UI, icons, models, map surfaces and pieces, effects, animations, store graphics): 3 to 6 concepts on one labelled sheet, then build the pick. A visible change to something that exists: a before-and-after image first. More items inside an approved set: no approval first, an overview sheet after. A hero moment: reference clip, then a beat sheet the owner approves, then build. Every approval is logged in `plan/approvals.md`, and the report names the entry. **Where it waits (owner, 2026-12-02):** something the owner views in Studio (map, surfaces, props, effects) is built straight into the game's files so it shows in their own Studio through Rojo, logged `PENDING` until they answer and changed or removed if turned down; something judged as an image (icons, UI, cards, store graphics) stays as image files in `concepts/` until approved.
- **The first version is already the cool version**: thick outlines, depth, idle motion, press feedback, sound, and reveals that get bigger with rarity. `roblox-ui-first-pass`, `roblox-hero-moments`.
- **Per-frame motion runs on the client in `RenderStepped` with `dt`.**
- **Player character animations go through `roblox-player-animations`**: spec in numbers, built in Blender, GIF approved, then shipped. Never hand-keyed in Luau.
- **The owner hears a sound before it goes in.** 3 to 5 candidates per sound on an audition page of files they can play (`sfx-library`), picked by listening with `earshot`, never by title alone. Only the pick is uploaded.
- **Before visual or sound work, read the references** (`game-references`): open only the `INDEX.md` of the folders the router names (for example `references/ui/INDEX.md`, sections `shop/` and `buttons-icons/`), plus `style/` and `bad/`. Open only the 2 or 3 files that match, follow their Take and Ignore notes, and say which you used. No visual work starts without at least one real gameplay reference; ask the owner to add some.
- **Keep the artefact, not the window.** A video, sound or image the owner must judge is saved to a file in this folder before the test place is closed.
- **Original games only.** Genre mechanics are fine. Never copy another game's names, characters, art, UI, maps or sounds.
- **When reporting**, say whether the game changed or only a document, what was checked and how (which captures, which devices), what was not checked, what was not built, and what the owner does to see it.

## Which skills to load

A hook (`.claude/hooks/skill-router.js`) names the skills for each prompt by its words. Lines marked REQUIRED must have at least one skill loaded with the Skill tool before any edit, Studio change or Blender change; the hook blocks those until they are. Load skills before starting, not after a block. When the work drifts into an area the prompt did not name (a button task that turns into saving data), load that area's skills from this table too.

| Task | Skills |
|---|---|
| New game, or `GAME.md` has open items the task needs | `new-game-setup` |
| What to build next, which stage, is it ready | `game-creation` |
| Any feature, before reporting it | `roblox-feature-done` |
| Game idea, core loop, genre | `roblox-game-design` or `roblox-trend-game` |
| First minute, tutorial, onboarding | `onboarding-ftue`, `game-feel` |
| Currency, upgrades, rebirths, odds | `roblox-simulator-economy`, `roblox-data`, `roblox-networking` |
| Quests, achievements, dailies | `roblox-quest-progression-systems`, `roblox-data` |
| Pets, inventories, trading, friends | `roblox-game-systems`, `roblox-social-systems`, `roblox-npc-ai` |
| Saving, leaderboards, cross-server | `roblox-data` |
| Remotes, exploits, server checks | `roblox-networking`, `roblox-security` |
| Throwing, physics, projectiles | `roblox-physics`, `roblox-networking`, `game-feel` |
| NPCs and creatures | `roblox-npc-ai`, `roblox-characters` |
| Any Luau code | `luau-expert`; `roblox-studio-workflow` for any Studio edit |
| Anything players see: UI, icons, models, map surfaces, effects, animations, store graphics | `visual-approval` first (concepts, the owner picks, logged), then the rows below |
| Any menu, HUD, popup, banner or icon | `roblox-ui-first-pass`, `roblox-controller-menus`, `roblox-ui`, `game-ui-ux` |
| Controls for console, mobile and PC | `roblox-controller-menus`, `roblox-input`, `roblox-ui` |
| Translation | `roblox-localization` |
| Player character animation | `roblox-player-animations` (it loads `animate-roblox-characters` and `roblox-animation-playback`) |
| Object animation (gun flip, reload, door, chest lid, spinning pickup, first-person viewmodel) | `roblox-object-animations` (route A also uses `roblox-player-animations` and `animate-roblox-characters`) |
| Animation not playing or blending | `roblox-animation-playback`, `roblox-characters` |
| Cutscene, reveal, purchase celebration, world event | `roblox-hero-moments`, then the row below |
| Unlock, hatch, reward or level-up moment | `game-feel`, `roblox-vfx`, `game-ui-ux`, `roblox-ui`, `sfx-library` |
| Effects | `roblox-vfx`, `game-feel` |
| 3D model or prop | `blender-core`, `art-styles`, `prop-artist` or `blender-modeler`, `blender-asset-qa`, `blender-game-optimization`, `roblox-blender-export` |
| Model from a reference image | `model-from-reference`, then the 3D row |
| Map or area | `roblox-world-level-design`, `roblox-map-art`, `roblox-building`, `roblox-lighting`, `roblox-performance` |
| How the map looks: floors, walls, ground, paths, materials, textures, zone colours | `roblox-map-art` (the map kit; never a colour or material set by hand) |
| Sound | `sfx-library` first (rank the local library by listening, audition page, upload the pick), `roblox-audio` to play it; `roblox-sfx` (Creator Store by id) only for what the library lacks; `earshot` to make one |
| Shop, game pass, developer product, egg | `roblox-monetization`, `roblox-security`, `roblox-ui`, `game-ui-ux`; `roblox-simulator-economy` for prices and odds; `roblox-policy` for paid random items |
| Testing, bugs, playtest | `roblox-feature-done`, `roblox-playtest-qa`, `roblox-mobile-playtest` |
| Code review | `roblox-code-review` |
| Lag, FPS, memory | `roblox-performance` |
| Before release | `roblox-policy`, `roblox-publishing-discovery`, `roblox-playtest-qa`, `roblox-mobile-playtest`, `roblox-performance`, `roblox-code-review`, `roblox-security` |
| Any image or graphic (icons, thumbnails, pass, product and badge icons, UI images, social images) | `roblox-image-sizes` for its exact size and shape, every time |
| Store page, thumbnail, icon, key art, Gemini prompts | `thumbnail-prompter`, `roblox-image-sizes`, `roblox-publishing-discovery` |
| Promotion, social, videos | `roblox-growth-marketing`, `social`, `hyperframes`, `openverse-sfx` |
| After release: updates, events, hotfixes | `live-ops`, `roblox-growth-design` |
| Stats, retention, A/B tests | `roblox-growth-design`; Studio MCP's `rbx-instrument-analytics` to add events |
| Unit tests for a ModuleScript | Studio MCP's `rbx-unit-test`, or Lune tests in `tests/` |
| UI layout, testing through the Studio MCP, saving, purchases, Open Cloud, imported models, bones and rigs, custom characters, NPC movement, terrain and props | `roblox-lessons` as well as the row for that work: measured traps from shipped games; read only its reference file for the area |

## Small changes

A small change is a tweak to one thing: a value, a colour, a few lines, one file, one UI element, one effect setting. For these, speed matters as much as quality:

- Skip process steps (brainstorming, written plans, design docs). Do not ask questions the request or the code already answers.
- Load only the first skill of each REQUIRED line the router names, and nothing more. Never skip them: they hold this game's rules, and a hook blocks edits until they are loaded.
- Read only the code you change and what calls it. Make the smallest complete change.
- Check it once: run or build it, and for a visual change take one capture. Exceptions: a UI element that moved or changed size also gets a phone capture, and a change to shared controller navigation code gets the proof table in `roblox-controller-menus` on every menu.
- Report in one or two lines: what changed, and what was not checked.

Anything bigger (a new feature, a system, several files, or anything touching saving, purchases or security) gets the full process and the quality bar. If a "small" change turns out bigger, say so in one line and switch.

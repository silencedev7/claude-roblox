---
name: game-creation
description: Guide a Roblox game from idea to release in stages - idea, prototype, MVP, polish, release - with an exit test for each stage and the skills each stage needs. Use when starting a game, when the user asks what to do next, which stage the game is in, whether it is ready for the next step, or when the user is stuck on what to build.
---

# Game creation

Retention is the main goal at every stage: each stage below has a retention part in its exit test, and every feature must serve a horizon in the Retention table of `GAME.md`.

A game moves through five stages. Do not start a stage before the one before it passes its exit test. Record the current stage at the top of `plan/roadmap.md`.

## 1. Idea

This stage also runs from `new-game-setup` when the user has no idea yet, or only a rough one.

1. **Ask what shapes the ideas** (one round of questions, each with a suggested default):
   - Genres or games the user likes playing, and ones they do not.
   - Solo play, or with friends in the same server.
   - Project size: a small game to finish in a few weeks, or a bigger one.
   - Anything they already want in it (a theme, a mechanic, an animal, a setting).
   - With a rough idea: ask for it in a sentence, and skip what it already answers.
2. **Look at what is working now.** Load `roblox-trend-game` (trend and simulator games) or `roblox-game-design`. Search for the top Roblox games right now in the genres that fit: names, player counts, how new they are, and what a player does in the first minute. Use real, current data (web search) and say where it came from. Note gaps: popular loops with few good games, or themes nobody has done with that loop.
3. **Give 3 options.** For each one:
   - **Pitch:** one line a player would understand.
   - **Core loop:** one sentence.
   - **Hook:** the moment players would clip or tell a friend about.
   - **Why players come back:** the reason to return tomorrow and next week (the retention plan in one line each).
   - **Competes with:** 2 or 3 real games, and what this one does differently.
   - **Size:** small, medium or big to build, in one line.
   With a rough idea, make all 3 sharper versions of it, each pushing a different strength.
4. **The user picks one, mixes parts, or asks for 3 more.** Ask with the question tool: options A, B, C and "3 new ideas"; the tool's "Other" box takes a typed change or mix. When they type one ("B's loop with A's animals", "make it about sharks"), make 3 new versions that follow it and ask again, until they pick. Never pick for them. Write the final choice back as one pitch and loop, and check it still passes the exit test.
5. Write the result in `GAME.md` (pitch, genre, core loop, competes with) and in `plan/decisions.md` (the 3 options and why this one).

- Original games only: genre mechanics are fine; never copy another game's name, characters or look.
- **Exit test:** the pitch fits in one line, the loop fits in one sentence, the idea has a clear reason to come back tomorrow, and the user has picked it.
- Then continue `new-game-setup` from Round 2.

## 2. Prototype (grey boxes)

- Build only the core loop, with plain parts and no art: the action the player repeats, and the reward.
- No menus, no shop, no saving.
- **Exit test:** the user plays it for 5 minutes, and doing the loop is fun without any art, and they want one more round when the 5 minutes end. If it is not fun, change the loop, not the art.

## 3. MVP

- Build the MVP features listed in `GAME.md`, and nothing else. Ideas that come up go in `plan/ideas.md`.
- Include from the start: saving (`roblox-data`), console and phone controls (`roblox-controller-menus`), server checks on every remote (`roblox-security`), and the first 60 seconds (`onboarding-ftue`).
- One feature at a time. Each one is proved as a player with `roblox-feature-done` before the next one starts.
- **Exit test:** a new player can join, understand what to do without help, play the loop, progress, leave with an unfinished goal they want to come back for, and come back to their saved progress. Every row of the Retention table in `GAME.md` has a built feature behind it, at least for Session and D1. Tested on phone, PC and console presets.

## 4. Polish

- Art, sound, effects, animation and juice: `game-feel`, `roblox-vfx`, `roblox-audio`, `roblox-player-animations`, `art-styles`.
- Monetization: `roblox-monetization`. It should be built now, not added after release.
- Analytics: add funnel and economy events (Studio MCP's `rbx-instrument-analytics`) so post-release has data.
- **Exit test:** the full `testing-qa` pass is done (`roblox-playtest-qa`, `roblox-mobile-playtest`, `roblox-performance`, `roblox-code-review`), with no open bugs that block play, the content runway in `GAME.md` is measured and lasts longer than the time to the first update, and retention analytics (funnel steps, D1 return events) are in.

## 5. Release

- `roblox-policy` (maturity questionnaire, policy checks), then `roblox-publishing-discovery` (name, description, icon, thumbnails via `thumbnail-prompter`).
- Promotion plan: `roblox-growth-marketing`, `social`.
- **Exit test:** the game is public, its page is complete, and analytics events arrive.

After release, switch to `live-ops` and `roblox-growth-design`.

## When the user is stuck

Give 2 or 3 options with one line each on what it costs and what it gets, then recommend one. Base the recommendation on the current stage's exit test: the next step is whatever moves the game closest to passing it.

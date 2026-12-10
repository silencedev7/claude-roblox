---
name: new-game-setup
description: Run the new-game checklist for a fresh Roblox game - walk the user through every decision (genre, loop, avatar type, platforms, style, monetization, saving, MVP scope), list the Roblox setup only they can do, and write the game's GAME.md summary. Use right after a new game folder is made, when the user says "new game" or "set up this game", or when GAME.md is missing or has open items that block the current task.
---

# New game setup

The goal is a filled-in `GAME.md` at the game's root. Claude reads it at the start of every session, so every decision here is made once.

## How to run it

Start this in Claude's terminal right after `setup-game.js` makes a game. The owner answers by picking options, so keep it quick and friendly.

**Ask with the question tool (AskUserQuestion), never as plain text.** Each question gets 2 to 4 options with a one-line description, the recommended one first and marked "(Recommended)". The tool always adds "Other" for a typed answer, so free answers and changes need no extra option. Ask 1 to 4 related questions per call. Use multiSelect for "pick any" questions (platforms, mood words, MVP features). Questions that need a typed answer (a pitch, a game they like) are asked in a short line of text instead, one at a time.

1. **Read `GAME.md`.** Ask only about items that are empty or `OPEN`.
2. **How developed is the idea?** (one question): *Fully mapped out* / *Base of an idea* / *Blank slate*.
   - **Fully mapped out:** ask, as text, for the one-line pitch, the core loop and what a new player does in the first minute. Then genre as options.
   - **Base of an idea:** ask them to describe it in a sentence or two (text). Then run the Idea stage of `game-creation`, starting from it.
   - **Blank slate:** ask (options, multiSelect where it fits) which genres they like, solo or with friends, and project size; ask as text for Roblox games they like and anything they already want in it. Then run the Idea stage of `game-creation` from scratch.
3. **Picking an idea.** Show the 3 ideas as short cards in text (letter, title, pitch, loop, hook, why players come back, what it competes with, size). Then ask with the question tool: options *A*, *B*, *C* and *3 new ideas*. When they type a change or a mix in "Other" ("B's loop with A's animals", "make it about sharks", "darker"), make 3 new versions that follow it, from the idea they named if any, and ask again. Repeat until they pick one. Write the picked idea, the options and the trend sources in `plan/decisions.md`.
4. **Name.** If the game still has a working name (the folder name, like "New Game 1"), suggest 4 names that fit the idea and are easy to search for on Roblox, as options; "Other" types their own. Write it as the title of `GAME.md` and in `default.project.json` `"name"`. Never rename the folder: git and other tools point at it.
5. **The player** (one call): target age; platforms (multiSelect, phone, PC and console recommended); avatar type (R15 recommended, R6, player's choice). Then suggest the 2 or 3 games it competes with and let them confirm or change.
6. **The look** (one call): art style (low-poly, cartoon, stylized, the best fit first); mood words (multiSelect, 4 suggestions); palette (3 suggested palettes as options, each described with its colours and hex values). Then ask for reference screenshots: they drop them in `references/_inbox/` and you sort them with `game-references`, now or later.
7. **Systems** (one call): players per server (the genre's usual size first); what is saved (multiSelect); how it makes Robux (multiSelect: game passes, developer products, private servers, nothing yet). Then ask as text what is never sold, and languages as options (English with auto-translation recommended).
8. **Scope and retention.** Suggest 4 to 7 MVP features as a multiSelect, all recommended; they untick to cut. Then suggest the Retention table (why one more round, D1, D7, D30, each a feature) in text and ask them to confirm or change it. At least Session and D1 must be filled, because retention is the main goal. An MVP feature that serves no horizon is cut.
9. **Roblox setup** (one call): who owns the game (my account / a group; ask the group name if a group); which of the Roblox steps below are done already (multiSelect). Every step not done goes in Open items.
10. **Write `GAME.md`** from `references/GAME-template.md` after each step, so nothing is lost if the session ends. "Not decided yet" (or an empty answer) is written as `OPEN` and listed in Open items. Move `plan/roadmap.md` to **Stage: Prototype** once the pitch and loop are set.
11. **Finish:** show a 5-line summary, say what is still open, commit (`Set up the game: GAME.md, plan and tasks`), and offer to plan the first build with `game-creation`.

## Defaults to suggest

| Item | Default | Why |
|---|---|---|
| Platforms | Phone, PC, console | Most players are on phones. Console costs little if menus are built for it from the start. |
| Avatar type | R15 | Player avatars look right, and animations are richer. R6 for PvP combat or obbies. |
| Server size | Genre norm: simulators 8–12, social 20–30, PvP 8–16 | |
| Saving | Currency, upgrades, unlocks, settings | |
| Monetization | Game passes for permanent perks, developer products for boosts and currency | Never sell a win in PvP. |
| Languages | English first, auto-translation on | |
| Art style | Cartoon for simulators and trend games, low-poly for horror | |

## Roblox setup only the user can do

Give these as exact steps, one line each:

1. Decide who owns the game: your account, or a group. **This decides who uploads every animation, sound and mesh.** Group games need assets uploaded to the group. Write the owner in `GAME.md`.
2. In Studio: File, then Publish to Roblox, under that owner. Keep the game private until release.
3. Game Settings, then Security: turn on **Enable Studio Access to API Services** (needed for saving).
4. Avatar Settings: set the avatar type chosen in Round 2.
5. Add collaborators, if any.
6. Only if uploads will be automated: make an Open Cloud API key with only the scopes needed. Put it in the game's `.env`, which is git-ignored. Never paste it into chat or a committed file.

## Rules after setup

- Before any task, check the Open items. If an open item blocks the task, ask about it first. No style decided means no visual work. No owner recorded means no uploads.
- When a feature is finished, update its one line in the Systems section of `GAME.md` in the same commit, and write the detail (decisions, dates, numbers, file paths) in `plan/systems/<system>.md`.
- Keep `GAME.md` under about 150 lines: it is loaded into every session. Detail goes in `plan/systems/`, never here.

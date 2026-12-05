---
name: live-ops
description: Run a released Roblox game - update cadence, limited-time events, weekly content, patch notes, hotfixes, update planning from stats, and keeping the game page and update log current. Use after release when planning the next update, an event or a season, writing patch notes, fixing a live bug fast, or when the user asks what to add next.
---

# Live ops

After release, the job changes from building a game to keeping players coming back. Pair this with `roblox-growth-design`, which reads the stats.

## Rhythm

| What | How often | Example |
|---|---|---|
| Update with new content | every 1–2 weeks while growing | new area, new pets, new tier |
| Limited-time event | every 2–4 weeks | weekend 2x, holiday map, boss |
| Small fixes | as needed | balance, bug fixes |
| Big update | every 1–2 months | new mechanic, new world, rebirth layer |

Release on a fixed day and time, when the game's players are online. Check the Creator Dashboard to find when that is.

## Plan an update

1. Read the stats first (`roblox-growth-design`): D1, D7, session length, where new players drop off, what paying players buy. Write the one number the update should move.
2. Choose the update that moves that number:
   - Low D1: fix onboarding (`onboarding-ftue`).
   - Low D7: add longer goals (`roblox-quest-progression-systems`).
   - Short sessions: more to do per visit.
   - Players run out of content: new content at the top end.
3. Write it in `plan/roadmap.md` with its goal number, then build it with the normal process.
4. After release, compare the number a week later. Write the result in `plan/decisions.md`.

## Events

- An event has a start and an end time, set from the server clock. Store the times in config, not in code, so changing them needs no code change.
- Test it by setting the clock forward on a test server. Test the start, the middle, the end, and a player who joins after it ends.
- Event rewards that are saved must still load after the event ends.

## Patch notes

Write each update in `plan/updates/<date>.md`. Use player words: what is new, what changed, what was fixed. Use a short version for the game description and for social posts (`social`).

## Hotfix (a live bug)

1. Find out how bad it is. Data loss, purchases not granting or a crash on join are urgent. Everything else waits for the next update.
2. Fix only that bug. Test the fix the way the bug happens, with an old save as well.
3. Publish. Then use Creator Hub's server tools to shut down or migrate old servers, so everyone gets the fix.
4. If player data was damaged, write a fix that repairs saves on load, and keep it in until all players have loaded once.
5. Add a line to the patch notes.

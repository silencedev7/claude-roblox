---
name: onboarding-ftue
description: Build and test a Roblox game's first-time user experience - the first 60 seconds to 5 minutes for a brand-new player - spawn, first action, first reward, guidance without walls of text, and the path into the core loop. Use when building or changing the start of a game, when players leave in the first minute, when D1 retention or session length is low, or before release.
---

# Onboarding (first-time user experience)

## Retention first

Player retention is the main goal of every game built with this setup (owner, 2026-12-01). Judge every feature, number and pacing choice by one question: does it make players come back, and play longer when they do? Monetization and virality come second; never trade retention for them.

Think in four horizons, and say which ones a design serves:

- **Session:** fun within 60 seconds, a goal always in reach, a reason to do one more round.
- **D1 (tomorrow):** the player leaves with something unfinished and a reason to return (a goal nearly reached, offline progress, a daily reward or streak).
- **D7 (next week):** longer goals, new things to unlock, friends who play too.
- **D30 (next month):** deep progression (rebirths, collections, mastery), regular new content, a community.

A feature that serves no horizon is cut or moved to `plan/ideas.md`. Write the retention plan and its open numbers in the Retention section of `GAME.md`; read real D1, D7 and session numbers with `roblox-growth-design` once the game is live.

In this skill:
- Onboarding is D1 work. The first session ends with the player seeing a goal they nearly reached and something bigger they want, so they have a reason to come back tomorrow.

Most Roblox players decide in the first minute whether to stay. The goal: a new player does the core action within 15 seconds and gets a reward within 30, without reading.

## Targets

| Moment | Target |
|---|---|
| Spawn to first action | under 15 s |
| First reward (currency, item, level up) | under 30 s |
| First upgrade or unlock bought | under 2 min |
| First "I want that" goal shown (a bigger item, area or pet visible but locked) | under 1 min |
| Text on screen at once | one short line, 6 words or fewer |

## Build it

1. **Spawn facing the action.** The first thing on screen is where to go and what to do. Place the spawn and camera so the first target is in view.
2. **Guide by the world, not by text.** Use an arrow or beam to the target, a glowing object, a path on the ground. Use one short hint line only when needed. Remove each guide once its step is done.
3. **Make the first action impossible to fail.** The first enemy dies in one hit. The first item is next to the spawn.
4. **Make the first reward big.** Give a sound, an effect and a number that pops (`game-feel`, `roblox-vfx`). Early rewards should feel generous.
5. **Show the next goal at once.** After the first reward, show what to spend it on, and something bigger to want.
6. **Teach one thing at a time.** Each new mechanic gets its own step when it is first needed, not at the start.
7. **Never block with menus.** No settings popup, no daily reward popup, no shop popup in the first 2 minutes.
8. **Returning players skip it.** Save tutorial progress (`roblox-data`). A returning player goes straight into the game.

Each guide step works on phone, PC and console (a tap target is reachable on a phone, and a step can be done with a controller).

## Test it

Test as a brand-new player: use a new save, with no currency and nothing unlocked.

- Play it as that player in Studio, and record a video. Time each target in the table above from the video.
- Do it on phone and console presets too.
- Check that a returning player with a save from before the change skips the tutorial.
- After release, check the funnel: add an analytics step for each tutorial step (Studio MCP's `rbx-instrument-analytics`). Fix the step with the biggest drop first.

Report each target as measured, with the time from the video, or as not checked.

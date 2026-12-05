---
name: roblox-quest-progression-systems
description: Design and implement Roblox quests, achievements, collections, unlocks, prestige, daily/weekly goals, progression pacing, reward claims, and objective tracking. Use for short-term and long-term goals tied to retention.
---

# Roblox Quest Progression Systems

## Retention first

Player retention is the main goal of every game built with this setup (owner, 2026-12-01). Judge every feature, number and pacing choice by one question: does it make players come back, and play longer when they do? Monetization and virality come second; never trade retention for them.

Think in four horizons, and say which ones a design serves:

- **Session:** fun within 60 seconds, a goal always in reach, a reason to do one more round.
- **D1 (tomorrow):** the player leaves with something unfinished and a reason to return (a goal nearly reached, offline progress, a daily reward or streak).
- **D7 (next week):** longer goals, new things to unlock, friends who play too.
- **D30 (next month):** deep progression (rebirths, collections, mastery), regular new content, a community.

A feature that serves no horizon is cut or moved to `plan/ideas.md`. Write the retention plan and its open numbers in the Retention section of `GAME.md`; read real D1, D7 and session numbers with `roblox-growth-design` once the game is live.

In this skill:
- The player always sees a goal at each horizon: one for this session, one for today, one for this week, one long-term. Never let them run out of a next goal.
- Daily and weekly goals reset at a fixed, shown time, so players learn when to come back.
- Streaks are forgiving (a missed day pauses or costs a little, not everything), because a lost streak is a common reason to quit.
- The session should end with a goal nearly done, so tomorrow starts with a quick win.

## Goal

Give players clear short-term wins and long-term reasons to return.

## Progression Layers

- Immediate: first reward, first upgrade, first objective complete.
- Session: quest chain, zone unlock, collection progress.
- Multi-day: daily streak, weekly challenge, Day 7 reward.
- Long-term: prestige, mastery, rare collections, leaderboards, social status.

## Quest Design

- Use objectives that reinforce the core loop.
- Show current objective and next reward in the HUD.
- Avoid vague objectives that require menu hunting.
- Reward every cycle, but reserve big unlocks for meaningful milestones.
- Unlock new content near the 2-3 hour mark to fight the Day 3 wall.

## Implementation Rules

- Track canonical quest progress on the server.
- Validate all client-reported actions against server state.
- Separate objective definitions from player progress.
- Make reward claims idempotent.
- Save progress through DataStore-backed profile state.

## MCP Workflow

1. Search for quest/progression scripts and UI.
2. Read definitions, progress mutation, reward, and save scripts.
3. Inspect objective markers and reward UI instances.
4. Patch with `multi_edit` or targeted `execute_luau`.
5. Playtest a full quest loop and check console output.

## Output

Return:

- Progression ladder.
- Objective definitions.
- Reward and claim flow.
- Save requirements.
- Day 1, Day 3, and Day 7 retention impact.

## Next

Tune the reward pacing with `roblox-economy-balancing`, persist progress with `roblox-datastore-persistence`, and verify claims cannot be spoofed with `roblox-security-economy`.


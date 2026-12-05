---
name: roblox-social-systems
description: Design and implement Roblox social systems. Use for parties, clans, groups, friend boosts, gifting, trading, co-op objectives, leaderboards, public celebrations, invites, social retention, and safe player-to-player value exchange.
---

# Roblox Social Systems

## Retention first

Player retention is the main goal of every game built with this setup (owner, 2026-12-01). Judge every feature, number and pacing choice by one question: does it make players come back, and play longer when they do? Monetization and virality come second; never trade retention for them.

Think in four horizons, and say which ones a design serves:

- **Session:** fun within 60 seconds, a goal always in reach, a reason to do one more round.
- **D1 (tomorrow):** the player leaves with something unfinished and a reason to return (a goal nearly reached, offline progress, a daily reward or streak).
- **D7 (next week):** longer goals, new things to unlock, friends who play too.
- **D30 (next month):** deep progression (rebirths, collections, mastery), regular new content, a community.

A feature that serves no horizon is cut or moved to `plan/ideas.md`. Write the retention plan and its open numbers in the Retention section of `GAME.md`; read real D1, D7 and session numbers with `roblox-growth-design` once the game is live.

In this skill:
- Friends are the strongest D7 and D30 driver: players who play with friends come back more. Make playing together better than playing alone (shared goals, friend boosts, things to show off).
- Invites and friend joins give a reward to both players, and the reward is useful in the first session.
- Judge a social feature by how many of the players who use it come back, not by how many use it.

## Goal

Make friends useful early. Social connection is one of the strongest retention multipliers.

## First-Session Social Hooks

- Visible other players doing the core loop.
- Co-op objective or shared reward.
- Friend boost or group bonus that does not punish solo players.
- Public celebration for level up, rare drop, boss defeat, or zone unlock.
- Simple invite or help-request moment.

## System Patterns

- Parties: shared objectives, teleport together, contribution rewards.
- Groups/clans: identity, weekly goals, group upgrades, leaderboards.
- Trading/gifting: server-owned sessions, locked offers, double confirmation.
- Leaderboards: reward participation as well as mastery.
- Commendations: lightweight positive feedback after co-op play.

## Safety

- Validate all player-to-player value exchange on the server.
- Add rate limits for invite, gift, and trade requests.
- Add audit logs for valuable exchanges.
- Avoid designs that enable harassment, spam, or coercive monetization.

## MCP Workflow

1. Search for social, trade, party, leaderboard, and group scripts.
2. Read server and client code before edits.
3. Inspect remotes and UI.
4. Patch with `multi_edit`.
5. Playtest with available players or simulate state with `execute_luau`.
6. Check `get_console_output`.

## Output

Return:

- Social loop.
- Server authority and abuse checks.
- UX surfaces.
- Retention goal.
- Verification steps.

## Next

Secure any player-to-player value exchange (trading, gifting) with `roblox-security-economy`, then verify the social flow with `roblox-playtest-qa`.


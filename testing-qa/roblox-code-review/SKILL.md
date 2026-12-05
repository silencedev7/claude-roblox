---
name: roblox-code-review
description: Review a Roblox game's Luau code for bugs, security holes, performance problems, unneeded code and code that could be simpler, using a Roblox checklist. Reports findings first; fixes only what the user approves. Use when the user asks for a code review, before release, after a big feature, or when the game feels buggy or slow.
---

# Roblox code review

Review first, fix after. Never change code during the review.

## Scope

- Default: the changes since the last review. Use `git log` to find the last commit whose message starts with `Code review`.
- "Full review": every script in `src/`.
- Read only the code in scope, plus what it calls and what calls it.

## Checklist

**Security** (most severe first; see `roblox-security`)
- Every RemoteEvent and RemoteFunction handler on the server checks its arguments: type, range, and that this player is allowed to do it.
- The server decides every reward, price, damage and cooldown. Nothing the client sends is trusted as a value.
- Remotes that change data have rate limits.
- No `RemoteFunction` is invoked from the server to the client.

**Data** (see `roblox-data`)
- Saves use `UpdateAsync` and a session lock, are wrapped in `pcall`, and save on leave and on `BindToClose`.
- A save from before the change still loads.
- Purchases are granted only in `ProcessReceipt`, and never granted twice.

**Bugs**
- Character and Animator references are reset on respawn.
- Connections are disconnected and instances destroyed when no longer needed: watch for leaks in loops and on player leave.
- `WaitForChild` is used where replication may be late. A `WaitForChild` that could hang forever has a timeout.
- Numbers shown in the UI come from the same function the server uses.

**Performance** (see `roblox-performance`)
- No per-frame work on the server that could run on an event instead.
- No `while true do wait()` loops; use events, `task.wait` with a real interval, or `Heartbeat`.
- Per-frame visuals run on the client in `RenderStepped` with `dt`.
- No `FindFirstChild` searches or `GetDescendants` in hot loops.

**Simpler and less code** (see `luau-expert`)
- Dead code, unused variables, unused modules.
- Copies of the same logic in two places.
- Abstractions with one user.
- Code that a built-in Roblox feature already does.

## Report

One finding per item, most severe first:

| # | Severity | File:line | Problem | What happens to a player | Fix |
|---|---|---|---|---|---|

Severity: **Critical** (exploit, data loss, purchase bug), **Bug**, **Performance**, **Cleanup**.

Then ask which to fix. Fix the approved items, test each one as a player, and commit with a message starting `Code review:`.

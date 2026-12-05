---
name: roblox-lessons
description: Hard-won Roblox/Luau gotchas from shipping real games with AI-driven development — UI layout traps (TextScaled, GuiInset, canvas sizing, aspect constraints, phone controls), Studio MCP and Rojo quirks, saving and migrations, purchases and paid-random-items policy, Open Cloud API limits, imported assets, particles and meshes, procedural animation and rigs (bones, Motor6D), custom characters, movement and NPCs, world building (terrain, water, props), audio, economy design. Use before building or debugging UI, saving, monetization, procedural animation, custom characters, NPCs, imported assets, terrain and props, Studio MCP testing, or calling the Open Cloud API: read only the reference file for that area.
---

# Roblox lessons (from shipped games)

Facts below were each learned by breaking something in another developer's shipped games (source: rodrigo-guerraa/roblox-hub, MIT). Read only the reference file that matches the area you are working in.

They are one team's measurements. This game's rules (`GAME.md`, `.claude/rules/game-work.md`) win over them. Where a lesson disagrees with another skill, say so and check it in Studio before relying on either.

## What is different in this setup

- "The maintainer" in these files is the owner.
- Studio here is your own window on a test place built from the folder (`tools/rebuild.ps1`), not `rojo serve` into the owner's window. Lessons about Rojo reconnecting, waiting for a sync, or asking for Studio to be brought to the front become: rebuild the test place.
- Tests here are Lune tests in `tests/`, not TestEZ specs.
- `DevTools`, `WalkTest`, `.sandbox/` and `scripts/check.sh` named in these files belong to the source repo and are not in this setup. The layout audit is here as `tools/LayoutCheck.luau` (see `roblox-ui-first-pass` section 3).
- `docs/decisions.md` there is `plan/decisions.md` here.

## The twelve that bite most often

1. **`TextWrapped = false` after `TextScaled = true` turns TextScaled off.** Set TextScaled last. → `references/ui.md`
2. **`AbsolutePosition` is always measured from below the top bar** (~58 px on phones), even in `IgnoreGuiInset` guis. Screen Y = AbsolutePosition.Y + inset. → `references/ui.md`
3. **`AutomaticCanvasSize` undercounts rows sized by `UIAspectRatioConstraint`**, cutting off the end of lists. Size the canvas from `UIListLayout.AbsoluteContentSize`. → `references/ui.md`
4. **Never rename a DataStore to change the save format** — that's a new empty store (everyone's progress gone). Migrate step by step instead. → `references/data.md`
5. **Purchases: one receipt handler, dedupe by `PurchaseId` stored in the player's own save**, `NotProcessedYet` whenever unsure. → `references/monetization.md`
6. **Coins buyable with Robux make every coin-funded random roll a paid random item**: odds before purchase + `PolicyService.ArePaidRandomItemsRestricted` gating. → `references/monetization.md`
7. **`shared.*` read from MCP `execute_luau` is a sandbox, not the game's.** Use a temporary Script to call real server APIs. → `references/studio-mcp.md`
8. **Kicking the only player during Play start wedges the MCP's Play button** until Play/Stop is pressed by hand in Studio. → `references/studio-mcp.md`
9. **Open Cloud API keys can create passes/products and edit the game page, but can't make a game public, upload thumbnails, or create badges without a spend-Robux scope.** → `references/open-cloud.md`
10. **Third-party models with any script are rejected outright** (backdoors are common). → `references/assets-visuals.md`
11. **`Bone.Transform` never replicates**, so poses set on the server never reach clients. Every client animates every character from replicated state (velocity, attributes). → `references/animation-rigs.md`
12. **A Humanoid with no legs has almost no traction** and slides like on ice. Drive its flat velocity with a client-side `LinearVelocity` while grounded. → `references/characters-movement.md`

## Reference files

| File | Covers |
| --- | --- |
| `references/ui.md` | Text scaling, insets, canvas sizing, aspect constraints, layering, phone controls, fonts, live-updating lists, layout audits, menus with no character, painted minimaps |
| `references/studio-mcp.md` | Driving Studio through the MCP: contexts, Play, prompts, screenshots, keys and cameras, emulator, uploads, multi-client, Rojo sync |
| `references/data.md` | ProfileStore, Studio-only stores, migrations, initial-sync remotes, reading live saves, onboarding funnels |
| `references/monetization.md` | Receipts, passes vs products, pass ownership checks, purchase prompts, pricing, paid random items |
| `references/open-cloud.md` | What API keys can and can't do, exact endpoints and scopes, key handling |
| `references/animation-rigs.md` | Procedural animation: what replicates, bone axes, stretching bones, add-ons on skinned meshes, Motor6D rigs, walk cycles |
| `references/characters-movement.md` | Custom characters and NPCs: colliders, traction, flight, server-driven moves, continuous-input remotes, NPC loops and stuck handling, fake players |
| `references/assets-visuals.md` | Safe imports, tinting and textured meshes, pivots, particles in daylight, auras, audio |
| `references/world-building.md` | Builder scripts, Terrain rock and grass, part water, prop colliders and placement, map audits, many pickups, sky and lighting |
| `references/economy.md` | Income-scaled rewards, sinks, pacing, exploit-proof product ladders |
| `references/ai-workflow.md` | Habits that keep AI development honest: verification, tooling traps, test tools, untrusted content |

When a game teaches a new lesson, tell the owner in one line so it can be added in the setup. Do not edit this copy.

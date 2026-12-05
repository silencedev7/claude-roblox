---
name: roblox-feature-done
description: "Use before reporting any Roblox game feature, system, menu, reward, quest, event, purchase or balance change as done, and when the owner says something is not showing, not working in their Studio, gives 0, shows the wrong number, or asks whether a change was actually made in the game."
---

# Roblox feature: done means the owner will not find it broken

Own skill (2026-12-01). On one shipped game the owner had to ask "make it actually work" about buttons, quests, passes, eggs, products and events, and found most logic bugs by joining with a friend or a fresh account. Each check below is one of those findings. Run them all, then report each as passed, failed or not checked.

## 1. It exists in the game, not only in a document

- Say in the first line of the report whether **the game changed** or only a plan, summary or table did. A balance or design discussion that ends in "yes do it" means change the code, the data tables and the document, and say all three were done.
- No silent stubs. A button that does nothing, a "coming soon" label, a product with id 0, a quest with no tracker: either build it or list it under **Not built** in the report. The owner should never discover one.
- When data is generated from a table or tool, check the count that reaches the game (40 planned, 40 in the shop), not only the tool's output.

## 2. Prove it in a play session, as a player

In a test place, in Play mode:

1. Do the thing the way a player does (walk there, press the button), not by calling the function.
2. Watch it happen: capture the screen. "The code is right" is not a check. A sign that was "added" was missing from the owner's screen for five messages.
3. Follow it end to end: the reward claimed appears where it is used; the item bought is equipped; the pass bought changes the number; the quest counts and can be claimed once.
4. Leave and rejoin: it is still there.

Then say what the owner must do to see it in their own window (stop and start Play; reconnect Rojo; which command previews it).

## 3. The owner's window is not a `rojo build`

Things that pass in a built test place and fail in the owner's live-synced Studio or the published game:

| Symptom the owner reports | Cause | Do |
| --- | --- | --- |
| Grey boxes instead of models | Rojo live sync re-creates `MeshPart`s without their mesh when an `.rbxm` is added or moved | Avoid moving mesh files; warn first; give the Insert-from-File fix, or repair at server start with `AssetService:CreateMeshPartAsync` |
| Script errors only for the owner | `Model.PrimaryPart` empty after live sync | Find parts by name; test with `PrimaryPart` cleared |
| Icons or images missing | Image not uploaded, or still in moderation, or a Decal id used where an Image id is needed | Check the asset type and that it loads (`ContentProvider`) |
| "Asset type does not match requested type" | An id of the wrong kind in a Sound, Animation or Image property | Check each new id's type before wiring it |
| Animations do not play after publishing | Animation owned by a different creator than the game | Upload under the game's owner (see `roblox-hero-moments`) |
| Works for me, not after publish | Feature assumed state made in Studio (a player already in the server, an attribute set by hand) | Handle players who joined before the script ran and after |
| Purchase prompt cannot be tested | A local test place is outside the universe | Test the granting step directly; say the prompt was not tested |

When something fails silently because an asset or model is missing, make the code warn in Output with what is missing and the fix.

## 4. Test the players the owner will test with

- **A brand-new save.** Nothing claimable that was not earned (a friend joined to find every reward ready). Defaults for every new field. The tutorial path works.
- **Zero income / empty inventory.** Any reward or price worked out from income needs a floor, or a new player gets $0.
- **A save from before this change.** Migrate or default it; say what happens to old values.
- **A second player in the server.** Per-player things (own shop, own sign, own ground circle, own sounds) are not seen or heard by others; shared things are. Plot assignment, spawn at own plot, cleanup on leave.
- **A reset** (`/reset`) clears everything the feature stores.
- **Limits and combos**: bought with cash then with Robux; maxed out; two boosts of one kind; an event and a boost together.

## 5. Numbers shown equal numbers given

- Every number on screen (a reward's cash, a fused item's income, a chance, a price) comes from the **same shared function** the server uses to grant it. Do not re-derive it in the UI. Wrong amounts in a reward list and in a guide were both a second copy of the maths.
- Odds screens are built from the roll tables and add to 100%; a tiny chance shows as "<0.0001%", never 0%.
- A value shown after it was granted (a claimed reward) shows what was granted then, not today's recalculation.
- Wording matches the rule exactly. "Pays like your best shark" was read as "always"; write what it does ("pays 2x the rarest shark of your furthest area").
- Whole numbers for things players count (XP per rep). Big numbers for things players brag about.
- A random event that is advertised must be felt: run 1,000+ rolls in a Lune test against the stated odds, and ask whether a player would see it within a normal event (a 25% chance was 15 dry throws in a row for the first player who tried).

## 6. Server authority

- Every remote: validate type, range, ownership and state (not on the bench, not mid-scene, not too soon after the last one). The client never sends an amount, a distance or a result.
- A purchase is given only after the player's save has loaded, and is saved before the receipt is marked done.
- Admin and preview commands work in Studio only unless the owner says otherwise.

## 7. Pacing changes

Before touching prices or XP, get from the owner: the audience's age, and the target minutes for the first few steps (zone 1 to 2, 2 to 3 ...). Change the one model that generates the tables, re-run it, and list every table that moved (prices, incomes, XP, rewards) so the owner does not have to ask "did the fish prices not need changing?". Rewards are re-checked against the new pace in the same change.

## Report shape

```
Game changed: yes (files) | no, plan only
Checked in play: <what was done as a player, which captures>
Fresh save / zero income / second player / old save: passed | failed | not checked
Not built: <stubs and placeholders, or "nothing">
To see it: <what the owner does in their window>
```

---
name: roblox-object-animations
description: Animate objects in a Roblox game - held items (a gun flip or twirl when aiming, a sword spin, a reload, an equip or inspect flourish), first-person viewmodels, and world objects (doors, chests and lids, levers, spinning or bobbing pickups, coins, eggs). Picks the route (keyed with the character in Blender through a Motor6D, or driven by code on the client), writes a spec in numbers, gets a video approved, then builds and wires it. Use for any request to make an object move, flip, spin, open, bob or twirl.
---

# Roblox object animations

Same three gates as `roblox-player-animations`: **spec** (approved) then **build** (video approved) then **ship**. Nothing goes in the game before the video is approved.

## Files

- `references/object-spec-template.md`: the spec every object animation follows.
- `templates/ObjectMotion.luau` + `ObjectMotion.test.luau`: client module for code-driven motion (keyframes on a joint or a model, spin, bob), with Lune tests. Copy into `src/client/` and `tests/`.

## 1. Pick the route

| What moves | Route | Why |
|---|---|---|
| A held item whose motion must match the hand or arm (a flip that is thrown and caught, a reload, a sword spin with a wrist turn, an inspect) | **A: keyed with the character** | The hand and the item come from one animation, so they never drift apart. |
| A held item that moves on its own while the arm stays still (a quick twirl in place, a wobble, a glow pulse) | **B: code** | Quick to make and tune; no Blender. |
| First person: the arms and gun the player sees in front of the camera | **C: viewmodel** | The character is hidden in first person; a separate rig is shown instead. |
| A world object (door, chest lid, lever, drawbridge, spinning pickup, bobbing egg) | **B: code** | Simple motion, often many copies. |

If unsure between A and B, ask with one line each on cost: A looks best and needs Blender; B is fast and good when the arm does not need to follow.

## 2. Spec (gate 1)

Copy `references/object-spec-template.md` into the game at `animations/specs/<name>.md` and fill every section. Same rules as the player spec:

- Every time in both forms (`0.25 s / f8`), at 30 fps.
- Rotation in degrees from the object's rest pose, position in studs, per key. A full flip is a rotation of 360 (or 720 for two turns).
- Easing named per key from the list in the template.
- Markers named for each moment game code needs (`Toss`, `Top`, `Catch`, `LidOpen`) and the sound, effect or logic each one triggers.
- Every guessed value marked `(assumed)` and asked about.

Read a reference clip the same way as `roblox-player-animations` section 1.2 (frames with ffmpeg, count frames). Use other games for motion and timing only.

Show the user a 3 to 5 line summary, the key table and the open questions. Wait for approval.

## 3. Build (gate 2)

### Route A: keyed with the character (Motor6D)

A tool is normally held by a weld called `RightGrip`, which an animation cannot move. To animate the item, it is held by a **Motor6D** instead, and the item becomes part of the rig.

1. **Rig the item in the game.** On equip, on the server (so every player sees it): destroy the `RightGrip` weld, then create a `Motor6D` named after the item (for example `GunGrip`) with `Part0` = the hand (`RightHand` on R15, `Right Arm` on R6), `Part1` = the item's root part, and `C0`/`C1` set to the hold pose in the spec. On unequip, destroy it. The animation finds the item by `Part1`'s name, so that name must match the name in the rig used in Blender and stay unique in the character.
2. **Rig the item in Blender.** In a test place, put the tool on the rig with the same Motor6D, then bring the rig into Blender with `animate-roblox-characters` (its Phase 0, through Cautioned's plugin). Check the item arrives as its own part on the hand. If it does not, stop and say so: do not swap to another method silently.
3. **Key it.** Follow `roblox-player-animations` gate 2 for the body, and key the item's joint from the spec's item track. Check the hand and item at every key: at a catch the item's grip must be back in the palm on the exact frame.
4. **Video.** Make the GIF as `animate-roblox-characters` Phase 7 does, plus a close-up of the item. Save to `animations/previews/<name>/`.

### Route B: code (ObjectMotion)

1. Copy `templates/ObjectMotion.luau` to `src/client/` and the test to `tests/`, if the game has none yet. Run `lune run tests/ObjectMotion.test.luau`.
2. Write the spec's keys as `ObjectMotion` keys (`t` in seconds, `rot` and `pos` per key, `ease`, markers).
3. Wire it:
   - **Held item:** `ObjectMotion.play(rightGrip, "C1", keys, opts)` on the weld or Motor6D that holds it. The last key returns to rest.
   - **World object with a hinge:** make the model's pivot the hinge, then `ObjectMotion.playModel(model, keys, opts)`. It stays at the last key.
   - **Pickups:** `ObjectMotion.spin(model, degreesPerSecond, { height = 0.5, period = 2 })`, started by a `CollectionService` tag on the client, so every copy spins without a script each.
4. **Who plays it.** The motion runs on each client, every frame with `dt`, so it is smooth. The server owns the state: it fires a `RemoteEvent` to all clients ("player X flipped their gun"), or sets an attribute (`Open = true`) that clients react to. Never tween these on the server: server tweens replicate in steps and look choppy, and a client-only change is seen by one player.
5. **Video.** Capture it in a test place with Studio `video_capture` and save it to `animations/previews/<name>/`.

### Route C: viewmodel (first person)

1. A viewmodel is a separate model of arms and the item, with an `AnimationController` and `Animator`, parented under the camera on the client and moved to the camera's CFrame every `RenderStepped`.
2. Its animations are made like route A, on the viewmodel rig instead of the character, and played on its own `Animator`.
3. The third-person character still plays its own version for other players to see.
4. This is the biggest of the three routes. Say so, and confirm the game is first person in `GAME.md` before starting.

## 4. Ship (after the video is approved)

- Route A and C: export and upload under the game's owner, and play with `roblox-animation-playback` (priority Action or higher, markers through `GetMarkerReachedSignal`).
- Route B: commit the module, the keys and the wiring.
- Play it in Studio Play mode the way a player triggers it, with 2 players (Clients and Servers test), and check: the second player sees it, it is smooth on a phone preset, markers fire on the right frame, and the item ends exactly back in place (no drift after 10 plays).
- Report: route, what changed in the game, the video path, and what was not checked.

## Never

- Never tween a moving object on the server.
- Never animate a held item by moving its `Handle` directly while it is welded: change the joint (`C0`/`C1`) or use a Motor6D.
- Never use `CFrame:Lerp` for a flip or spin: it takes the shortest path, so 360 degrees becomes no motion. `ObjectMotion` blends the angles per axis.
- Never copy another game's model or animation; use the reference for timing and feel only.

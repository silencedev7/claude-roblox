---
name: roblox-hero-moments
description: "Use when building a Roblox game's showpiece moments: a throw, swing or launch scene, a cutscene, a reveal of what was caught, hatched, fused or opened, a purchase celebration, a world event effect, or a custom character animation that must look like a named reference. Also when the owner says an animation or reveal is not right, not like the reference, or should be cooler for rarer results."
---

# Roblox hero moments: scenes, reveals and character animation

Own skill (2026-12-01), from one game where the throw animation took many attempts over two days, and the reveals were sent back to be made "a lot cooler". Load `roblox-vfx`, `game-feel` and `animate-roblox-characters` for the craft; this skill is the order of work that stops the rework.

## 1. Agree on what it is before building anything

A hero moment built from a one-line request is rebuilt. First get these, in this order:

1. **The reference.** "Like game X" means the owner has a clip in mind. Ask for the video link and timestamps, pull the frames (`yt-dlp` + `ffmpeg`), and store them in `references/animation/`. If frames cannot be pulled, ask the owner for a screen recording. Do not build from a guess of what the other game does.
2. **A beat sheet**, written back to the owner before any code: each beat with its start and length in seconds, what the character does, what the camera does, what is on screen, what sound plays, and what the player can press. Take mechanics and timing from the reference; all art, names and sounds are the game's own.
3. **The owner's yes** on the beat sheet. For a set of escalating shows (one per rarity), describe every one in two lines and get each approved or rejected.

Words that have a fixed meaning for this owner:

- **"A scene" / "like a cutscene"**: fade to black, then the player controls nothing. Camera is scripted, the character is placed and posed, other players are hidden, the whole HUD is hidden except what the scene needs, and a fade returns control at the end.
- **"A throwing stance"**: a real posed animation that holds, not the default idle with an arm raised.
- **"Cooler the rarer it is"**: a ladder, see section 4.

## 2. Character animation: the only route that worked

Do not key a hero animation by hand in Luau (CFrame tweens on Motor6Ds) or with rough in-Studio poses. Every attempt that way was rejected. What worked the first time it was tried:

1. **Spec in numbers**: total length, beat list with frames, and key poses per joint (pitch, yaw, roll) for each beat, taken from frame-by-frame study of the reference. If the owner can get such a breakdown from a video model, ask for it; otherwise write it from the pulled frames and have it approved.
2. **Blender with `animate-roblox-characters`** on an authentic R15 rig exported from Studio. Keep the rig `.blend` in `models/animations/` and reuse it for every later animation.
3. Joint angles from a spec rarely fit R15 limb lengths as given: place feet and hands by position (solve the legs from foot targets), keep the head looking down the lane.
4. **Review as frames** before export: render front and side at each key pose and a contact sheet of the whole motion. Fix twisted limbs and sliding feet there.
5. Export `.rbxanim`, convert to a `KeyframeSequence`, add the markers the game needs (for example `Release`; the exporter writes none), and play it on a rig in a test place with `KeyframeSequenceProvider:RegisterKeyframeSequence`. Capture video of it in the real scene with the real camera.
6. **Upload under whoever owns the game.** An animation owned by a user does not play in a game owned by a group, and the other way round. If the game will move to a group, upload under the group, and when ownership changes re-upload every animation and replace the ids. Ask the owner before any upload through their main Studio window.
7. If Blender or its MCP is not running, stop and say so. Never substitute a different method silently and present the result as the Blender one.

## 3. The scene itself: rules that were each a bug

- **The server decides, the client shows.** The client must not start playing a result the server may refuse. Either wait for the server's answer before the point of no return, or make the server's entry check tolerant of lag (a fast-moving player's server position trails the client's) and have the action open the scene on the server itself. Every attempt ends in a result: there is no silent empty outcome.
- **Re-entry**: finishing a scene while still standing in its trigger, or while holding the result, must open the next scene when it can, not swallow the crossing.
- **The scene undoes everything it changed** when it ends, however it ends (finish, skip, death, leaving): camera type, FOV, lighting, sky, water colour, hidden HUD, hidden players, music volume, walk speed, jump. Keep an undo list and run it in one place. Check with a rare result too, since those change the most.
- **Skipping**: a tap hurries the reveal; it never cuts the result.
- **Scene buttons** vanish once they can no longer do anything (a toggle that only matters before the throw hides at the throw).
- **Every device**: the prompt is "TAP" on touch, the real button picture on a controller (`roblox-controller-menus`), and the scene's side buttons each have a gamepad key.
- **True size and true odds**: a result shows at its real scale and with its real chance from the same table the server rolls, not the luck-multiplied figure.
- **Admin preview command** for every hero moment (`/catch golden huge`, `/egg`, `/buyfx 99`), Studio-only, so the owner can watch any outcome without grinding. Build it with the moment, and make clear in its reply that it gives nothing.

## 4. The rarity ladder

Plan the top of the ladder first, then scale down, so the common result is quick and the rarest is a show.

| Tier | Length | What it adds |
| --- | --- | --- |
| Common | under 2 s, no beat of its own | Pop, one sound |
| Uncommon | +0.5 s | Colour flash, ring, camera kick |
| Rare | +1 s | Beam of light, rays, confetti in the item's colours, fanfare |
| Very rare | +2 s | Tinted sky, fireworks, its own motif |
| Top 3 or so | A named show each, 6 to 10 s | A different idea per tier (not the same effect bigger): the world changes, the camera does something it never does elsewhere, a fake-out, its own catch animation and sounds |

- Each top tier gets a one-line concept the owner approves first ("day turns to night and a comet hits it").
- Keep it friendly for the audience: nothing that looks like a real crash, error or horror.
- The same reveal is reused wherever the same kind of result appears (catch, egg, fuse), so build it as a module that takes the result, not as part of one scene.
- Effects on the item itself (auras on rare models) follow the same ladder and must switch off far from the camera.

## 5. Sound for hero moments

- A sound picked by its name is a guess. Shortlist 3 to 5, measure length and loudness, and **let the owner listen and pick** before wiring one in. Say plainly when nobody has listened to a sound yet.
- Many Creator Store sounds start with silence: find the first loud sample and start from there (`TimePosition`), or the hit lands late.
- One sound per event. Selling ten things fast must not stack ten full-volume copies; vary pitch a little or cap the voices.
- State which music keeps playing: a mute button for background music does not mute a scene's own music unless the owner says so.
- Copyrighted themes cannot be used; make an original in the same spirit and say that is what it is.

## 6. Review before showing

Record the whole moment (`video_capture`), make a contact sheet, and check: anticipation before the payoff, the payoff frame is the brightest and loudest, nothing covers the result, the HUD and world are restored after. Do this for a common result and for the rarest. Report what was captured and what was not.

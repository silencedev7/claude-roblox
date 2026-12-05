---
name: roblox-animation-playback
description: Get Roblox character and NPC animations playing correctly in the game - loading through the Animator, priorities and blending, overriding the default walk/idle/jump, KeyframeMarker events wired to game code, preloading, respawn, ownership and permissions. Use when putting a finished animation into a game (gate 3 of roblox-player-animations), and when an animation does not play, plays in Studio but not in the live game, is overridden by walk or idle, snaps or pops in and out, plays twice, stops after respawn, or its events fire at the wrong time.
---

# Roblox animation playback

Making the animation is `roblox-player-animations`. This skill is about playing it in the game.

## Rules

1. **Load through the Animator.** `humanoid:FindFirstChildOfClass("Animator"):LoadAnimation(anim)`, or the Animator inside an `AnimationController` for rigs with no Humanoid. Never `Humanoid:LoadAnimation` (deprecated).
2. **Who plays it:**
   - The local player's own character: play it from a LocalScript. It replicates to other players.
   - NPCs and other non-player rigs: play from the server.
   - Never play the same animation from both sides.
3. **Load once per character, then reuse the track.** Calling `LoadAnimation` every time it plays leaks tracks. An Animator allows 256 loaded tracks, and the Output warns when it goes over.
4. **Reload after respawn.** The Animator is new on every spawn. Load tracks inside `CharacterAdded` and drop the old ones.
5. **Priority** comes from the spec (Section 0). Set it in the export, or set `track.Priority` before `Play`. Order from low to high: Core, Idle, Movement, Action, Action2, Action3, Action4. A higher priority wins on the joints it animates. If two tracks share a priority, they blend by weight.
6. **Fades.** `track:Play(fadeTime, weight, speed)` and `track:Stop(fadeTime)` use the spec's fade times. Default fade is 0.1 s. A fade of 0 makes the pose snap.
7. **Events through markers, never through timed waits.** Use `track:GetMarkerReachedSignal("Release"):Connect(...)` for each marker in the spec's Animation Events. `task.wait(0.77)` drifts when the speed changes, or when the frame rate drops.
8. **Server-side effects of an event.** On the client, the marker fires a RemoteEvent to the server. The server checks the action is allowed (cooldown, range, owns the item) before it gives the result. Never trust timing or values sent by the client.
9. **Preload** animations that must play right away (a throw on first click): `ContentProvider:PreloadAsync({animationInstance})` while the game loads. `track.Length` is 0 until it has loaded.
10. **One-shot cleanup.** Use `track.Stopped` or `track.Ended` to restore state (re-enable tool, reset walk speed). Do not use a timer.

## Replacing the default walk, run, idle and jump

The default `Animate` LocalScript in each character plays these. To replace them:

- **Simple and reliable:** on `CharacterAdded`, wait for `Animate`. Then set the `AnimationId` on the Animation objects inside it (for example `Animate.walk.WalkAnim`, `Animate.idle.Animation1`, `Animate.jump.JumpAnim`). Do this before the character first moves, or stop the playing tracks so they reload.
- **Full control:** put your own LocalScript named `Animate` in `StarterPlayer.StarterCharacterScripts`. It replaces the default. Only do this when the movement system needs it (custom states, sprint, swim).

Check `humanoid.RigType`. An R15 animation does not play on an R6 character, and an R6 animation does not play on R15.

## Ownership and permissions

An animation only plays in a game when one of these is true:

- It is owned by the same user or group that owns the game. This is the default route: upload to the group for a group game.
- It has been shared with the game in Creator Hub. Open the animation's page, then **Permissions**, then the **Experiences** tab. Grants to an experience cannot be taken back, so only share what you mean to.

If you are not sure who owns the game, ask the owner. Then record it in the game's summary file.

## Fixing problems

| Symptom | Check first |
|---|---|
| Does not play anywhere | Output for `Failed to load animation`. Check the id is right and has the `rbxassetid://` prefix. Check the rig type matches. Check an Animator exists. |
| Plays in Studio, not in the live game (or not for other players) | Ownership. The animation owner must match the game owner, or it must be shared with the experience. |
| Walk or idle overrides it | Priority is too low. It must be higher than the default animations on the same joints. Use Action or above for one-shots. |
| Only some body parts move | A higher-priority track animates the other joints. Or the animation has no keys on those joints. |
| Snaps or pops in and out | The fade time is 0. Or the first and last poses are far from the idle pose (fix it in the spec, not with a longer fade). |
| Plays twice, or stacks | `LoadAnimation` or `Play` runs again without the old track stopping. Guard with `track.IsPlaying`. Connect input handlers once. |
| Stops working after respawn | Tracks are loaded on the old character. Reload in `CharacterAdded`. |
| Event fires late or early | It uses a timed wait instead of a marker. Or the marker frame in the export does not match the spec. |
| Slides across the floor | The animation moves the root but the game does not move the HumanoidRootPart. Fix the root motion plan (Section 5 of the spec). |
| Jitters on other players' screens | It is played from both client and server, or loaded on the server for a player character. |

## Prove it

Before reporting, check each of these in Studio Play mode, triggered the way a player would. Capture video and save it to the game folder.

- It plays on the first try after joining (preload works).
- It blends from and back to idle and walk with no snap.
- Each marker's effect happens on the right frame. Step through the video to check.
- It still works after the character dies and respawns.
- With 2 players (Studio's Clients and Servers test), the second player sees it too.

Say in the report which of these were not checked.

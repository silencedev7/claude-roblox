---
name: roblox-player-animations
description: Plan and build Roblox R15/R6 character animations (throws, attacks, emotes, idles, walks, jumps, reactions). Writes a frame-by-frame spec in numbers first (beats, joint-angle tables, root motion, foot contacts, easing, events, build checklist), gets the user's approval, builds it in Blender through MCP exactly to the spec, shows a GIF, and only puts it in the game after the user approves. Use for any request to make, copy from a clip, or change a character animation.
---

# Roblox player animations

Three gates, in order. Never skip one.

1. **Spec**: write the animation as numbers. The user approves it.
2. **Build**: make it in Blender exactly to the spec. Show a GIF. The user approves it or asks for changes.
3. **Ship**: export, upload, put it in the game, prove it plays.

Nothing goes into the game before gate 2 is approved.

## Files

- `references/spec-template.md`: the template every spec follows. Fill every section. Write "None" when a section does not apply; do not delete it.
- `references/example-overhand-throw.md`: a spec that produced exactly the wanted animation on the first build. Match its level of detail as the minimum. Read it before writing a spec.

## Gate 1: Spec

### 1.1 Gather

Read the user's description. Find what is missing from this list:

- What the animation is, and what game moment it is for.
- Rig: R15, R6, or both. Default R15.
- Loop or one-shot. What plays before it and after it.
- Is there a held or thrown object?
- Is there a reference clip (gameplay video, recording of themselves, another animation)?
- Feel words: heavy, snappy, bouncy, lazy, cute.

Ask about the missing items in one round of questions, not one at a time. Always ask for a reference clip if none was given; say a clip makes the result much more accurate.

### 1.2 Read the reference clip (when there is one)

Claude cannot watch video. Turn it into frames and read those.

```
ffmpeg -i <clip> -vf "fps=30,scale=480:-1" <work>/frames/f%03d.png
ffmpeg -i <clip> -vf "fps=30,scale=240:-1,tile=6x5" <work>/sheet%02d.png
```

- Read the contact sheets first to find the beats. Then read single frames at each beat boundary and at each key pose.
- Count frames for every timing. Do not estimate timing from the feel of the motion.
- Check the clip is real time (1x), not slow motion. Note how you know in the Confidence section.
- Note camera cuts. Motion hidden by a cut is "Inferred", not seen.
- Use the clip for motion only. Do not copy another game's character, object or look.

### 1.3 Write the spec

Copy `references/spec-template.md` and fill it in. Save it to the game folder as `animations/specs/<animation-name>.md`.

Rules for the numbers:

- Every time is written in both forms: `2.30 s / f69`. 30 fps unless the spec says otherwise.
- Every angle is in degrees, relative to the standing rest pose, using the axis convention in the template.
- Every key pose has a full joint table: all 15 R15 joints (and all 6 R6 joints if R6 is needed). No "same as before" rows.
- Add a breakdown pose for any gap of more than 8 frames between key poses with big motion, and always for the fastest beat. Blender fills large gaps badly.
- Root motion is given as absolute position at each key frame, measured from the start position. Do not mix absolute and per-beat numbers.
- Every value not taken from the reference or the user is marked `(assumed)`. List each one in the Open Questions section.

### 1.4 Get approval

Show the user:

1. A 3 to 5 line plain summary of the motion.
2. The beat list table.
3. The open questions (every assumed value that changes how the motion reads).
4. The path to the full spec file.

Wait for approval. Apply every change to the spec file before building.

## Gate 2: Build in Blender

Blender must be open with its MCP connected. If it is not, stop and tell the user. Never fall back to keying the animation in Luau or in the Roblox Animation Editor.

1. Load the `animate-roblox-characters` skill. Follow its Phase 0 (rig setup and checks) and its core rules.
2. The approved spec replaces its Phase 1 and Phase 2. The spec approval counts as that skill's single confirmation. Do not ask again.
3. **Map the axes first.** Key Pose A only. Render front and side views. Check every joint moves the way the spec's axis convention says (pitch forward is forward, yaw left is left, roll right is right). Write the bone-axis mapping into the spec's Setup section. Then key the other poses.
4. **Blocking.** Key each pose from the spec tables at its exact frame. Set root position from the Root Motion table. After each pose, render front and side, and compare against the spec and the reference frame at the same frame number.
5. **Contacts.** Lock planted feet to the positions in the Feet and Contact table for the exact frame ranges. Run the contact audit in `animate-roblox-characters`.
6. **Splines.** Use the interpolation named per beat in Timing and Easing. Apply overlap offsets per joint chain exactly as listed (for example hips lead, arm +3f).
7. **Check the build checklist.** Go through every line of the spec's Build Checklist. Measure each value in Blender at its frame. Fix anything outside tolerance: 5° for angles, 0.1 studs for positions, 1 frame for timing.
8. **GIF.** Make the GIF with Phase 7 of `animate-roblox-characters`. Also render every view listed in the spec's Review Plan. Save the GIFs to the game folder at `animations/previews/<animation-name>/`.
9. **Show the user.** Give the GIF paths, the checklist result (every line passed, or which did not and why), and anything not checked.

**Changes.** Update the spec first, then rebuild only the beats that changed, then make a new GIF. Repeat until the user approves. Keep each version's GIF (`v1.gif`, `v2.gif`) so the user can compare.

## Gate 3: Ship (only after the user approves the GIF)

Load the `roblox-animation-playback` skill and follow its rules for steps 3 to 5.

1. Export with `animate-roblox-characters` (`.rbxanim` for Motor6D rigs, FBX for skinned rigs). Save the export and the final `.blend` to the game folder under `animations/`.
2. Upload under the owner of the game. A group game needs the animation uploaded to that group, or it will not play. Ask the user who owns the game if it is not recorded in the game's summary file.
3. Add the spec's Animation Events as named KeyframeMarkers (for example `Release`). Game code listens with `GetMarkerReachedSignal`, never with a timed wait.
4. Load it through the character's `Animator`, with the priority and fade times from the spec's Setup section.
5. Play it in Studio Play mode as a player would trigger it. Capture video. Check: it plays, it blends in and out cleanly, events fire on the right frame, and nothing else (walk, idle, tool) overrides it.
6. Report: what changed in the game, the asset id, the video path, and what was not checked.

## Never

- Never build before the spec is approved.
- Never put an animation in the game before the GIF is approved.
- Never present an animation made another way (Luau tweens, hand keys in Studio) as if it came from this process.
- Never use subagents for any step.

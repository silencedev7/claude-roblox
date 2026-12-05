# Animation spec: <animation name>

Fill every section. Write "None" when a section does not apply. Every time in both forms (`2.30 s / f69`). Mark every value not taken from the reference or the user as `(assumed)`.

See `example-overhand-throw.md` for the minimum level of detail.

---

### SECTION 0: SETUP

| Item | Value |
|---|---|
| Animation name | |
| Game moment | (what triggers it in the game) |
| Rig | R15 / R6 / both |
| Frame rate | 30 fps |
| Frame range | f0–f? |
| Loop | Yes / No |
| Priority | Idle / Movement / Action / Action2–4 / Core |
| Plays before it | (e.g. idle) |
| Plays after it | (e.g. idle) |
| Fade in / fade out | 0.10 s / 0.15 s |
| Root motion | In place / moves the character (see Section 5) |
| Reference | (clip path and time range, or "user description only") |

**Axis convention.** All angles are degrees from the standing rest pose, seen from the character's own point of view.

- **Pitch**: rotation about the character's left-right axis. + tips the part forward. For an arm or leg, + swings it forward and up. Exceptions: elbows flex at +, knees flex at −.
- **Yaw**: rotation about the up axis. + turns toward the character's left.
- **Roll**: rotation about the forward axis. + moves the far end of the part toward the character's right. So + lifts the right arm out from the body, and − lifts the left arm out.

**Blender axis mapping** (filled in during the build, after Pose A is checked):

| Joint group | Spec Pitch = | Spec Yaw = | Spec Roll = |
|---|---|---|---|
| Root / torso | | | |
| Arms | | | |
| Legs | | | |
| Head | | | |

---

### SECTION 1: OVERVIEW

- **Total length:**
- **Loops:**
- **Held pose:** (yes/no, length)
- **Hands:** (what each hand does)
- **Character of motion:** (2–3 sentences: weight, energy, how it starts, how it ends)

---

### SECTION 2: BEAT LIST

| Beat | Start (s / f) | End (s / f) | Length (s / f) | Motion summary |
|---|---|---|---|---|
| 1. | | | | |

---

### SECTION 3: KEY POSES FOR R15

One table per key pose and per breakdown pose. All 15 joints in every table.
Add a breakdown pose for the fastest beat and for any gap over 8 frames with big motion.

#### Pose A: <name> — <s / f>

| Joint | Pitch | Yaw | Roll |
|---|---|---|---|
| Root | | | |
| Waist | | | |
| Neck | | | |
| LeftShoulder | | | |
| LeftElbow | | | |
| LeftWrist | | | |
| RightShoulder | | | |
| RightElbow | | | |
| RightWrist | | | |
| LeftHip | | | |
| LeftKnee | | | |
| LeftAnkle | | | |
| RightHip | | | |
| RightKnee | | | |
| RightAnkle | | | |

**Silhouette read:** (one line: what the pose looks like from the front and from the side)

---

### SECTION 4: KEY POSES FOR R6

Write "None" if R6 is not needed. Limbs are one segment: angles give the shoulder-to-hand or hip-to-foot direction. Spine motion goes onto Root.

#### Pose A: <name> — <s / f>

| Joint | Pitch | Yaw | Roll |
|---|---|---|---|
| Root | | | |
| Neck | | | |
| Left Shoulder | | | |
| Right Shoulder | | | |
| Left Hip | | | |
| Right Hip | | | |

**R6 tradeoffs and compensation:**

- **Lost:** (what R6 cannot show)
- **Compensate:** (exact extra numbers that keep the read)

---

### SECTION 5: ROOT MOTION

Absolute position at each key frame, measured from the start position. Positive: forward, up, right.

| Frame (s / f) | Pose | Forward (studs) | Up (studs) | Right (studs) | Pitch | Yaw | Roll |
|---|---|---|---|---|---|---|---|
| 0.00 s / f0 | A | 0.00 | 0.00 | 0.00 | 0 | 0 | 0 |

- **Jump / spin / flip:** (none, or heights, airtime, rotation per frame)
- **End position:** (where the character ends, and whether the game must move the HumanoidRootPart to match)

---

### SECTION 6: TIMING AND EASING

| Beat | Easing | Blender interpolation | Overshoot / notes |
|---|---|---|---|
| | Ease in and out | Bezier, auto-clamped | |

Blender names to use: Constant (holds only), Bezier with auto-clamped handles, Bezier with hand-set handles (say how), Back (with overshoot amount), Elastic (with amplitude and period).

**Overlap offsets by joint chain** (frames after the lead part starts):

| Chain | Leads / follows | Offset |
|---|---|---|
| Hips | lead | 0f |
| UpperTorso | follows hips | |
| Arm (shoulder, elbow, wrist) | | |
| Head | | |

- **Holds:**
- **Fastest moment:** (frames, and how far the fastest part travels)

---

### SECTION 7: HELD OR THROWN OBJECT

Write "None" if there is no object.

If the object moves in the hand on its own (a flip, a twirl, a spin, a reload part), it needs a Motor6D instead of the grip weld and its own key track: write that track with `roblox-object-animations` (route A, its spec template sections 3 to 5) and link the file here.

- **Attachment:** (e.g. `RightGripAttachment`, offset in studs, orientation)
- **Hold and wind-up:**
- **Release time:** (s / f)
- **Hand position at release:** (studs forward, right, up from head centre)
- **Launch direction:** (degrees above horizontal, degrees left/right)
- **Spin after release:** (axis, degrees per second)
- **Who moves it after release:** (game code from the `Release` event; the animation does not)

---

### SECTION 8: FEET AND CONTACT

- **Stance width:** (studs, at each key pose)

| Foot / hand | Planted from (s / f) | Planted to (s / f) | Position while planted (fwd, right, studs) | Notes (pivot, heel lift) |
|---|---|---|---|---|

- **Slide tolerance:** a planted foot moves less than 0.05 studs.

---

### SECTION 9: HAND AND FOOT PATHS

Position of each moving end at every key and breakdown pose, from the start root position. Used to check the arcs.

| Pose (s / f) | Right hand (fwd, right, up) | Left hand | Right foot | Left foot |
|---|---|---|---|---|

- **Arc check:** (the shape each hand path should make, e.g. "right hand travels a smooth overhead arc, no straight-line segments")

---

### SECTION 10: SECONDARY MOTION AND FEEL

- **Anticipation:**
- **Squash and stretch:** (Roblox meshes do not squash; describe silhouette stretch and compression)
- **Overlapping motion:**
- **Head and eyes:**
- **Idle pulse / breathing:**
- **Top 3 details that sell the motion:**
  1.
  2.
  3.

---

### SECTION 11: ANIMATION EVENTS

Named KeyframeMarkers that game code listens to.

| Marker name | Frame (s / f) | What the game does |
|---|---|---|
| | | (spawn projectile, play sound, play VFX, camera shake, deal damage) |

---

### SECTION 12: CAMERA

Write "None" if the game camera is not changed by this animation.

| Beat | Position (back, right, up from character) | Look target | FOV | Movement / cuts |
|---|---|---|---|---|

---

### SECTION 13: CONFIDENCE AND OPEN QUESTIONS

| Element | Confidence (High / Medium / Low / Assumed) | Reason |
|---|---|---|

**Open questions for the user** (every Low or Assumed row that changes how the motion reads):

1.

---

### SECTION 14: REVIEW PLAN

- **GIF views:** front three-quarter (always), side, plus: (gameplay camera view / back view)
- **Frames to compare with the reference:** (list frame numbers, e.g. f60, f65, f69, f78)
- **What the user should look at:** (the 2–3 moments that matter most)

---

### SECTION 15: BUILD CHECKLIST FOR CLAUDE

Each line is one measurable check at one frame. Tolerance: 5° for angles, 0.1 studs for positions, 1 frame for timing.

1. **At <s / f>:**

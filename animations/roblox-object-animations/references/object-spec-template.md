# Object animation spec: <name>

Every time in both forms (`0.25 s / f8`, 30 fps). Rotation in degrees from the object's rest pose; position in studs. Mark every value not taken from the reference or the user `(assumed)`.

---

### SECTION 1: SETUP

| Item | Value |
|---|---|
| Name | |
| Object | (the gun, the chest lid, the coin) |
| Game moment | (what triggers it: aiming, equipping, opening, picking up) |
| Route | A: keyed with the character / B: code (ObjectMotion) / C: viewmodel |
| Rest pose | (where the object sits before and after, relative to the hand, hinge or ground) |
| Pivot | (the point it turns around: the grip, the hinge line, the centre) |
| Loop | Yes / No |
| Character animation it plays with | (for route A: the player spec it belongs to, or "None") |
| Who triggers it | (server event, attribute, client input) and who sees it (everyone / only this player) |
| Reference | (clip and time range, or "user description only") |

**Axes** (from the object's own point of view at rest): Pitch = tips forward (+) or back; Yaw = turns left (+) or right; Roll = tilts right (+) or left. A flip end over end is pitch; a spin like a top is yaw.

---

### SECTION 2: BEATS

| Beat | Start (s / f) | End (s / f) | What the object does |
|---|---|---|---|
| 1. | | | |

---

### SECTION 3: KEYS

One row per key. Easing is how the motion comes **into** that key.

| Key | Time (s / f) | Pitch | Yaw | Roll | X | Y (up) | Z | Easing in |
|---|---|---|---|---|---|---|---|---|
| Rest | 0.00 s / f0 | 0 | 0 | 0 | 0 | 0 | 0 | - |

Easing names: `linear`, `constant` (hold, then jump), `quadIn`, `quadOut`, `quadInOut`, `cubicIn`, `cubicOut`, `cubicInOut`, `sineInOut`, `expoIn` (snap out), `backOut` (overshoot about 10% and settle: a catch or a landing).

- **Fastest moment:** (frames, and how far it turns)
- **Full turns:** (how many, on which axis; 360 per turn)

---

### SECTION 4: THE HAND (route A only)

| Time (s / f) | Hand and arm pose | Contact |
|---|---|---|
| | (from the player spec, or describe) | (in the palm / released / caught) |

The item must be back in the palm on the exact catch frame.

---

### SECTION 5: MARKERS

| Marker | Time (s / f) | What the game does |
|---|---|---|
| | | (sound, effect, enable firing, open the loot UI) |

---

### SECTION 6: FEEL

- **Weight:** (light and snappy / heavy and slow)
- **Anticipation:** (a small dip or wind-up before the main move)
- **Overshoot and settle:**
- **Top 2 details that sell it:**
  1.
  2.

---

### SECTION 7: CONFIDENCE AND OPEN QUESTIONS

| Element | Confidence (High / Medium / Low / Assumed) | Reason |
|---|---|---|

**Open questions for the user:**

1.

---

### SECTION 8: CHECKLIST FOR CLAUDE

One measurable check per line. Tolerance: 5 degrees, 0.05 studs, 1 frame.

1. **At <s / f>:**
2. **At the end:** the object is exactly at rest (or at the open pose for a door), with no drift after 10 plays.

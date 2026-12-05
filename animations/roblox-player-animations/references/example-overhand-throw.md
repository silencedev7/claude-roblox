# Example spec: overhand throw

> This spec produced exactly the wanted animation on the first build. Use it as the minimum level of detail. It was written before the template, so it has no Section 0 (Setup), Hand and Foot Paths, Animation Events, Review Plan or breakdown poses, and its Root Motion table gives per-beat changes. New specs follow `spec-template.md` instead.

### SECTION 1: OVERVIEW

- **Total length:** 2.80 s (f0–f84) visible in clip (1.30 s / 39 frames for the active throw after the hold). Add 0.40 s (f84–f96) for a clean settle if exporting standalone.
    
- **Loops:** No (one-shot action; ready pose can loop independently).
    
- **Held ready pose:** Yes, 1.50 s (0.00 s–1.50 s, f0–f45).
    
- **Hands:** Right hand throws overhand. Left arm extends forward as a counterweight during wind-up, then whips backward behind the torso during release and follow-through.
    
- **Character of motion:** A heavy, full-body overhand heave. The character shifts from a static ready stance into a wide coiled lunge, explodes forward with strong torso twist and forward pitch, and finishes in a deep, committed follow-through before the camera cuts away.
    

---

### SECTION 2: BEAT LIST

|   |   |   |   |   |
|---|---|---|---|---|
|Beat|Start (s / f)|End (s / f)|Length (s / f)|Motion Summary|
|1. Ready Hold|0.00 s / f0|1.50 s / f45|1.50 s / 45f|Character stands still facing forward, holding object at right side.|
|2. Wind-Up|1.50 s / f45|2.00 s / f60|0.50 s / 15f|Left foot steps forward; torso twists right and leans back; right arm raises high behind head.|
|3. Acceleration|2.00 s / f60|2.27 s / f68|0.27 s / 8f|Torso whips forward and twists left; right arm drives rapidly overhand; left arm pulls back.|
|4. Release|2.27 s / f68|2.33 s / f70|0.07 s / 2f|Right arm reaches near-full overhead extension; object detaches forward and upward.|
|5. Follow-Through|2.33 s / f70|2.80 s / f84|0.47 s / 14f|Right arm arcs down across front toward left hip; torso pitches deeply forward; camera cuts at 2.80 s.|
|6. Settle (Inferred)|2.80 s / f84|3.20 s / f96|0.40 s / 12f|Not shown on camera; recover smoothly to neutral standing pose.|

---

### SECTION 3: KEY POSES FOR R15

Angles in degrees (Pitch, Yaw, Roll) relative to standing rest. Elbows flex +Pitch; knees flex -Pitch.

#### Pose A: Ready Hold — 0.00 s (f0) & 1.50 s (f45)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|0|0|0|
|Waist|+3|0|0|
|Neck|0|0|0|
|LeftShoulder|+5|0|-5|
|LeftElbow|+10|0|0|
|LeftWrist|0|0|0|
|RightShoulder|+20|0|+10|
|RightElbow|+25|0|0|
|RightWrist|0|0|0|
|LeftHip|0|+5|-4|
|LeftKnee|0|0|0|
|LeftAnkle|0|0|0|
|RightHip|0|-5|+4|
|RightKnee|0|0|0|
|RightAnkle|0|0|0|

#### Pose B: Wind-Up Extreme — 2.00 s (f60)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|-8|-35|+6|
|Waist|-12|-25|+8|
|Neck|+12|+50|-8|
|LeftShoulder|+75|+15|-20|
|LeftElbow|+25|0|0|
|LeftWrist|0|0|0|
|RightShoulder|-145|-15|+35|
|RightElbow|+65|0|0|
|RightWrist|-20|0|0|
|LeftHip|+35|+25|-8|
|LeftKnee|-25|0|0|
|LeftAnkle|-10|0|0|
|RightHip|-20|-10|+8|
|RightKnee|-15|0|0|
|RightAnkle|+15|0|0|

#### Pose C: Release — 2.30 s (f69)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|+18|+15|-4|
|Waist|+14|+20|-6|
|Neck|-24|-30|+6|
|LeftShoulder|-35|-10|-15|
|LeftElbow|+45|0|0|
|LeftWrist|0|0|0|
|RightShoulder|+135|+10|+15|
|RightElbow|+15|0|0|
|RightWrist|+15|0|0|
|LeftHip|+25|-10|-5|
|LeftKnee|-30|0|0|
|LeftAnkle|+5|0|0|
|RightHip|-35|-5|+6|
|RightKnee|-25|0|0|
|RightAnkle|+35|0|0|

#### Pose D: Follow-Through Extreme — 2.60 s (f78) & Cut 2.80 s (f84)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|+28|+25|-8|
|Waist|+22|+25|-8|
|Neck|-38|-42|+10|
|LeftShoulder|-75|-15|-25|
|LeftElbow|+30|0|0|
|LeftWrist|0|0|0|
|RightShoulder|+55|+40|-20|
|RightElbow|+40|0|0|
|RightWrist|+25|0|0|
|LeftHip|+35|-20|-5|
|LeftKnee|-45|0|0|
|LeftAnkle|+10|0|0|
|RightHip|-45|-10|+8|
|RightKnee|-40|0|0|
|RightAnkle|+40|0|0|

---

### SECTION 4: KEY POSES FOR R6

Single-segment limbs represent the direct vector from Shoulder-to-Hand or Hip-to-Foot. Spine pitch/yaw/roll is consolidated onto Root.

#### Pose A: Ready Hold — 0.00 s (f0) & 1.50 s (f45)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|+2|0|0|
|Neck|0|0|0|
|Left Shoulder|+10|0|-5|
|Right Shoulder|+32|0|+10|
|Left Hip|0|+5|-4|
|Right Hip|0|-5|+4|

#### Pose B: Wind-Up Extreme — 2.00 s (f60)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|-20|-60|+14|
|Neck|+15|+52|-10|
|Left Shoulder|+88|+15|-20|
|Right Shoulder|-170|-10|+30|
|Left Hip|+22|+25|-8|
|Right Hip|-28|-10|+8|

#### Pose C: Release — 2.30 s (f69)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|+32|+35|-10|
|Neck|-26|-32|+8|
|Left Shoulder|-15|-10|-18|
|Right Shoulder|+142|+12|+15|
|Left Hip|+10|-10|-5|
|Right Hip|-48|-5|+6|

#### Pose D: Follow-Through Extreme — 2.60 s (f78) & Cut 2.80 s (f84)

|   |   |   |   |
|---|---|---|---|
|Joint|Pitch|Yaw|Roll|
|Root|+50|+50|-16|
|Neck|-42|-45|+12|
|Left Shoulder|-60|-15|-28|
|Right Shoulder|+75|+45|-22|
|Left Hip|+12|-20|-5|
|Right Hip|-65|-10|+8|

**R6 Tradeoffs & Compensation:**

- **Lost:** Elbow cocking lag during wind-up, knee flexion during the front lunge, and lower/upper spine dissociation.
    
- **Compensate:** Drop Root height by an extra 0.25 studs during follow-through, exaggerate Root yaw swing by +10° on both ends, and push Right Shoulder arc wider (+10° roll) to keep the arm clear of the torso block.
    

---

### SECTION 5: ROOT MOTION

|   |   |   |   |   |
|---|---|---|---|---|
|Beat|Forward (studs)|Up/Down (studs)|Sideways (studs)|Rotation (Pitch, Yaw, Roll)|
|1. Ready Hold|0.00|0.00|0.00|(0°, 0°, 0°)|
|2. Wind-Up|-0.35|-0.20|+0.25 (right)|(-8°, -35°, +6°)|
|3. Acceleration|+0.95|+0.10|-0.35 (left)|(+26°, +50°, -10°)|
|4. Release|+0.20|-0.10|-0.10 (left)|(+4°, +5°, -2°)|
|5. Follow-Through|+0.30|-0.45|-0.15 (left)|(+6°, +5°, -2°)|

- **Jump / Spin / Flip:** None. Grounded throw with no airborne phase.
    
- **Start vs. End Position:** Ends ~1.10 studs forward, ~0.35 studs left, and ~0.65 studs lower than the starting standing position before the cut.
    

---

### SECTION 6: TIMING AND EASING

|   |   |   |
|---|---|---|
|Beat|Easing Curve|Notes / Overshoot|
|1. Ready Hold|Hold|1.50 s (45f) hold; minimal breathing pulse.|
|2. Wind-Up|Ease In and Out|Smooth build into coiled extreme; brief 0.03 s (1f) apex cushion at 2.00 s.|
|3. Acceleration|Strong Ease In (Exponential)|Snaps explosively out of wind-up.|
|4. Release|Constant High Speed|Peak velocity maintained across hand release.|
|5. Follow-Through|Strong Ease Out with Overshoot|Overshoots final follow-through pose by +8° torso pitch and +12° right shoulder pitch at 2.60 s (f78), settling back slightly over 0.20 s (6f).|

- **Holds:** Ready Hold (1.50 s / 45f).
    
- **Fastest Moment:** Mid-Acceleration through Release (2.13 s–2.33 s, 6 frames), where the right arm sweeps ~200° and torso yaws ~55°.
    

---

### SECTION 7: THE THROWN OBJECT

- **Hold & Wind-Up:** Gripped squarely in the right hand palm, centered ~0.4 studs past the wrist. Oriented upright relative to the hand; tilts backward with the forearm during wind-up.
    
- **Release Time:** 2.30 s (f69).
    
- **Hand Position at Release:** ~1.2 studs forward, ~0.9 studs right, and ~1.1 studs above head center.
    
- **Launch Trajectory:** +38° above horizontal, 0° left/right (straight down the throw corridor).
    
- **Post-Release Spin:** Spins forward end-over-end on its local pitch axis (+Pitch) at roughly 540°/s (1.5 rotations per second).
    

---

### SECTION 8: FEET AND CONTACT

- **Stance Width:** ~1.2 studs in Ready; widens to ~1.6 studs laterally and ~2.4 studs front-to-back during throw.
    
- **Front Foot (Left):** Planted 0.00 s–1.53 s; lifts 1.53 s (f46) to step forward ~1.4 studs; plants firmly at 1.87 s (f56) and remains planted with zero sliding through 2.80 s (pivots ~20° left on ball of foot during release).
    
- **Back Foot (Right):** Planted 0.00 s–2.20 s, pivoting right during wind-up (-30° yaw) to push off; heel lifts at 2.17 s (f65); toe lifts/drags slightly off ground (~0.3 studs high) during peak follow-through (2.47 s–2.80 s).
    

---

### SECTION 9: SECONDARY MOTION AND FEEL

- **Anticipation:** Full-body coil backward (-0.35 studs Root, -60° combined torso yaw) before snapping forward.
    
- **Squash & Stretch:** None on mesh; silhouette stretches vertically at release (+0.10 studs hip rise, full arm reach) and compresses into follow-through (-0.65 studs drop).
    
- **Overlapping Motion:** Hips lead rotation (2.00 s), followed by UpperTorso (+2f), RightUpperArm (+3f), and RightForearm/Hand (+4f).
    
- **Head & Eyes:** Locked straight forward down the throw lane throughout; counter-rotates against torso twist and pitch.
    
- **Idle Pulse:** Minimal ~0.03 stud vertical breathing cycle during Ready Hold.
    
- **Top 3 Details That Sell the Motion:**
    
    1. **Torso Whip Delay:** Driving hips forward 2–3 frames before the right arm snaps overhand.
        
    2. **Counter-Arm Snap:** Pulling the left arm hard behind the back as the right arm comes forward.
        
    3. **Deep Committed Follow-Through:** Dropping the Root 0.65 studs and sweeping the right hand all the way across to the left hip.
        

---

### SECTION 10: CAMERA

|   |   |   |   |   |
|---|---|---|---|---|
|Beat|Position (Back, Right, Up from Char)|Look Target|FOV|Movement / Cuts|
|1. Ready Hold|6.5, +0.5, +2.5 studs|Forward corridor past upper back|70°|Static; over-the-shoulder rear view.|
|2. Wind-Up – 5. Follow-Through|-7.0 (in front), -2.0 (char's left), +2.0 studs|Character torso|70°|Hard cut to front-left view at 1.50 s (f45); slight smooth dolly-out (~1.0 stud) during throw; subtle impact shake on release (2.30 s).|
|Post-Clip (2.80 s+)|Behind thrown object|Projectile flight path|75°|Hard cut at 2.80 s (f84) to chase camera behind object.|

---

### SECTION 11: CONFIDENCE

|   |   |   |
|---|---|---|
|Element|Confidence|Reason|
|Real-time Speed (1x vs 20x)|**High**|Normal speech audio and gameplay motion confirm 1x speed.|
|Ready Hold Pose & Duration|**High**|Unobstructed rear view for full 1.50 s.|
|Wind-Up & Release Angles|**Medium**|Fast transition (~8–10f) at 30 fps causes slight motion blur; camera cuts mid-transition at 1.50 s.|
|Follow-Through Pose|**High**|Clearly framed from front-left before the 2.80 s cut.|
|Wrist & Ankle Fine Angles|**Low**|Blocky character geometry and fast arc obscure subtle wrist/ankle flexion.|
|Settle Beat (2.80 s–3.20 s)|**Low**|Not visible; camera cuts to projectile immediately after follow-through.|

---

### SECTION 12: BUILD CHECKLIST FOR CLAUDE

1. **At 0.00 s–1.50 s (f0–f45):** Character holds neutral forward stance, right arm angled +20° forward holding object, feet ~1.2 studs apart.
    
2. **At 1.87 s (f56):** Left foot is planted ~1.4 studs forward of starting line; right foot remains planted behind.
    
3. **At 2.00 s (f60):** Torso is twisted -60° right and leaned -20° back; right hand is high behind the right shoulder/head; left arm extends +75° forward.
    
4. **At 2.17 s (f65):** Hips have already rotated past neutral toward the left while the right arm still lags behind the head (visible torque separation).
    
5. **At 2.30 s (f69):** Right arm is extended high forward (+135° pitch), right hand is ~1.2 studs ahead and ~1.1 studs above the head, and the object detaches at +38° elevation.
    
6. **At 2.30 s (f69):** Left arm has whipped behind the torso (-35° pitch R15 / -15° R6) as counterbalance.
    
7. **At 2.60 s (f78):** Peak follow-through shows torso pitched +50° forward and twisted +50° left, Root dropped -0.65 studs, right hand crossed in front of left hip, and right foot lifted slightly off the ground behind.
    
8. **Throughout 0.00 s–2.80 s:** Head stays aimed forward along the throw vector despite torso yaw/pitch, and the planted left foot never slides after 1.87 s.
    
9. **Timing Check:** The transition from Wind-Up peak (f60) to Release (f69) completes in 9 frames (0.30 s), with the fastest arc occurring across f64–f70.
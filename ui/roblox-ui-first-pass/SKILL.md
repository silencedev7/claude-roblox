---
name: roblox-ui-first-pass
description: "Use when making or changing anything a player sees on screen in a Roblox game: a HUD stat or button, a menu, a card, an icon, a banner, a floating world label, a spinning 3D picture in a menu. Also when the owner says it looks small, plain, not cool, cut off, hidden behind something, glitchy, low fps or not smooth."
---

# Roblox UI: right on the first pass

Own skill (2026-12-01). Every line is a correction the owner had to make on a shipped game, turned into what to do first. `roblox-ui`, `roblox-ui` and `game-ui-ux` hold the engine facts and layout rules; load them too.

## 1. Before building: references, then choices

1. Open `references/ui/INDEX.md` and the matching files in its subfolder for this element (`hud/`, `menus/`, `shop/`, `rewards-popups/`, `buttons-icons/`, `loading-title/`, `mobile-layouts/`), plus `references/own-art/ui/`, `style/` and `bad/`. No reference for this element: ask the owner for one before building.
2. For a **new** HUD element, menu, icon, button style or card: render 5 or 6 clearly different mock-ups as one image, show it, and let the owner pick. Build only the pick. Mock-ups cost minutes; a rebuilt menu costs a session, and a whole shop redesign built without this step was reverted the same day.
3. A change to something that exists (move, resize, recolour, rename): no mock-ups, just do it.

## 2. What "cool" means here (the first build already has all of it)

The owner's corrections were never "add a feature". They were the same five things each time:

- **Size**: readable on a phone at arm's length and not lost on a PC. Match the reference's size as a share of the screen; measure, do not guess.
- **Outline**: thick dark outlines on icons, text and panels. **No letter or digit may show the background through its hole** (a, o, d, p, e, g, q, 0, 4, 6, 8, 9, A, B, D, O, P, Q, R, @): section 3a says how, every time text has an outline.
- **Depth**: gradient, a shine or a darker base to sink onto. Never a flat single-colour button, never a white or plain tinted panel.
- **Idle life**: the thing that should be pressed breathes, shines or wiggles; a button with a notification shakes every few seconds.
- **Press and result**: hover grows, press bounces, and the result has a sound and a visible change. A purchase or claim button is the most dressed thing on the panel.

No sparkle or little-star glyphs unless the game's style guide asks for them. Use the game's own textures and palette.

## 3. Fit: measure on three screens before reporting

Capture a phone (smallest preset, touch controls on), a PC and a console preset with the Device Simulator. For each new or moved element check:

| Check | Why it was missed |
| --- | --- |
| At its **largest animated size** it is still inside the screen | A card that grows while live ran off the corner; chips ran off the right edge |
| It does not overlap any element that can show **at the same time**, in every state | An event card sat behind another button on phones only; a scene toggle covered the offer button |
| HUD sits near the edges on phones: `ScreenInsets = None` plus a margin of half the device safe area + 8 px (`Edge.luau` in `roblox-controller-menus/templates`) | Default safe insets leave the HUD floating toward the middle |
| Text in a scene sits clear of the character and of the top bar | Luck text sat too low on phones |
| Size on PC and on phone both match the reference | Sizes went up 30%, then down 20%, over three requests |

State in the report which presets were captured.

**Run the layout audit on each preset as well.** Every test place holds `ReplicatedStorage.LayoutCheck` (`tools/LayoutCheck.luau`, added by `tools/rebuild.ps1`; it is never in the game itself). In Play, on the Client datamodel, with everything showing that can show at the same time:

```lua
return require(game.ReplicatedStorage.LayoutCheck).run("hud")
```

It lists, each with its rectangle: text under 11 px, text that does not fit, buttons under 44 px, anything off screen, text or buttons under the thumbstick, the jump button, the player list or Roblox's top-bar buttons, and overlapping text and blocks. `run(label, "GuiName")` audits one ScreenGui. `sweep({ window, ... })` audits the HUD, then shows each window (a `GuiObject` or `ScreenGui`) in turn and audits it; `summary(report)` counts the flags of each kind.

- Fix every flag, or name it in the report with the reason it stands (44 px is a touch rule, so a smaller button may stand on a PC or console preset; a panel parked off screen on purpose).
- It reads sizes at the moment it runs: run it while an element is at its largest animated size.
- It measures and does not judge looks. The captures are still needed.

## 3a. Letter holes: closed on every label, proved by a script

An owner found the background showing through the middle of the "o", "a", "d" and "p" in shop card names, after three rounds of outline changes (2026-12-04). Then the first fix (a dark plate behind each word) showed as dark blocks under a "T" bar, at an "L" foot and inside a "w" once the outline was thin, and the owner called the outline "bugged". What was measured in Studio:

- **A `UIStroke` on text never fully fills a big letter hole.** A dot of the background stays in the middle of "o", "e", "8", "Q" at any thickness, and it gets worse as the stroke gets thicker. A thicker outline is not the fix, and the thin outline owners ask for leaves open holes too.
- **A plate across the word is not the fix either.** With a thin outline (about 0.09 of the text size) it shows in every open corner: under a T's bar, at an L's foot, between the strokes of a w. Never put anything dark under text except inside a closed hole.
- **The fix: one small dark shape inside each hole, under the text.** A `Frame` in the outline colour with `UICorner` 0.5, in a holder made just before the label with the same `ZIndex`, so it draws under the letters. Place it from a per-character table of holes: centre x from the character's start, centre y from the line top, half width, half height, all as a share of the text size. Find each character's start from `TextService:GetTextBoundsAsync` of the text up to it, **measured at size 100 and scaled down**: widths come back in whole points, and at size 22 that rounding put a shape 2 px off its hole. Rebuild the shapes whenever the text changes, in the shared text helper every outlined label uses.
- **Measure the table, never guess it.** Render every character at size 100 under a `UIScale` of 3, white on magenta, left and top aligned, capture, and flood-fill the enclosed regions of each character (`scripts/measure_holes.py`). Use the shapes at full measured size, at least 3 points (a smaller frame barely draws and left dots in the 6 and 8).
- **Then check the real sizes the menu uses, with the outline on.** Some holes only exist at small sizes: in Fredoka One the outline closes the C's mouth into a pocket at 22 and under but not at 34, so that entry carries a largest size. Some pockets sit between two characters whose outlines touch ("$3", "$7", "73" in prices at 22): give those a pair table, measured from the real menu, because a grid of pairs renders them at other sub-pixel positions and finds different pockets.

**Prove it with the script, not by eye at screen size** (the dots are 3 to 10 px):

```
python .claude/skills/roblox-ui-first-pass/scripts/text_holes.py capture.png --box x0,y0,x1,y1 [--box ...] --ink 121826 --fill FFFFFF --tol 20 --mark marked.png
```

- One `--box` per outlined label, with a little background inside the box on every side. Read the boxes from the labels' `AbsolutePosition` and `AbsoluteSize` (add the `GuiService` inset unless the ScreenGui ignores it; scale by capture width over viewport width when the capture is smaller than the viewport).
- It exits 1 and lists every hole when any background is boxed in by text. On a JPEG keep `--tol 20` and `--min 3`; lower tolerances report JPEG noise.
- Check **every** instance: scroll a list through all its items and run it on each capture, not only the first screen. Also zoom 4x on one capture of each kind of label and look for dark shapes showing outside the letters: report both.
- Run it on every capture of a menu, button, HUD label or popup with outlined text before reporting, and say the result in the report.

## 4. Smooth, or it reads as broken

"5 fps", "glitchy" and "shaky" all had the same few causes:

- **Per-frame motion runs on the client in `RunService.RenderStepped` (or `PreRender`) using `dt`.** Never in a `task.wait()` loop, never from the server, never by setting a property on a timer. This covers bobbing labels, swimming or wandering models, spinning pictures.
- **Wandering creatures**: limit turn rate, ease speed, pick a new target before reaching the old one, and never flip heading in one frame. Keep the centre inside bounds, not the whole model.
- **Many spinning 3D pictures**: one `ViewportFrame` per area with every model placed over its tile, not one per tile; remove models scrolled out of sight. One viewport per tile measured about 5 redraws a second; one per area measured 22 of 25.
- **`TextScaled` on text that changes every frame** flickers: fixed `TextSize`.
- **Models that pop in late**: `ContentProvider:PreloadAsync` the meshes and textures at join, and clone from `ReplicatedStorage` instead of loading on demand.
- **BillboardGui text** sized in offset balloons with distance: scale + `TextScaled`.
- **Flicker on walls and floors** is two faces in the same plane: inset one by 0.05 studs or stop one part where the other starts.

Check motion as video (`video_capture`, then an ffmpeg contact sheet), not a still.

## 5. Menu behaviour the owner expects without asking

- One menu open at a time: opening one closes the last (`Menus.luau`).
- A walk-in menu (circle on the ground) closes on walking out and has a close button.
- A list opens at the item that matters now (the equipped one, the first claimable one), not at the top or at the next thing to buy.
- A sub-list stays open after a pick when the player may pick again; it has its own X.
- Show exact amounts ("$37.1K"), never a formula ("30 min of income"). Name the actual thing ("Flip-Flop Shark"), never its odds bucket ("a 15% shark").
- Things only the owner of a plot should see (their shop, their signs, their ground circle) are built client-side for that player only.
- Notification dots carry a count.

## 6. Banners and popups have a budget

- One top banner slot, queued. Routine events (a reward became ready, one quest done) get a red dot, not a banner. Banners are for rare things.
- Nothing may cover the tutorial's instruction while the tutorial runs: suppress other banners until it ends.
- When Roblox has its own prompt for it (invite, favourite, group join, notifications), open that prompt directly instead of building a banner or menu that leads to it.
- A sound belongs to the result (purchase given), not to the tap that asked for it.

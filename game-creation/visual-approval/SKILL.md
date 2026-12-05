---
name: visual-approval
description: The owner approves every visual design before it goes into the game - UI (menus, HUD, buttons, popups, icons), map surfaces and pieces, object and character models, effects, animations and store graphics. Makes concept options as one labelled sheet (or video for motion), waits for the owner's pick, and logs it in plan/approvals.md. Approved sets let Claude make more of the same kind without asking each time. Use before any visual work, and whenever something visible would change.
---

# Visual approval

**Nothing visual is final without the owner's approval** (owner, 2026-12-01; changed 2026-12-02). Where a design waits for that approval depends on how the owner judges it:

- **Viewed in Studio** (map areas and surfaces, props and models placed in the world, effects, anything the owner walks around in Play): build it straight into the game's files (`map/`, `src/`, `assets/`), so it shows in the owner's own Studio through Rojo, and uploads it needs (textures, meshes) may be made. Log it in `plan/approvals.md` as `PENDING` until the owner answers; if they turn it down, change it or take it out of the game.
- **Judged as an image** (icons, UI, cards, store graphics): make it as image files in `concepts/` only. Nothing goes into the game's files or is uploaded until the owner approves it.
- Animations keep their own two gates (`roblox-player-animations`, `roblox-object-animations`).

## 1. Is approval needed?

| Change | Approval |
|---|---|
| Something new that players see (a menu, button, HUD element, icon, model, map area or surface, effect, animation, store graphic) | **Concepts**: 3 to 6 options on one sheet |
| A change to something that exists that players would notice (colour, size, layout, shape, material, timing) | **Before and after**: one image or clip with both, side by side |
| More items inside an **approved set** (section 4) | **None first**: an overview sheet afterwards |
| A fix with no visible difference (logic, performance, a bug that does not change the look) | None. Say so in the report. |

When unsure, ask for approval; it costs one message.

## 2. Make concepts

Concepts are quick and rough enough to judge the look, not finished work. Each option differs in one clear way (shape, colour, style, layout); say the difference under its letter.

| What | How to make the options |
|---|---|
| UI (menu, HUD, button, popup) | Build each option in a test place (`roblox-ui-first-pass` for the look, with real text and sizes), capture each on a phone preset. A new menu also gets one PC capture of the picked option before building. |
| Icons and store graphics | Gemini prompts (`thumbnail-prompter`, `roblox-image-sizes`); the owner's generated images are the options. |
| Map look and pieces | The map kit mock-up corner (`roblox-map-art`), or 3 kit variants of the same corner, captured at player height. |
| Models (props, animals, characters) | Quick blockouts in Blender in the game's style (`art-styles`), each rendered from the same three-quarter view with `look`, next to a 5-stud character for scale. |
| Effects | 2 or 3 variants played in a test place, captured as short videos (`roblox-vfx`). |
| Animations | The spec, then the GIF (`roblox-player-animations`, `roblox-object-animations`): those skills already have both gates. |

Then put the options on one sheet:

```
python .claude/skills/visual-approval/scripts/concept_sheet.py concepts/<date>-<name>/sheet.png A.png B.png C.png --title "<what it is>"
```

Add `--small 150` for a game icon (how it looks in a grid) and `--circle` for game pass, product and badge icons. Save every option and the sheet in `concepts/<date>-<name>/`. For motion, save the clips there and list them with their letters.

## 3. Ask, wait, log

1. Show the sheet path (or clips), one line per option, and your recommendation. Ask the owner to pick a letter, mix (for example "B's shape with C's colours"), or ask for new options.
2. **Wait.** For image work, do not build the real thing, write it into the game files or upload it before the answer. Studio work is already in the game, logged as `PENDING`; change the entry when the owner answers.
3. Log the decision in `plan/approvals.md` (newest first):

```
## 2026-12-01: Shop button
- Picked: B, with C's yellow
- Sheet: concepts/2026-12-01-shop-button/sheet.png
- Notes: rounded, thick dark outline, bounce on press
```

4. Build the picked option for real, then show the final capture next to the picked concept. If it drifted from the concept, fix it or ask.
5. In the report, name the approvals.md entry the work follows. Work with no entry is not done.

## 4. Approved sets: more of the same without asking

When the owner has approved a run of items of one kind and likes them (for example 15 animal models, 10 kit pieces, 8 pass icons), offer to make it a set. The owner can also say so first ("approve these as a set", "make more like these").

Log a set in `plan/approvals.md`:

```
## 2026-12-01: SET Farm and forest animals
- Approved examples: concepts/2026-12-01-animals/ (cow, pig, fox, owl, ... 15 models)
- Covers: farm and forest animals, common to rare, in this style
- Does not cover: bosses, mythical creatures, anything over 2x a cow's size, a new art style
- Recipe: low-poly cartoon, flat colours from the GAME.md palette, 2-stud-wide head, thick black outline,
  300 to 800 triangles, idle bob, eyes as two dark ovals
```

Inside a set:

- Make the new items with the recipe, without asking first.
- Check every one against the approved examples: render it next to 3 of them, same view and scale. Anything that does not match the recipe is fixed before it goes in.
- Afterwards, show **one overview sheet** of the new batch, next to a few approved examples. The owner can veto any; vetoed items are taken out and fixed.
- Add each new item to the set's entry in `plan/approvals.md` as it goes in.

Outside a set: anything the "Does not cover" line names, anything the "Covers" line does not clearly include, or a change to the recipe itself, goes back to section 2. The owner can widen or close a set at any time; change its entry when they do.

## Never

- Never put an unapproved image design (icon, UI, card, store graphic) into the game files or upload it, even as "temporary". Studio-viewed work goes in logged as `PENDING`, and comes out or changes if the owner turns it down.
- Never pick for the owner. Recommend one, and let them choose.
- Never present a concept from another method than the one named (for example a code-drawn sketch instead of a Blender render) as if it were the real look.

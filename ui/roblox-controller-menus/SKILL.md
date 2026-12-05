---
name: roblox-controller-menus
description: "Use when building or changing any Roblox menu, HUD button, popup, prompt or cutscene input in a game that console players will play, and when a controller playtest finds problems: can't scroll, can't reach the X or the tabs, stuck after the Select button, A also jumps or throws, wrong or plain-text button hint, focus ring hard to see, virtual cursor circle on screen."
---

# Roblox controller menus

Own skill (2026-12-01), written from four rounds of console playtests on one game where every fix was found by the owner on a real controller. Controller support added after the menus exist costs about four fix rounds. Build it into the first menu.

`roblox-ui` and `roblox-input` hold the engine facts. This skill holds what to build and how to prove it.

## Start here: install the kit before the first menu

`templates/` is working code from a shipped game. Copy it into the game's client folder (`.claude/skills/roblox-controller-menus/templates/`) and adapt, do not rewrite:

| File | What it gives |
| --- | --- |
| `GamepadNav.client.luau` | Focus ring, D-pad entry to the HUD, own D-pad routing in every menu, right-stick scrolling, scroll-into-view, Select-button handling, no jump while a menu has focus, refocus when the focused button disappears. Set the 3 HUD names at the top |
| `PadNav.luau` + `PadNav.test.luau` | `pick`: where the D-pad goes (row or column first). `card`: makes a card with nothing to press focusable |
| `Glyph.luau` | Button pictures that look like the real ones (Xbox colours, PlayStation symbols), shown only on a gamepad, swapped live |
| `Menus.luau` | One menu open at a time; every menu registers its close function. It plays a menu-open sound through a `Shared.Sfx` module: point that at the game's own sound helper or remove those lines |
| `Edge.luau` | HUD margins from the device's safe area (phones) |

Also set `StarterGui.VirtualCursorMode = Disabled` in the place. The virtual cursor is the black circle players report, and it makes every button feel glitchy.

## The contract every menu and popup follows

1. The panel has `SelectionGroup = true`. A small popup opened from the HUD (a picker next to a stat) is a menu of its own with its own `SelectionGroup`, or the D-pad walks out of it.
2. On open on a gamepad: `GuiService.SelectedObject` = the most useful button (the first claimable reward, the equipped item), never the X.
3. `B` (circle) closes it: `ContextActionService:BindAction(..., Enum.KeyCode.ButtonB)` on open, unbind on close. Every menu, every popup, every shop opened by walking into a circle.
4. On close: clear `SelectedObject` if it is inside the panel.
5. After a press that removes or hides the focused button (claim, sell, buy), move focus to the next item of the same kind, not to the tabs.
6. `ScrollingFrame.Selectable = false`. A focused list rings the whole list and traps the D-pad.
7. Cards that have no button (an event row, a claimed reward) get `PadNav.card(frame)`, so the D-pad can walk and scroll the whole page.
8. D-pad order: along the row or column first. From the left-most item, left goes to the categories. From the right-most, right goes to the X. Never from a card straight up to the X.

## Gameplay input on a controller

- **A must never do two things.** While `GuiService.SelectedObject ~= nil`, A belongs to the UI: the throw, the jump and every "press to act" handler return early. In a cutscene with on-screen buttons, give each button its own gamepad key (D-pad up/down, X, Y) with its picture on the button, so nobody has to focus it.
- **Every on-screen button has a gamepad way to press it**, and shows it with `Glyph.attach`: STOP on a workout, a timed bonus button, a toggle in a scene.
- **Anything clicked in the world** (a tank, a sign) needs a `ProximityPrompt` or a look-at prompt for gamepad. A `ClickDetector` or a tap on a part has no controller path.
- **Hints are pictures, never text.** "PRESS X" in plain text is wrong on one of the two consoles. Use `Glyph.attach` for A/B/X/Y and `UserInputService:GetImageForKeyCode` for the rest; refresh on `PreferredInput` change.
- **The Select button** ("toggle menu navigation" in Roblox settings) cannot be removed. Set `GuiService.AutoSelectGuiEnabled = false` and handle it as the template does, or players get stuck with focus on something invisible and reset their character.
- Focus ring: thick, two colours that are not in the game's palette, with a white inner line. A yellow ring vanishes on yellow buttons.

## UI code that only breaks on console

- `TextScaled` on a number that changes every frame redraws at a new size each frame: translucent, flickering text on a TV. Give animated numbers a fixed `TextSize`.
- A hotbar or list rebuilt whenever an unrelated thing changes (a stat moved, a card resized) flickers. Rebuild only when its own data changes.
- One reused floating label per stat. A new label per tick stacks up when frames are slow.

## Proof before reporting (every menu, every time)

Run the game with the Controller Emulator (Xbox, then PlayStation) and use only the gamepad. For each menu, popup and scene, check and report each line:

| Check | Pass means |
| --- | --- |
| Open | Focus lands on a useful button |
| Walk | D-pad reaches every button, every tab or category, and the X, and gets back |
| Scroll | Right stick scrolls the main list; D-pad walking scrolls the page with it |
| Press | A does the button's job and nothing else: no jump, no throw |
| After press | Focus is on the next item |
| Close | B closes; A jumps again afterwards |
| Select button | Pressed with the menu open, and with nothing open: never stuck |
| Hints | Right picture on Xbox and on PlayStation; hidden on mouse and touch |

**A change to shared navigation code re-runs this table on every menu, not only the one being fixed.** In the source game, one navigation fix cut the right stick, the categories and the X off in every menu, and the owner found it.

The emulator does not show TV overscan or how small the ring looks from a sofa. Say so in the report and ask for a real-controller test of what changed.

---
name: game-references
description: Add, sort and use a Roblox game's references - images, clips and written descriptions of what the owner wants - in the game's references/ folder (own-art, style, gameplay, ui, vfx, animation, models, maps, sound, store, marketing, bad). Sorts files dropped in references/_inbox, renames them, saves key frames of clips, writes description references from what the owner says, and keeps each folder's INDEX.md with Take and Ignore notes. Use when the owner gives references, says "add this to references", describes a look or feel they want, or a task needs references.
---

# Game references

Every game has `references/` with a top `INDEX.md` (a map of the folders) and one `INDEX.md` per top folder. The layout and entry format are in those files; read the top `INDEX.md` first.

## Adding image references

The owner can give images three ways:

- **Drop them in `references/_inbox/`** (best for many at once).
- **Give file paths** or a folder.
- **Paste them into the chat**: Claude can see a pasted image but cannot save it as a file. Ask the owner to drop it in `_inbox/` instead.

For each image:

1. **Look at it** (open the file). Describe it in one line.
2. **Check it is allowed:** other games must be real gameplay (screenshots, clip frames), not thumbnails or promo art, except in `store/` and `marketing/`, which are for exactly that. The owner's own sketches and art go in `own-art/`. If it is promo art for a gameplay folder, say so and ask whether to keep it in `store/` instead.
3. **Pick the folder and subfolder** (for example `ui/shop/`, `maps/surfaces-materials/`). One image, one place; if it fits two, pick the main one and mention it in the other folder's index.
4. **Rename** to `<source>-<what>.<ext>`, lowercase with dashes (`pet-sim-99-shop-tabs.png`, `mine-cow-sketch-v2.png`). Keep the original extension.
5. **Shrink** anything wider than 1920 px to 1920 wide, so git stays small. Never upscale.
6. **Skip duplicates:** if the same file (same content) is already in `references/`, say so and do not add it twice.
7. **Write the index line** under the subfolder's heading in that folder's `INDEX.md`:
   `- \`ui/shop/pet-sim-99-shop-tabs.png\`: shop with tabs on the left. Take: chunky tabs, big prices. Ignore: their pets and colours. Source: Pet Simulator 99, gameplay screenshot.`

When all are sorted, show the owner one list: file, where it went, and the Take and Ignore lines you wrote. Ask them to confirm or correct the Take and Ignore in one reply, and update the lines. Then commit: `Add references: <short list>`.

## Adding clips

Clips stay out of git (`.gitignore` ignores video files in `references/`). Their key frames are what other skills use.

1. Move the clip into the subfolder it belongs to, renamed like an image (`fish-game-cast-throw.mp4`). From a link, download it with `yt-dlp` into the same place.
2. Make a contact sheet to find the moments: `ffmpeg -i clip.mp4 -vf "fps=2,scale=320:-1,tile=6x4" sheet.png`. Look at it.
3. Save 2 or 3 key frames as stills next to the clip, named with the time: `fish-game-cast-throw-0m12s.png` (`ffmpeg -ss 12 -i clip.mp4 -frames:v 1 out.png`).
4. Index each still, with `Clip: <file or link>, 0:10-0:15` at the end of the line. Delete the contact sheet.
5. Tell the owner the clip itself is not backed up by git, so they should keep their own copy if it matters.

## Adding description references (no image)

When the owner describes what they want ("the shop should feel like a candy store, big round buttons, nothing dark"):

1. Pick the folder and subfolder, as for an image.
2. Write it in their words, under that subfolder's heading:
   `- desc: shop should feel like a candy store; big round buttons. Take: soft pastel colours, rounded everything. Ignore: anything dark or sharp. (owner, 2026-12-01)`
3. Read the line back to the owner in one sentence and fix anything they correct.
4. Suggest one or two real games or screenshots that would make it stronger, and ask whether they want to add any. Do not download images yourself.
5. A description that changes the game's overall look (palette, mood, art style) also goes in the Style section of `GAME.md`.

## Sound references

Sounds are usually links or Roblox asset ids. List them in `sound/INDEX.md` under the right heading, with what it is and what to take from it. Audio files the owner provides go in the subfolder and are indexed like images.

## Using references in a task

1. Open only the `INDEX.md` of the folders the task needs, plus `style/INDEX.md` and `bad/INDEX.md`. The skill router names the folders and subfolders.
2. Read only the lines under the matching subfolder headings, and open only the 2 or 3 files that match best.
3. Follow their Take and Ignore notes, and say which references you used in the report.
4. If a visual task has no reference at all, ask the owner for one (a screenshot or a description) before starting.

## Sorting older games

A game made before this layout may have files in the old flat folders (`references/ui/`, `references/thumbnails/`, and so on) and one big `INDEX.md`. When working in one, offer once to move each file into its subfolder and split the index into the folder indexes, keeping every Take and Ignore line. Move with `git mv` so history follows the file.

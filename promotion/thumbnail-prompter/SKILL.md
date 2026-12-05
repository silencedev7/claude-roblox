---
name: thumbnail-prompter
description: Write prompts for ChatGPT to make a Roblox game's graphics at the right size - the game icon, thumbnails, sponsored ad images, game pass, developer product and badge icons, and social images - based on what works for popular games in the same genre right now. The user makes the images in ChatGPT; Claude writes the prompts, then resizes and checks the results. Use when the user needs any store or promo graphic, or wants a better click-through rate.
---

# Thumbnail prompter

## One view to win the click

A player sees the icon and thumbnail once, small, for about a second, in a row of other games while scrolling (owner, 2026-12-01). There is no second look. Everything on the store page is judged by one question: would a player who has never heard of this game stop scrolling and click, from that one glance?

- **Small first.** Judge every icon at the size players see it: about 150 px wide on a phone grid, often smaller. If it does not read at that size, it does not work at any size.
- **One subject, one idea.** One character, creature or object, big in frame, doing the game's best moment. A busy scene with many small things reads as noise.
- **Promise the best moment.** Show the most exciting thing the player will actually do or get (the huge catch, the rare pet, the giant explosion), not the menu, the lobby or a calm view.
- **A reason to need to know.** Something unresolved or extreme makes people click: a near-miss, a reaction face, a huge number, something enormous next to something tiny.
- **Stand out from the neighbours.** Bright, saturated, high-contrast colours, a clean background, and a silhouette that reads as a shape. Before choosing, put it next to the top 8 to 10 icons of the genre at real size and check it pops.
- **Few words, huge.** Zero to three words, readable at icon size. No sentences, no logos that need reading.
- **True to the game.** It shows something the game really has. A bait icon gets the click but loses the player in the first minute and breaks Roblox rules (`roblox-policy`); retention is still the main goal.
- **Test the glance.** Look at it for one second, look away, and say what the game is. If the answer is not the pitch in `GAME.md`, change it. Compare options side by side at real size, and A/B test them with Roblox's own icon and thumbnail testing when available (check the current Creator Hub docs).

In this skill:
- Every prompt is written for the one-glance test: one subject, the best moment, the size it will be seen at, and what makes it stand out from the genre's icons you studied.
- When checking the images the user sends back, view each at about 150 px first, then full size, and put the best ones in a row with the competing icons before recommending one.

Claude does not make the images. Claude writes the prompts, and the user runs them in ChatGPT's image generation (owner, 2026-12-03: from the same prompt and attachments it gave a clearly better thumbnail than Gemini, and followed "recreate" prompts better). To move or resize something, write a new "recreate this image, change only the composition" prompt; fix prompts in the same chat change colour, glow, text and small details, and rarely move anything.

## Steps

1. **Read `GAME.md`.** Note the genre, pitch, core loop, style, palette and mood words.
2. **Study the genre.** Find 5 to 8 popular Roblox games in the same genre right now. Look at their current icons and thumbnails, from their game pages. For each one, note:
   - the main subject (a character, an item, a big number, a reaction);
   - the camera (close-up, wide, angle);
   - colours and contrast;
   - text: how many words, how big, or none;
   - what makes it readable at small size.

   Write the patterns they share. These are what to learn from; their images are never copied.
   Save each icon and thumbnail you studied in the game's `references/store/` with its Take and Ignore line (`game-references`), so the next round starts from them.
3. **Pick 3 directions** for this game, each from a different layout in "Layouts that win" below. Each one is a single clear idea a player gets in under a second, for example "giant shark leaping at the player's boat".
4. **List the images to attach.** A prompt alone gives a generic picture; attached images are what make it this game and this quality. For each prompt name the files the user attaches in ChatGPT, 2 to 4 in all:
   - **The game's own subject**: a render or screenshot of the real creature, item or tool in the picture (from `concepts/`, a Studio capture or a Blender render). If none exists, make one first. Never describe the game's models in words only.
   - **The game's own place**: one screenshot of the map where it happens.
   - **One finish reference**: the best-finished thumbnail in `references/store/`, for rendering quality only.

   The prompt says what each attached image is for (see the style block).
5. **Write one ChatGPT prompt per direction.** Load `roblox-image-sizes` first. Each prompt has these parts, in this order:
   - **Size line**, copied from `roblox-image-sizes` for that graphic: game icon `1:1, 512×512`, thumbnail or ad `16:9, 1920×1080`, pass, product or badge icon `1:1, 512×512, cropped to a circle` with the subject inside the centred circle, social images at their platform size.
   - **What the attached images are**, one line each.
   - **Subject and action:** one subject, clear pose, how much of the frame it fills (60% or more for an icon).
   - **Layout:** where each thing sits (left, right, foreground, top corner), from the layout picked.
   - **The style block** below, with the game's colours from `GAME.md` filled in.
   - **Text:** none, or the exact words in quotes, where they go and their colour. Three words at most, plus one number when the layout has one (earnings, odds): the number comes from the game's own function, never made up. A plain white name over a bigger rainbow number reads best at 150 px; text filled in the sky's or the subject's colours disappears.
   - **Avoid:** clutter, many small subjects, other games' characters or logos, Robux symbols, anything the game does not have.
6. **Write 3 fix prompts under each prompt**, for the user to send in the same ChatGPT chat when the first image is close but not there. This is the fast retry: an edit keeps what works, a new prompt throws it away. Pick the three the direction is most likely to need:
   - "Keep everything. Make the [subject] 30% bigger so it fills the frame, and crop tighter."
   - "Keep everything. Add a thick white outline round the [subject] and the character, and make the colours more saturated."
   - "Keep everything. Replace the [subject] so it matches image 1 exactly: same shapes, same colours."
   - "Keep everything. Change the text to exactly \"[WORDS]\", bigger, [colour] with a thick dark outline."
   - "Keep everything. Remove [the extra thing]; plain [sky / floor] there instead."
7. **Give the prompts** in code blocks, ready to paste. Above each one, say which graphic it is, its final size and shape (for example "Game pass icon, 512×512, shown as a circle"), and the files to attach. Add one line under each saying what it tests.

## Layouts that win

Seen across the top trend simulators (2026-12). Use them as layouts; the subjects, characters and words are always the game's own.

| Layout | What is in it | Use for |
|---|---|---|
| Rare creature close-up | The rarest-looking creature fills the frame, mouth open, facing the viewer; the game's tool or projectile flying at it from a corner; speed lines behind | Icon |
| Player and prize | Small player character in the lower left holding the tool, the huge prize on the right, three or more times the player's size | Icon, thumbnail |
| Odds shot | The tool big in the foreground, a white arc from the far player to a rainbow or giant creature, the odds as text top right ("1 in 999B") | Thumbnail |
| Progression strip | Side view: player on a ledge at the left, a bright arc across the zones shown as coloured blocks, the best creature on the far right with its name and earnings above it | Thumbnail |
| Reaction | Creature and player both close, the player's face showing shock or a grin, red "!!" marks, a curved red arrow and one word ("YOU!") | Thumbnail, ad |
| Before and after | Frame split in two: weak start on the left, huge result on the right, same pose | Thumbnail, ad |

## The style block

Paste this into every prompt, with the colours filled in. It is what gives the finished, professional look:

```
Style: polished 3D render of a Roblox game, like a professional Roblox GFX thumbnail.
Blocky Roblox avatar character with a big clear facial expression. Chunky, toy-like shapes,
smooth glossy plastic materials, soft bounce light, a bright rim light on every subject.
A thick clean white outline round the main subject and the character, like a sticker.
Very saturated colours: [main colours from GAME.md]. Simple background: [sky / floor of the game],
slightly blurred, with white speed lines or a sunburst behind the subject.
Strong size contrast between the subject and the character. Sharp, clean, no noise, no small details.
Image 1 is the game's own [subject]: keep its exact shapes and colours.
Image 2 is the game's own map: use its floor and colours.
Image 3 is only a guide for render quality and finish: copy nothing in it.
```

Text in the picture is bold, rounded, all capitals, white or bright yellow with a thick dark outline and a hard shadow, in a top corner where nothing covers it.

## Check the results

When the user sends the images back:

- Fix the size first: ChatGPT often returns a different resolution. Crop or resize to the exact size in `roblox-image-sizes` (never stretch), and check the file limits there (thumbnails under 3 MB).
- View each one at full size and at the size it is shown at: game icon at about 150 px wide, pass, product and badge icons with a circle mask. It must still read, and nothing important may be cut.
- Make the row: `python sheet.py <out.png> <candidates...> <references/store/icons or thumbnails>` (the script is next to this file) puts the candidates and the saved competitor images in one row at 150 px. Look at it. A candidate that is duller, busier or smaller in frame than its neighbours gets a fix prompt, not a recommendation.
- Check the subject against the game's own render (image 1). If ChatGPT changed its shapes or colours, send the "matches image 1 exactly" fix.
- For each image that is close, write the next fix prompt for the user. Two or three rounds of fixes per direction is normal; stop when it beats the row.
- Check it against the game: does it show something the game really has? A misleading thumbnail breaks Roblox rules (`roblox-policy`), and players who feel tricked leave.
- Suggest which to test first. Roblox can A/B test thumbnails; see `roblox-publishing-discovery`.

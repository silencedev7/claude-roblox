---
name: sfx-library
description: Pick a game's sounds by listening instead of by title. Ranks a shared local sound library (Kenney's CC0 packs, CC0 sounds sorted by game role, packs the owner added) with earshot, builds an audition page of trimmed, levelled candidates the owner plays and picks from, then uploads only the picks to Roblox through Studio and measures them. Use first whenever a game needs a sound effect, UI sound, reward jingle or ambience, when the owner says the sounds found are not good, when the owner gives a clip to match ("like this video"), or to add a pack to the library. roblox-sfx (Creator Store by id) is the fallback for what the library lacks.
---

# Sounds picked by listening

Creator Store sounds cannot be downloaded, so a search there picks by title and length only and the owner is the first to hear anything. That gave poor sounds. Here every candidate is a file on this computer: `earshot` listens to it, `ffmpeg` trims and levels it, and the owner plays it on one page before anything is uploaded.

You cannot hear. Say what `earshot` measured ("strong match, z +5.6"), never that a sound is good. The owner's ear decides.

## The library

One folder shared by every game and kept out of git: the folder in the `ROBLOX_SOUND_LIBRARY` environment variable. The game's `.claude/settings.json` sets it to `sound-library` inside the setup folder. `<library>` below is what `path` prints.

```bash
python .claude/skills/sfx-library/scripts/library.py path     # where it is
python .claude/skills/sfx-library/scripts/library.py list     # folders and counts
python .claude/skills/sfx-library/scripts/library.py fetch    # only when it is empty: about 150 MB
```

| Folder | What | Licence |
|---|---|---|
| `kenney/<pack>/` | 7 packs, about 480 sounds made as families: interface, UI clicks and switches, casino (coins, chips, cards), RPG foley, digital, sci-fi, short music jingles | CC0, stated on each pack's page |
| `cc0-roles/<role>/` | 2,210 sounds sorted by what they are for: `ui-click`, `button-press`, `menu-select`, `notification`, `coin-pickup`, `reward`, `level-up`, `unlock`, `chest-open`, `power-up`, `whoosh`, `swoosh`, `impact-hit`, `jump`, `land-thud`, `footstep`, `error-buzz` and more | CC0 as stated by the source repo for the whole folder; no source per file |
| `own/<name>/` | Packs the owner added (bought packs, the Sonniss GDC bundles) | Written by hand in `SOURCES.md` |

`SOURCES.md` in the library records each source's licence and address. A sound with no licence line is not uploaded.

The library is only where candidates come from. Everything that belongs to one game stays in that game: the audition in `sounds/<work>/`, and the picked sounds in `sounds/picked/`.

**Adding a pack:** put it in `own/<name>/` and add a section `## own/<name>` with a `- Licence:` line to `SOURCES.md`. The Sonniss GDC bundles (sonniss.com/gameaudiogdc, professional recordings, free for commercial games, no credit) are the best free addition; their licence forbids republishing the sounds, so they stay private uploads and never go on the Creator Store.

## The flow

1. **Write the roles.** One line per thing the game needs a sound **for**: a name, the moment, a length band, and words for the sound itself. Read the game's sound references and the Style section of `GAME.md` first.
2. **Rank by listening.** One call per role, several folders per call:
   ```bash
   earshot rank "a short bright coin chime" "<library>/cc0-roles/coin-pickup" "<library>/kenney/54-casino-sound-effects-cards-dice-chips" --top 8
   ```
   Describe the sound, not the moment ("a short bright coin chime", not "the player buys a lasso"). Each call loads its models first (20 to 40 s). A folder is listened to once and then remembered: the first pass over 84 files took 2 minutes, later ones only the model load.
3. **Check the best few.** `earshot describe <file>`: the tags must not name another class of sound. A file with several takes: `earshot find <file> "<words>" --top 3` gives `start` and `end` for one clean take. Drop what is outside the length band.
4. **Choose 3 to 5 per role that differ from each other**, not five near copies. Prefer one family across roles (one Kenney pack, one style) so the game sounds like one game.
5. **Build the audition page.** Write `sounds/<work>/spec.json` (its shape is at the top of `scripts/audition.py`) and run:
   ```bash
   python .claude/skills/sfx-library/scripts/audition.py sounds/<work> sounds/<work>/spec.json
   ```
   Every candidate loses the silence at both ends and gets the same peak level. The owner opens `sounds/<work>/audition.html`, presses play, and answers with one letter per role. Give the earshot reading of each in the `note` field.
6. **Changes the owner asks for** (shorter, lower, punchier, two layered) are made on the file with `ffmpeg` and added as a new letter: pitch `-af "asetrate=44100*0.9,aresample=44100"`, fade `-af "afade=t=out:st=0.3:d=0.15"`, layer `-filter_complex amix=inputs=2:normalize=0`. Put the result back on the page as an absolute path.
7. **Record the picks**, from the game folder:
   ```bash
   python .claude/skills/sfx-library/scripts/audition.py pick sounds/<work> buy=C denied=A
   ```
   It copies each pick to `sounds/picked/<role>.ogg` in the game and prints the file path and the request body for the upload. `sounds/picked/` is committed: it holds the master file of every sound the game ships.
8. **Upload only the picks.** Say how many uploads you are about to make: an upload is permanent, and audio cannot be replaced, so a changed sound is a new upload. In your own test place (`tools/rebuild.ps1`):
   - Creator: `return game:GetService("StudioService"):GetUserId()` with `execute_luau` gives the owner's user id. A game owned by a group uses `"groupId"` instead, or the sound may not play there.
   - `open_cloud_invoke`: `method` POST, `endpoint` `/assets/v1/assets`, `body` the printed body with the creator filled in, `files` `[{ "name": "fileContent", "path": "<the printed file>" }]`, `scopes` `["asset:read", "asset:write"]`.
   - It returns an operation. `GET /assets/v1/operations/<id>` until `done`; `response.assetId` is the sound and `moderationResult` says whether it passed.
9. **Measure it in Studio.** In one `execute_luau` call make a `Sound` with `SoundId = "rbxassetid://<id>"`; in a second call read `IsLoaded` and `TimeLength`. Only a loaded sound with a length goes in.
10. **Wire and record.** Add it to the game's `SoundBank.luau` (id, measured length, volume, `name` = the source file, `creator` = author and licence) and play it through `Sfx`. Add one line per shipped sound to `sounds/credits.md`: role, asset id, source file, licence. Delete `sounds/<work>/candidates/` (the picks are in `sounds/picked/`); keep `audition.json`.

## When the library has nothing strong

In this order:

1. Other words and other folders. A whoosh may sit in `swoosh`, `sword-slash` or a Kenney pack.
2. Make it: `earshot make` or `earshot build` (the `earshot` skill), then put the file on the audition page as an absolute path. Good for UI sounds, coins and jingles; clearly less real for invented things.
3. `roblox-sfx`: the Creator Store by id, for real recordings the library lacks (an animal call, a rope creak). Those are picked blind: say so, and give the owner the store links to play.
4. Ask the owner to add a pack (above).

## A clip the owner wants matched

A link ("make it sound like this") is a reference, never a source: it is not uploaded and not committed.

```bash
yt-dlp -x --audio-format wav -o "<scratch folder>/ref.%(ext)s" "<link>"
earshot find <scratch folder>/ref.wav "<the sound they mean>" --top 3     # where it is in the clip
earshot describe <scratch folder>/ref.wav --start 12.4 --end 12.9          # what it sounds like, in words
```

Rank the library with those words, then `earshot ab <candidate A> <candidate B> --query "<words>"` or `earshot compare <candidate> --refs <folder with the trimmed reference>` to see which is nearer.

## What the owner sets

In Roblox Studio, Assistant Settings, MCP Permissions:

- once: allow publishing and managing assets (the `asset:read` and `asset:write` scopes);
- once per game: add the game's `sounds\picked` folder to the approved upload directories. Give the owner the full path.

If `open_cloud_invoke` refuses a scope or the folder, stop and ask the owner to set it. Do not move the file somewhere else. The owner can also upload a pick by hand (Creator Dashboard, Development Items, Audio) and give you the id.

## Roblox facts (docs read 2026-12-05)

- Formats `.mp3`, `.ogg`, `.wav`, `.flac`; under 20 MB and 7 minutes; every upload is moderated.
- An uploaded sound is private to its owner, and "your assets are always accessible to you in your own games".
- Quota: the audio page says 2,000 uploads per 30 days for an ID-verified account (100 if not); the Open Cloud guide still says 100 a month (10 if not). Uploading only picks stays far under both.
- **Not proved yet:** the upload call end to end, and whether a private upload loads in an unpublished `build-<work>.rbxl` test place. On the first real upload, read `IsLoaded` (step 9). If it does not load, stop and tell the owner; do not swap in another sound.

# Roblox viral video breakdown

Use this to learn why other Roblox games' videos went viral (TikTok, YouTube Shorts, Instagram Reels), then plan videos for the user's game. Learn the patterns; never copy another game's footage, characters or audio.

## 1. Find the videos

- Search TikTok, YouTube Shorts and Reels for the genre and for 3 to 5 competing games named in `GAME.md`.
- Pick 5 to 10 videos that did far better than that account's usual views. Views compared with the account's average matter more than raw views.
- Record each one: link, platform, views, likes, comments, date posted, account size, length.

## 2. Break each one down

Claude cannot watch video. When the user downloads a clip, turn it into frames and read those (`ffmpeg -i clip.mp4 -vf "fps=2,scale=360:-1,tile=6x5" sheet%02d.png`). Read the caption, on-screen text and top comments as text.

For each video, write:

| Part | What to note |
|---|---|
| Hook (0–2 s) | The first frame and first line. Is it a question, a shock, a big number, a fail, "POV:"? |
| Format | Gameplay, reaction, POV skit, tutorial, before/after, challenge, update reveal, satisfying loop |
| Payoff | The moment the video builds to, and when it lands (in seconds) |
| Pace | Cuts per 10 seconds, and the longest shot with no change |
| Text on screen | Words, size, when it appears |
| Sound | Trending audio, voiceover, game sounds, music |
| Ending | Loops back to the start, cliffhanger, call to action |
| Why people comment | The question or argument the comments are about |
| Game feature shown | Which part of the game made the moment possible |

## 3. Find the patterns

Across all videos, write:

- The 3 hooks that worked best.
- The format that wins in this genre.
- The kinds of game moments that make good clips (rare drops, huge numbers, fails, steals, reveals).
- Length and pace that worked.

## 4. Turn it into a plan for the user's game

- List the moments in the user's game that match the winning moment types. If the game has none, say so: the game may need a "clippable" moment (a big reveal, a rare drop with a reaction, a funny fail). Suggest it as a feature for `plan/ideas.md`.
- Write 5 video ideas. Each one has a hook line, format, the shot list with seconds, the payoff, on-screen text and the sound type.
- Mark which ones need a feature that does not exist yet.

Use `short-form-video.md` for scripts and posting cadence, and `hyperframes` to make the video.

---
name: roblox-image-sizes
description: The exact size, shape, safe area and file limits for every image a Roblox game needs - game icon, thumbnails, sponsored ad images, game pass, developer product and badge icons, in-game UI images and textures, and social media images. Use before making, prompting (Gemini), resizing or checking any graphic, so it is made at the right size and nothing important is cropped.
---

# Roblox image sizes

Before making or prompting any image, find its row below. Put the size, the shape and the safe area into the request or the Gemini prompt, and check the finished file against the row before it is uploaded.

## Store page and monetization

From the Roblox Creator Hub docs, checked 2026-12-01. Roblox changes these; if a row looks wrong when uploading, check the linked page and update this table.

| Graphic | Make it at | Shown as | Keep important parts | Limits | Source |
|---|---|---|---|---|---|
| **Game icon** | **512×512** (square, at least 512) | A square; also scaled down to about **150×150** | Readable at 150×150; one big subject | Must be square | `production/publishing/experience-icons` |
| **Thumbnail** (game page and Home) | **1920×1080** (16:9) | 16:9; other ratios are stretched | The whole frame shows; key subject large | Under **3 MB**; `.jpg` `.png` `.gif` `.tga` `.bmp`; up to **10** per game | `production/publishing/thumbnails` |
| **Sponsored ad image** (Ads Manager) | **1920×1080** (16:9) | 16:9 on Home and in search; other ratios are resized | Same as a thumbnail | Up to **10** per campaign | `production/promotion/ads-manager` |
| **Game pass icon** | **512×512** (no bigger) | A **circle** | Everything inside the **centred circle**; corners are cut off | `.jpg` `.png` `.bmp` | `production/monetization/passes` |
| **Developer product icon** | **512×512** (no bigger) | A **circle** | Everything inside the centred circle | `.jpg` `.png` `.bmp` | `production/monetization/developer-products` |
| **Badge icon** | **512×512** | Trimmed to a **circle** on upload | Everything inside the centred circle; no text near the edge | | `production/publishing/badges` |

Pages are at `https://create.roblox.com/docs/en-us/<source>.md`.

## In the game

| Graphic | Make it at | Notes |
|---|---|---|
| Any uploaded image (UI image, decal, texture) | At most **1024×1024** | Roblox supports texture maps up to 1024×1024 (`art/modeling/texture-specifications`). Larger is wasted. |
| UI icons and buttons (ImageLabel, ImageButton) | About **2× the largest size it is shown at**, rounded to 256 or 512 square | Practice, not a Roblox rule: sharp on high-density phones without wasting memory. Transparent `.png`. |
| Full-screen UI art (loading screen, backgrounds) | **1024** on the long side | Keep the subject in the middle; screens from phone to ultrawide crop the edges. |
| Textures on parts and meshes | 256, 512 or 1024 square | 1024×1024 suits about an 8×8 stud face (same page). |

## Social media and videos

Platform norms, not Roblox rules; check the platform when it matters.

| Use | Make it at |
|---|---|
| TikTok, YouTube Shorts, Instagram Reels (video and cover) | **1080×1920** (9:16) |
| YouTube video thumbnail | **1280×720** (16:9) |
| Instagram feed post | **1080×1350** (4:5) or 1080×1080 (1:1) |
| X (Twitter) post image | **1600×900** (16:9) |
| Trailer video | **1920×1080** (16:9) |

## Writing a Gemini prompt for any of these

Start every image prompt with its size line, for example:

- Game icon: `Square image, 1:1, 512×512 pixels. One subject, filling most of the frame, readable when shrunk to 150×150.`
- Thumbnail or ad: `Wide image, 16:9, 1920×1080 pixels.`
- Pass, product or badge icon: `Square image, 1:1, 512×512 pixels. It will be cropped to a circle: keep the whole subject inside a centred circle that touches the edges, put nothing important in the corners, and let the background fill the corners.`

Gemini may not return the exact pixel size. Treat the size line as the shape to aim for, then fix the file afterwards (next section).

## Check the file before upload

1. **Exact size.** Resize or crop to the row's size, for example `ffmpeg -i in.png -vf "scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080" out.png`. Never stretch to fit.
2. **Shape preview.** Game icon: look at it at 150×150. Pass, product or badge icon: look at it with a circle mask (Pillow: draw a white ellipse on a black `L` image the same size and use it as the alpha), and check nothing important is cut.
3. **Limits.** Thumbnails under 3 MB; allowed file types only.
4. Keep the final files in the game folder (`assets/images/` or `assets/store/`), named by use, for example `store/icon-v2.png`, `store/thumb-1.png`, `store/pass-2x-coins.png`.

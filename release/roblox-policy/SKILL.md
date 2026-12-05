---
name: roblox-policy
description: Check a Roblox game against Roblox's rules before release and before any change that touches them - the maturity and compliance questionnaire, content rules, paid random items and odds, monetization rules, chat and social features, age-restricted features, and asset rights. Use before publishing, before adding a paid random item, trading, chat, voice or user-made content, and when a game is moderated or its maturity label is wrong.
---

# Roblox policy

Roblox changes these rules often. **Before giving a ruling, look up the current rule** on create.roblox.com or the DevForum (web search, or the Studio MCP's `rbx-docs-search`). Say which page and date the ruling came from. If a rule cannot be checked, say so.

## Before release (checklist)

1. **Maturity and compliance questionnaire.** Fill it in on Creator Hub for the game. Answer what is actually in the game, including violence, blood, fear, crude humour, romance and social hangout features. Record the label it gives in `GAME.md`.
2. **Content.** Check against the Community Standards: no real-world violence or hate, no adult content, no gambling with real value, no misleading content.
3. **Paid random items** (eggs, crates, spins bought with Robux, directly or through a currency bought with Robux):
   - Show the odds of every item before purchase.
   - Check the current regional limits; some countries block them.
   - The numbers shown come from the same table the server rolls from (`roblox-simulator-economy`).
4. **Monetization.** No promising Robux or real money as a reward. No fake "free Robux". No misleading prices or timers. Purchases are granted by the server with `ProcessReceipt` (`roblox-monetization`).
5. **Chat and social.** Use Roblox's text chat and filtering for all player-written text, including names, signs and pet names: `TextService:FilterStringAsync`. Never show unfiltered text.
6. **Age-restricted features.** Some features require players to be age-checked or a set age (for example voice chat, some social hangout spaces, and some chat features). Look up the current rule for each one the game uses.
7. **Asset rights.** Every image, sound, mesh and font is your own, from the Creator Store with use allowed, or licensed. Never another game's assets.
8. **Game page.** Title, description, icon and thumbnails follow the rules in `roblox-publishing-discovery`. No misleading thumbnails.
9. **Data.** Player data is handled per the Right to be Forgotten rules (`roblox-data`).

## Report

List each line as passed, failed (with the fix) or not checked. A game with a failed line is not ready for release.

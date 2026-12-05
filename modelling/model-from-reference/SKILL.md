---
name: model-from-reference
description: Build a Blender model from reference images - concept art, photos, turnarounds, sketches, the user's own art, orthographic front/side/back sheets, logos or mascot art - and prove it matches with measured renders. Use when a model must look like a supplied image, when the user says the model does not match, or when part counts and proportions must be exact. Only the user's own art, real photos or licensed art; never another game's assets.
---

# Model from reference

Pick one route. Paths inside each guide are relative to that guide's own folder.

| The reference is | Route | Guide |
|---|---|---|
| Concept art, photos, sketches, a screenshot, a loose turnaround. The model should look like it. | Image to 3D | `blender-image-to-3d/GUIDE.md` |
| A strict template: orthographic views, a logo, a mascot sheet, a texture atlas. The model must match it 1:1. | Exact match | `reference-to-3d/GUIDE.md` |

**Always validate before calling it done.** Both routes end with `reference-analysis-validator/GUIDE.md`: measure the reference and the Blender renders, and compare them side by side. A model is not done until it passes.

After this skill, run `blender-asset-qa`, then `roblox-blender-export`.

The guides mention each other by their old skill names: `reference-to-3d`, `reference-analysis-validator` and `blender-image-to-3d` are the folders here with the same names.

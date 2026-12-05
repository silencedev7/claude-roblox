
# roblox animation and vfx

## When to Load

Animation, graphs, procedural poses, particles, beams, tweens, effect cleanup. Rigs: `roblox-physics`.

## Quick Reference

**Animation**
- `Animator` under the `Humanoid` (`AnimationController` for other rigs); set `Priority`; cue effects from `GetMarkerReachedSignal()`. `Ended` = post-fade; `Stopped` includes `Stop()`.
- Animation Graphs: load like an `Animation`, drive with `track:SetParameter()`. Give competing state-machine transitions distinct priorities (ties are random).
- New R15 rigs use `AnimationConstraint`, not `Motor6D`. Multiply poses into `.Transform` in `PreSimulation`; find joints lazily, accept both.
- Server Authority: `BindToSimulation()` (needs `Workspace.UseFixedSimulation`); query tracks (`GetTrackByAnimationId`), don't cache; key predicted effects, make them reversible.

**Effects**
- Bursts: `Rate = 0` + `:Emit(n)`, timed by `EmitCount`/`EmitDelay` attributes; clean up after the longest lifetime (max 20 s).
- Phases: warning, contact, peak, fade. Silhouette first.
- Cap effects per kind; scale extra layers by frame time, not `SavedQualityLevel`; pool.
- Small additive accents need `Brightness`; `TimeScale = 0` freezes particles (hitstop, screenshots).
- Beams/trails need stable attachments and an owner. `Highlight` cap is 255; disabled ones still count.
- Upload every texture; preload the image id, not a Decal id.
- Springs: fixed substeps and clamped dt, or they explode at 30 FPS.

**Details:** `runtime-quickref-full.md` (graphs, joints, `EffectPlayer`, budgets, feel, viewmodels).

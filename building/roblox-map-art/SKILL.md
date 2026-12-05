---
name: roblox-map-art
description: Decide and enforce what a Roblox map looks like - the map kit of surfaces (floors, walls, paths, trim, edges, water), materials, MaterialVariants and textures, colour families per zone, modular pieces on a grid, when to use parts versus Blender meshes, and visual budgets. Writes the kit, gets a mock-up corner approved, applies the kit to every tagged part, and reviews each zone at player height. Use for any request about how the map, a zone, the floor, walls, ground, paths or surfaces look, and before building any new area.
---

# Roblox map art

`roblox-world-level-design` decides where things go. `roblox-building` builds them. This skill decides **what every surface looks like**, and keeps it the same across the whole map.

## Files

- `templates/MapKit.luau` + `MapKit.test.luau`: the kit as data, with a Lune test (every name resolves, zones inherit, colours are valid hex). Copy to `src/shared/MapKit.luau` and `tests/`. It is the source of truth for every surface's look. Materials are written as `Enum.Material` names (`"Grass"`).
- `templates/apply-kit.luau`: a Studio command (run with `execute_luau` in a test place) that applies the kit to every part with a `Kit` attribute and lists parts whose kit name does not exist.

## 1. Before the first area: write the kit

1. **Read** the Style section of `GAME.md`, the references (`references/maps/INDEX.md` sections `surfaces-materials/` and `zones-biomes/`, `references/style/INDEX.md` and `references/bad/INDEX.md` only) and load `art-styles` for the game's style.
2. **List the surface types** the map needs. A typical set: ground (2 tones for a checker or variation), path, wall, wall cap or trim, edge or cliff, floor indoors, platform, water edge, accent (glowing or special), and one hazard surface if the game has one.
3. **For each surface, write a kit entry:** name, `Material`, colour (hex), optional `MaterialVariant`, `Texture` (with studs per tile) or `Reflectance`/`Transparency`, and a one-line note on where it is used. Names say what the surface is: `GroundA`, `GroundB`, `Path`, `Wall`, `WallCap`, `Edge`, `Accent`.
4. **Zone colour families.** Each zone gets one strong colour identity (for example ice: whites and pale blues on ground, walls and props). Write it as a zone override of the same entries (`Ice.GroundA`, `Ice.Wall`), not new surface types, so every zone has the same parts in a different colour family.
5. **Grid and piece sizes.** Everything snaps to one grid. Starting points (practice, not Roblox rules; adjust to the game's scale):
   - Grid of 4 studs; floor tiles of 4, 8 or 16 studs.
   - Wall height 12 to 16 studs; doorways at least 8 high and 6 wide.
   - Paths at least 8 studs wide, so the camera does not clip walls.
   - A character is about 5 studs tall: check every piece next to one.
6. **Write it twice:** `plan/map-kit.md` (a table the user can read, plus the zone colour families and sizes) and `src/shared/MapKit.luau` from the template. After approval, `MapKit.luau` is the source of truth; when a value changes, change it there and update the table.
7. **Mock-up corner.** In a test place, build one small corner of the first zone with every kit entry (ground both tones, path, wall with cap, edge, a platform, an accent), apply the kit, light it with the game's lighting, and capture it at player height from the gameplay camera on a phone and a PC preset. Show it with the references next to it. The user approves the kit from this image, not from the table.

## 2. Building an area with the kit

1. Build with `roblox-building`. Every map part gets an attribute `Kit` = its entry name (`"GroundA"`, or `"Ice.GroundA"` in a zone).
2. Run `templates/apply-kit.luau` with `execute_luau` after building. It sets the look of every tagged part from `MapKit` and reports untagged parts and unknown kit names. Fix both before continuing.
3. **Never set a colour or material by hand** on a map part. A surface that is not in the kit is added to the kit first (and shown to the user if it is new), then applied.
4. Save the map back into the game folder as files before closing the test place (rule in `game-work.md`).

## 3. Parts, meshes, textures or materials

| Need | Use | Why |
|---|---|---|
| Floors, walls, platforms, blocks, most of a map | **Parts** with kit material and colour | Cheap, easy to change, the kit applies to them directly. |
| A surface pattern (checker, studs, planks, tiles) | A **MaterialVariant** or a **Texture** with studs per tile on the part | Detail without more parts. A pattern on a huge part reads better than many tiny parts. |
| A whole new material look used everywhere (custom grass, sand, brick) | A **MaterialVariant** in `MaterialService`, referenced by the kit | One definition, used by every part and by terrain. |
| Organic shapes (rocks, trees, cliffs, arches, curved roofs) | **Blender meshes** (`blender-core`, `art-styles`, `roblox-blender-export`), made as a modular set | Parts cannot make them well; unions of many parts are slow and hard to edit. |
| Rolling ground, hills, water, caves | **Terrain**, with custom terrain materials if the game uses them (`roblox-building`) | Built for it. |
| Repeated detail (fences, lamps, crates) | One **model** reused, never copies with small edits | Consistency and fewer unique assets. |

Images for textures and MaterialVariants follow `roblox-image-sizes` (at most 1024×1024; 512 or 256 for small repeating patterns).

## 4. Budgets

Check with `roblox-performance` and keep each zone within what a low-end phone handles:

- Few large parts beat many small ones. Merge long runs of floor into one part with a texture.
- No unions for repeated pieces; use one mesh reused.
- Every unique texture and MaterialVariant costs memory: reuse kit entries; a zone uses its family's entries, not new ones.
- Turn off `CastShadow` on small decoration and `CanCollide`/`CanQuery`/`CanTouch` on parts players never touch.

## 5. Review each zone

Before calling an area done:

1. Capture it at player height from the gameplay camera, on a phone and a PC preset, plus one wide view.
2. Put the captures next to the approved mock-up and the references. Check: does it use only kit entries, does the zone read as one colour family, do repeated surfaces tile without visible seams or stretching, does the path read clearly against the ground, does anything z-fight or float.
3. Fix and capture again. Save the captures to `references/` or `plan/playtests/` so later zones can be compared with them.
4. Report which captures were checked and on which presets.

## Never

- Never improvise a colour or material on a map part: kit first.
- Never copy another game's map, textures or exact look; references are for feel, palette and mood.
- Never use a different colour family for one piece of a zone "because it looks nice": that breaks the zone's identity.

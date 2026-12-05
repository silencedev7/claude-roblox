--!strict
-- TEMPLATE from the roblox-map-art skill. Put it in src/shared/MapKit.luau.
-- The map kit: the look of every surface in the map. The source of truth: change a surface here,
-- then run the apply-kit command in Studio. Map parts name their entry with the attribute Kit.
--
-- Entries: Kit = "GroundA" uses Base.GroundA. Kit = "Ice.GroundA" uses Zones.Ice.GroundA, and any
-- field it leaves out comes from Base.GroundA, so a zone only lists what changes (usually colours).

export type Entry = {
	material: string?, -- an Enum.Material name: "Grass", "Slate", "SmoothPlastic"
	color: string?, -- hex, "#7CC36E"
	variant: string?, -- a MaterialVariant name in MaterialService
	transparency: number?,
	reflectance: number?,
	note: string?, -- where this surface is used
}

local MapKit = {}

MapKit.Base = {
	GroundA = { material = "Grass", color = "#7CC36E", note = "main ground, light tone" },
	GroundB = { material = "Grass", color = "#6AB05C", note = "main ground, dark tone (checker)" },
	Path = { material = "SmoothPlastic", color = "#E8D8A8", note = "walkable paths" },
	Wall = { material = "Slate", color = "#8A6A4A", note = "walls and cliffs" },
	WallCap = { material = "Grass", color = "#7CC36E", note = "top trim on walls" },
	Edge = { material = "Rock", color = "#6E6E78", note = "edges of the play area" },
	Platform = { material = "SmoothPlastic", color = "#FFFFFF", note = "jump and stand platforms" },
	Accent = { material = "Neon", color = "#FFD84A", note = "things to look at: goals, shops" },
} :: { [string]: Entry }

-- One colour family per zone. Only the fields that change.
MapKit.Zones = {
	Ice = {
		GroundA = { material = "Snow", color = "#EEF6FF" },
		GroundB = { material = "Snow", color = "#DDEBFA" },
		Wall = { material = "Ice", color = "#A9D4F5" },
		WallCap = { material = "Snow", color = "#FFFFFF" },
	},
} :: { [string]: { [string]: Entry } }

-- The full entry for a Kit name, or nil if it does not exist. Pure, so it can be tested in Lune.
function MapKit.resolve(name: string): Entry?
	local zone, surface = string.match(name, "^([^%.]+)%.([^%.]+)$")
	if not zone then
		return MapKit.Base[name]
	end
	local base = MapKit.Base[surface :: string]
	local override = MapKit.Zones[zone :: string] and MapKit.Zones[zone :: string][surface :: string]
	if not base and not override then
		return nil
	end
	local merged: Entry = {}
	for key, value in (base or {}) :: any do
		(merged :: any)[key] = value
	end
	for key, value in (override or {}) :: any do
		(merged :: any)[key] = value
	end
	return merged
end

return MapKit

-- TEMPLATE: put in tests/ and point the require at MapKit. Run: lune run tests/MapKit.test.luau
-- Checks that every kit name resolves, zones inherit from the base, and every colour is valid hex.
local MapKit = require("../src/shared/MapKit")

local ground = MapKit.resolve("GroundA")
assert(ground and ground.color, "base entry resolves")

for zone, entries in MapKit.Zones do
	for surface, entry in entries do
		local merged = MapKit.resolve(`{zone}.{surface}`)
		assert(merged, `{zone}.{surface} resolves`)
		assert(
			merged.color == (entry.color or MapKit.Base[surface] and MapKit.Base[surface].color),
			`{zone}.{surface} colour`
		)
		if MapKit.Base[surface] then
			assert(merged.note == MapKit.Base[surface].note, `{zone}.{surface} inherits the note from the base`)
		end
	end
end

assert(MapKit.resolve("Ice.Path"), "a zone without an override for a surface falls back to the base")
assert(MapKit.resolve("Nope") == nil, "unknown name")
assert(MapKit.resolve("Ice.Nope") == nil, "unknown surface in a zone")

local function checkHex(where: string, entry)
	if entry.color then
		assert(string.match(entry.color, "^#%x%x%x%x%x%x$"), `{where}: colour must be #RRGGBB, got {entry.color}`)
	end
end
for name, entry in MapKit.Base do
	checkHex(name, entry)
end
for zone, entries in MapKit.Zones do
	for surface, entry in entries do
		checkHex(`{zone}.{surface}`, entry)
	end
end

print("MapKit: all checks passed")

-- TEMPLATE: put in tests/ and point the require at ObjectMotion. Run: lune run tests/ObjectMotion.test.luau
local ObjectMotion = require("../src/client/ObjectMotion")

local function near(a: number, b: number, what: string)
	assert(math.abs(a - b) < 1e-6, `{what}: expected {b}, got {a}`)
end

-- A gun flip: rest, up and one full turn, back to rest in the hand.
local flip = {
	{ t = 0 },
	{ t = 0.25, rot = { 360, 0, 0 }, pos = { 0, 2, 0 }, ease = "linear" },
	{ t = 0.4, ease = "backOut" },
}

local start = ObjectMotion.sample(flip, 0)
near(start.rot[1], 0, "start pitch")
local mid = ObjectMotion.sample(flip, 0.125)
near(mid.rot[1], 180, "half way up the flip is half a turn (360 is a real turn, not nothing)")
near(mid.pos[2], 1, "half way up")
local top = ObjectMotion.sample(flip, 0.25)
near(top.rot[1], 360, "top")
local after = ObjectMotion.sample(flip, 10)
near(after.rot[1], 0, "after the end it rests at the last key")
near(ObjectMotion.sample(flip, -1).pos[2], 0, "before the start it rests at the first key")

-- backOut overshoots past the target and settles on it.
local overshoot = false
for i = 1, 99 do
	if ObjectMotion.EASE.backOut(i / 100) > 1 then
		overshoot = true
	end
end
assert(overshoot, "backOut should overshoot")
near(ObjectMotion.EASE.backOut(1), 1, "backOut ends on target")

-- constant holds the previous key until the next one.
local hold = { { t = 0, rot = { 0, 0, 0 } }, { t = 1, rot = { 90, 0, 0 }, ease = "constant" } }
near(ObjectMotion.sample(hold, 0.99).rot[1], 0, "constant holds")
near(ObjectMotion.sample(hold, 1).rot[1], 90, "constant jumps at the key")

-- Every ease starts at 0 and ends at 1.
for name, ease in ObjectMotion.EASE do
	near(ease(0), 0, `{name}(0)`)
	near(ease(1), 1, `{name}(1)`)
end

-- Markers fire once each, in order, when passed.
local markers = { Catch = 0.4, Toss = 0.05, Top = 0.25 }
local seen = ObjectMotion.markersBetween(markers, 0, 0.3)
assert(#seen == 2 and seen[1] == "Toss" and seen[2] == "Top", "markers in order")
assert(#ObjectMotion.markersBetween(markers, 0.3, 0.4) == 1, "Catch on its frame")
assert(#ObjectMotion.markersBetween(markers, 0.4, 0.5) == 0, "no repeats")

print("ObjectMotion: all checks passed")

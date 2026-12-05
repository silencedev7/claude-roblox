--!strict
-- TEMPLATE from the roblox-object-animations skill. Put it in src/client/ObjectMotion.luau.
--
-- Code-driven motion for objects, on the client, every frame with dt:
--   play(joint, "C0" or "C1", keys, opts)  keyframed offset of a held item's grip (gun flip, twirl)
--   playModel(model, keys, opts)           keyframed offset of a model's pivot (chest lid, door, lever)
--   spin(model, degreesPerSecond, bob)     endless spin and bob (pickups, coins, eggs)
--
-- Keys hold Euler angles in degrees and are blended per axis, so 0 -> 360 makes one full turn.
-- (CFrame:Lerp takes the shortest path and turns 360 into no motion at all.)
-- Visual only: the server owns state. Every client plays the motion itself, when the server says so.

export type Key = {
	t: number, -- seconds from the start
	rot: { number }?, -- { pitch, yaw, roll } degrees from rest; missing = { 0, 0, 0 }
	pos: { number }?, -- { x, y, z } studs from rest; missing = { 0, 0, 0 }
	ease: string?, -- easing into this key from the one before; see EASE. Default "quadInOut".
}

export type Pose = { rot: { number }, pos: { number } }

export type Opts = {
	markers: { [string]: number }?, -- name -> seconds; onMarker is called once as each is passed
	onMarker: ((name: string) -> ())?,
	onDone: (() -> ())?,
}

local ObjectMotion = {}

local function backOut(a: number): number
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * (a - 1) ^ 3 + c1 * (a - 1) ^ 2
end

-- Easing curves, alpha 0..1 -> 0..1. "constant" holds the previous key until this one.
ObjectMotion.EASE = {
	linear = function(a: number): number
		return a
	end,
	constant = function(a: number): number
		return if a >= 1 then 1 else 0
	end,
	quadIn = function(a: number): number
		return a * a
	end,
	quadOut = function(a: number): number
		return 1 - (1 - a) * (1 - a)
	end,
	quadInOut = function(a: number): number
		return if a < 0.5 then 2 * a * a else 1 - (-2 * a + 2) ^ 2 / 2
	end,
	cubicIn = function(a: number): number
		return a ^ 3
	end,
	cubicOut = function(a: number): number
		return 1 - (1 - a) ^ 3
	end,
	cubicInOut = function(a: number): number
		return if a < 0.5 then 4 * a ^ 3 else 1 - (-2 * a + 2) ^ 3 / 2
	end,
	sineInOut = function(a: number): number
		return -(math.cos(math.pi * a) - 1) / 2
	end,
	expoIn = function(a: number): number
		return if a <= 0 then 0 else 2 ^ (10 * a - 10)
	end,
	backOut = backOut, -- overshoots by about 10% and settles: a catch or a landing
} :: { [string]: (number) -> number }

local ZERO = { 0, 0, 0 }

-- The pose at `time` seconds. Pure: no Roblox types, so it runs in Lune tests.
function ObjectMotion.sample(keys: { Key }, time: number): Pose
	assert(#keys > 0, "ObjectMotion.sample needs at least one key")
	local first, last = keys[1], keys[#keys]
	if time <= first.t then
		return { rot = first.rot or ZERO, pos = first.pos or ZERO }
	end
	if time >= last.t then
		return { rot = last.rot or ZERO, pos = last.pos or ZERO }
	end
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if time <= b.t then
			local ease = ObjectMotion.EASE[b.ease or "quadInOut"]
			assert(ease, `unknown ease "{b.ease}"`)
			local span = b.t - a.t
			local alpha = if span > 0 then ease((time - a.t) / span) else 1
			local ar, br = a.rot or ZERO, b.rot or ZERO
			local ap, bp = a.pos or ZERO, b.pos or ZERO
			local rot, pos = {}, {}
			for axis = 1, 3 do
				rot[axis] = ar[axis] + (br[axis] - ar[axis]) * alpha
				pos[axis] = ap[axis] + (bp[axis] - ap[axis]) * alpha
			end
			return { rot = rot, pos = pos }
		end
	end
	return { rot = last.rot or ZERO, pos = last.pos or ZERO }
end

-- Markers passed between two times, in time order. Pure.
function ObjectMotion.markersBetween(markers: { [string]: number }, from: number, to: number): { string }
	local hit = {}
	for name, at in markers do
		if at > from and at <= to then
			table.insert(hit, name)
		end
	end
	table.sort(hit, function(x, y)
		return markers[x] < markers[y]
	end)
	return hit
end

local function toCFrame(pose: Pose): CFrame
	local r, p = pose.rot, pose.pos
	return CFrame.new(p[1], p[2], p[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

-- Runs keys every frame, calling apply(offset). Returns stop(), which ends it at once.
local function run(keys: { Key }, opts: Opts?, apply: (CFrame) -> (), restore: () -> ()): () -> ()
	local RunService = game:GetService("RunService")
	local elapsed = 0
	local finish = keys[#keys].t
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function(dt: number)
		local before = elapsed
		elapsed = math.min(elapsed + dt, finish)
		apply(toCFrame(ObjectMotion.sample(keys, elapsed)))
		if opts and opts.markers and opts.onMarker then
			for _, name in ObjectMotion.markersBetween(opts.markers, before, elapsed) do
				opts.onMarker(name)
			end
		end
		if elapsed >= finish then
			connection:Disconnect()
			restore()
			if opts and opts.onDone then
				opts.onDone()
			end
		end
	end)
	return function()
		if connection.Connected then
			connection:Disconnect()
			restore()
		end
	end
end

-- Keyframed offset on a joint (the hand's Motor6D or the tool's RightGrip weld).
-- The offset is applied on top of the joint's value when it starts; it is put back at the end,
-- so the last key should return to rest (rot and pos zero) for a clean finish.
function ObjectMotion.play(joint: JointInstance, property: "C0" | "C1", keys: { Key }, opts: Opts?): () -> ()
	local base = if property == "C0" then joint.C0 else joint.C1
	local function set(cf: CFrame)
		if property == "C0" then
			joint.C0 = cf
		else
			joint.C1 = cf
		end
	end
	return run(keys, opts, function(offset)
		set(base * offset)
	end, function()
		set(base)
	end)
end

-- Keyframed offset on a model's pivot (a chest lid, a door, a lever). Use a model whose pivot is
-- the hinge. Unlike play(), it stays at the last key, so a door that opens stays open.
function ObjectMotion.playModel(model: PVInstance, keys: { Key }, opts: Opts?): () -> ()
	local base = model:GetPivot()
	return run(keys, opts, function(offset)
		model:PivotTo(base * offset)
	end, function()
		model:PivotTo(base * toCFrame(ObjectMotion.sample(keys, keys[#keys].t)))
	end)
end

-- Endless spin around the model's up axis, with an optional bob. Returns stop().
function ObjectMotion.spin(
	model: PVInstance,
	degreesPerSecond: number,
	bob: { height: number, period: number }?
): () -> ()
	local RunService = game:GetService("RunService")
	local base = model:GetPivot()
	local elapsed = 0
	local connection = RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		local y = if bob then math.sin(elapsed * 2 * math.pi / bob.period) * bob.height else 0
		model:PivotTo(base * CFrame.new(0, y, 0) * CFrame.Angles(0, math.rad(elapsed * degreesPerSecond % 360), 0))
	end)
	return function()
		connection:Disconnect()
		model:PivotTo(base)
	end
end

return ObjectMotion

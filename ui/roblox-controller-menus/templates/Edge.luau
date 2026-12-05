--!strict
-- How close the HUD sits to the screen edges. The HUD's ScreenGuis use ScreenInsets None so they can reach
-- past Roblox's safe area (owner: on a phone the buttons go almost against the edge). This keeps them half of
-- the device's own safe area in (notch, rounded corners, home bar) plus a little, so nothing goes under a notch.
-- It also gives the height and middle of Roblox's usual safe area, so sizes drawn for it stay the same.

local Players = game:GetService("Players")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local MARGIN = 8 -- studs from the edge on a screen with no notch
local SHARE = 0.5 -- how much of the device's safe area inset is kept

local function probe(name: string, insets: Enum.ScreenInsets): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ScreenInsets = insets
	gui.ResetOnSpawn = false
	gui.Parent = playerGui
	return gui
end
local full = probe("EdgeProbeFull", Enum.ScreenInsets.None)
local device = probe("EdgeProbeDevice", Enum.ScreenInsets.DeviceSafeInsets)
local core = probe("EdgeProbeCore", Enum.ScreenInsets.CoreUISafeInsets)

export type Edges = {
	left: number,
	right: number,
	top: number,
	bottom: number,
	height: number, -- height of Roblox's usual safe area (under the top bar)
	middle: number, -- its middle, as an offset from the middle of the whole screen
}

-- How far `inner` is in from each side of the whole screen.
local function insets(inner: ScreenGui): (number, number, number, number)
	local outerAt, outerSize = full.AbsolutePosition, full.AbsoluteSize
	local at, size = inner.AbsolutePosition, inner.AbsoluteSize
	return at.X - outerAt.X,
		(outerAt.X + outerSize.X) - (at.X + size.X),
		at.Y - outerAt.Y,
		(outerAt.Y + outerSize.Y) - (at.Y + size.Y)
end

local Edge = {}

function Edge.get(): Edges
	local left, right, top, bottom = insets(device)
	local _, _, coreTop, coreBottom = insets(core)
	return {
		left = MARGIN + math.max(left, 0) * SHARE,
		right = MARGIN + math.max(right, 0) * SHARE,
		top = MARGIN + math.max(top, 0) * SHARE,
		bottom = MARGIN + math.max(bottom, 0) * SHARE,
		height = core.AbsoluteSize.Y,
		middle = (coreTop - coreBottom) / 2,
	}
end

-- Calls `callback` now and whenever the screen or its safe area changes.
function Edge.watch(callback: (Edges) -> ())
	local function fire()
		callback(Edge.get())
	end
	for _, gui in { full, device, core } do
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fire)
		gui:GetPropertyChangedSignal("AbsolutePosition"):Connect(fire)
	end
	fire()
end

return Edge

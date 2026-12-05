--!strict
-- Controller focus helpers shared by the menus and GamepadNav (console playtest 2, 2026-11-30).
-- PadNav.pick chooses where the D-pad goes: Roblox's own choice jumped from a reward card up to the tabs or the X.
-- PadNav.card lets a card with nothing to press be focused, so the D-pad can walk (and scroll) a whole page.

local PadNav = {}

export type Rect = { x: number, y: number, w: number, h: number }

-- The gap between two ranges on one axis, 0 when they overlap.
local function gap(a0: number, a1: number, b0: number, b1: number): number
	return math.max(0, b0 - a1, a0 - b1)
end

-- The index of the rect to move to from `from` in `direction` ("Up", "Down", "Left" or "Right"), or nil.
-- A rect straight along the row or column always wins, nearest first. Only when there is none does a rect off
-- to one side count, and only one that is more that way than sideways: never up to the X from the end of a row.
function PadNav.pick(from: Rect, rects: { Rect }, direction: string): number?
	local horizontal = direction == "Left" or direction == "Right"
	local sign = if direction == "Left" or direction == "Up" then -1 else 1
	local fromX, fromY = from.x + from.w / 2, from.y + from.h / 2
	local best: number?, bestScore = nil, math.huge
	for index, to in rects do
		local toX, toY = to.x + to.w / 2, to.y + to.h / 2
		local along = if horizontal then (toX - fromX) * sign else (toY - fromY) * sign
		if along > 2 then
			local ahead, aside, off
			if horizontal then
				ahead = gap(from.x, from.x + from.w, to.x, to.x + to.w)
				aside = gap(from.y, from.y + from.h, to.y, to.y + to.h)
				off = math.abs(toY - fromY)
			else
				ahead = gap(from.y, from.y + from.h, to.y, to.y + to.h)
				aside = gap(from.x, from.x + from.w, to.x, to.x + to.w)
				off = math.abs(toX - fromX)
			end
			local score = if aside == 0 then ahead + off * 0.01 else 100000 + along + off * 3
			if (aside == 0 or along >= off) and score < bestScore then
				best, bestScore = index, score
			end
		end
	end
	return best
end

-- Makes `frame` focusable on a controller while none of the buttons inside it is showing. Call it after the
-- frame's buttons are made. A focused frame does nothing when A is pressed.
function PadNav.card(frame: GuiObject)
	local buttons: { GuiButton } = {}
	for _, item in frame:GetDescendants() do
		if item:IsA("GuiButton") then
			table.insert(buttons, item)
		end
	end
	local function update()
		local any = false
		for _, button in buttons do
			any = any or (button.Visible and button.Selectable)
		end
		frame.Selectable = not any
	end
	for _, button in buttons do
		button:GetPropertyChangedSignal("Visible"):Connect(update)
	end
	update()
end

return PadNav

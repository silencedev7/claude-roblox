--!strict
-- Controller play without the virtual cursor (console playtest, 2026-11-30):
-- - D-pad left focuses the HUD's left buttons (Shop, Index, Boosts, Friends), D-pad right the right ones
--   (Sharks, Rewards, Eggs); the stick or D-pad then moves between them, A opens one and B goes back to playing.
--   Their pictures sit on the corner of the top button of each side.
-- - A thick focus ring instead of Roblox's thin one, so the focused button reads from the sofa: cyan into magenta,
--   turning, with a white inner line (was sunny yellow, which blended into the yellow buttons).
-- - Lists are never focused themselves, and the right stick scrolls the list in the open menu.
-- - When the focused button disappears inside a menu that is still open (a sold shark's row, a rebuilt list),
--   focus goes to the first button still in that menu instead of being lost.
-- Each menu still sets its own focus when it opens and clears it when it closes (the menus' own scripts).
-- Console playtest 2 (2026-11-30):
-- - Where the D-pad goes from the focused thing is worked out here (PadNav.pick) for every menu, and written
--   into its NextSelection links: Roblox's own choice jumped from a card up to the tabs or the X.
-- - The focused thing is always scrolled into view, and the right stick scrolls the menu's main list.
-- - The controller's Select button (the "toggle menu navigation" one in Roblox's settings) focuses the open
--   menu, or lets go of a focus outside a menu; focus on something hidden is dropped.
-- Console playtest 3 (2026-11-30): a list is not a menu (groupOf), B and Select free any focus outside a menu,
-- and there is no jumping while a menu has focus.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Glyph = require(script.Parent:WaitForChild("Glyph"))
local PadNav = require(script.Parent:WaitForChild("PadNav"))

-- TEMPLATE (roblox-controller-menus): set these three names to this game's HUD ScreenGui and its two button
-- columns; the rest is game-neutral. A menu is a panel with SelectionGroup = true that sets its own focus on
-- open, binds B to close and clears focus on close. StarterGui.VirtualCursorMode must be Disabled.
local HUD_NAME = "Hud"
local LEFT_NAME = "Left"
local RIGHT_NAME = "Right"

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
local hud = playerGui:WaitForChild(HUD_NAME) :: ScreenGui
local left = hud:WaitForChild(LEFT_NAME) :: GuiObject
local right = hud:WaitForChild(RIGHT_NAME) :: GuiObject

local CYAN = Color3.fromRGB(0, 235, 255)
local MAGENTA = Color3.fromRGB(255, 40, 210)
local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(30, 30, 50)

-- The focus ring: a rounded frame a little bigger than the button, ink outside sunny yellow.
local ring = Instance.new("Frame")
ring.Name = "FocusRing"
ring.BackgroundTransparency = 1
ring.Size = UDim2.new(1, 14, 1, 14)
ring.Position = UDim2.fromOffset(-7, -7)
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = ring
local outer = Instance.new("Frame")
outer.Name = "Ink"
outer.BackgroundTransparency = 1
outer.Size = UDim2.new(1, 16, 1, 16) -- just outside the coloured line (8 at its thickest)
outer.Position = UDim2.fromOffset(-8, -8)
local outerCorner = Instance.new("UICorner")
outerCorner.CornerRadius = UDim.new(0, 22)
outerCorner.Parent = outer
local outerStroke = Instance.new("UIStroke")
outerStroke.Thickness = 3
outerStroke.Color = INK
outerStroke.Parent = outer
outer.Parent = ring
local stroke = Instance.new("UIStroke")
stroke.Thickness = 7
stroke.Color = WHITE
stroke.Parent = ring
-- Electric cyan into hot magenta, turning round the ring: the sunny yellow blended into the game's yellow and
-- coral buttons (console playtest). A white inner line keeps it crisp on dark menus.
local sweep = Instance.new("UIGradient")
sweep.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CYAN),
	ColorSequenceKeypoint.new(0.5, MAGENTA),
	ColorSequenceKeypoint.new(1, CYAN),
})
sweep.Parent = stroke
local inner = Instance.new("Frame")
inner.Name = "Inner"
inner.BackgroundTransparency = 1
inner.Size = UDim2.new(1, -8, 1, -8)
inner.Position = UDim2.fromOffset(4, 4)
local innerCorner = Instance.new("UICorner")
innerCorner.CornerRadius = UDim.new(0, 11)
innerCorner.Parent = inner
local innerStroke = Instance.new("UIStroke")
innerStroke.Thickness = 2
innerStroke.Color = WHITE
innerStroke.Parent = inner
inner.Parent = ring
playerGui.SelectionImageObject = ring

-- Turn the colours round and breathe the ring a little, only while something is focused.
RunService.RenderStepped:Connect(function()
	if GuiService.SelectedObject == nil then
		return
	end
	local now = os.clock()
	sweep.Rotation = (now * 120) % 360
	stroke.Thickness = 7 + math.sin(now * 6) * 1
end)

-- Whether `object` and every GuiObject above it is visible, in an enabled ScreenGui.
local function shown(object: GuiObject): boolean
	local at: Instance? = object
	while at and at ~= playerGui do
		if at:IsA("GuiObject") and not at.Visible then
			return false
		elseif at:IsA("LayerCollector") and not at.Enabled then
			return false
		end
		at = at.Parent
	end
	return at == playerGui
end

-- The top-left visible, selectable button under `root`.
local function firstButton(root: Instance): GuiButton?
	local best: GuiButton? = nil
	for _, item in root:GetDescendants() do
		if item:IsA("GuiButton") and item.Selectable and shown(item) then
			local a = item.AbsolutePosition
			local b = best and best.AbsolutePosition
			if not b or a.Y < b.Y - 4 or (math.abs(a.Y - b.Y) <= 4 and a.X < b.X) then
				best = item
			end
		end
	end
	return best
end

-- The buttons' pictures: D-pad left on the top left button (Shop), D-pad right on the top right one (Equip Best).
for _, pair in { { left, Enum.KeyCode.DPadLeft, 1 }, { right, Enum.KeyCode.DPadRight, 0 } } do
	local side, key, x = pair[1] :: GuiObject, pair[2] :: Enum.KeyCode, pair[3] :: number
	-- The top button of the column. If the HUD builds its buttons later, run this after they exist.
	local button = firstButton(side) :: GuiButton
	Glyph.attach(button, key, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, 0),
		Size = UDim2.fromOffset(30, 30),
	})
end

-- In the HUD, but not in a menu that lives inside it (the THROW TO list by the strength stat).
local function inHud(object: Instance?): boolean
	if object == nil or not object:IsDescendantOf(hud) then
		return false
	end
	local at: Instance? = object
	while at and at ~= hud do
		if at:IsA("GuiObject") and at.SelectionGroup and not at:IsA("ScrollingFrame") then
			return false
		end
		at = at.Parent
	end
	return true
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not Glyph.isGamepad() then
		return
	end
	local key = input.KeyCode
	local selected = GuiService.SelectedObject
	if (key == Enum.KeyCode.DPadLeft or key == Enum.KeyCode.DPadRight) and selected == nil then
		local side = if key == Enum.KeyCode.DPadLeft then left else right
		local target = firstButton(side)
		if target then
			GuiService.SelectedObject = target
		end
	end
end)

-- The menu a focused object is in: its nearest ancestor that is a SelectionGroup (each menu's panel). Focus that
-- is lost is put back inside the same menu while it is still on screen. Not whole ScreenGuis: a throw scene or
-- HUD button focused by surprise would take A away from the throw or the jump.
local function groupOf(object: Instance): GuiObject?
	local at = object.Parent
	while at and at ~= playerGui do
		-- Not a list: Roblox makes every ScrollingFrame a SelectionGroup, and taking it for the menu cut the
		-- categories, the X and the right stick off from anything focused inside one (console playtest 3).
		if at:IsA("GuiObject") and at.SelectionGroup and not at:IsA("ScrollingFrame") then
			return at
		end
		at = at.Parent
	end
	return nil
end

local function inMenu(object: Instance?): boolean
	return object ~= nil and not inHud(object) and groupOf(object) ~= nil
end

-- B goes back to playing from anything focused outside a menu: a HUD button, or something the stick wandered
-- onto. Menus bind B themselves while open (ContextActionService).
UserInputService.InputBegan:Connect(function(input)
	local selected = GuiService.SelectedObject
	if input.KeyCode == Enum.KeyCode.ButtonB and selected and not inMenu(selected) then
		GuiService.SelectedObject = nil
	end
end)

local lastGroup: GuiObject? = nil
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	local selected = GuiService.SelectedObject
	if selected then
		lastGroup = if inHud(selected) then nil else groupOf(selected)
		return
	end
	local group = lastGroup
	lastGroup = nil
	if not group or not Glyph.isGamepad() then
		return
	end
	-- A menu that closes clears focus and shrinks away; wait past its close tween before deciding it is open.
	task.delay(0.5, function()
		if GuiService.SelectedObject ~= nil or not Glyph.isGamepad() or not group.Parent then
			return
		end
		if shown(group) then
			local target = firstButton(group)
			if target then
				GuiService.SelectedObject = target
			end
		end
	end)
end)

-- Scrolling menus on a controller (console playtest) ------------------------------------------------------------
-- A list itself is never focused: down from a menu's top buttons went to the whole list, ringed, instead of its
-- first button. The right stick scrolls the list the focus is in (or the menu's biggest list), and when it stops,
-- focus moves to the nearest button still in view so the next D-pad press carries on from there.

local function noListFocus(item: Instance)
	if item:IsA("ScrollingFrame") then
		item.Selectable = false
	end
end
for _, item in playerGui:GetDescendants() do
	noListFocus(item)
end
playerGui.DescendantAdded:Connect(noListFocus)

local function scrollable(frame: ScrollingFrame): boolean
	local canvas, window = frame.AbsoluteCanvasSize, frame.AbsoluteWindowSize
	return frame.ScrollingEnabled and (canvas.Y > window.Y + 1 or canvas.X > window.X + 1)
end

-- The list to scroll: the biggest one in the focused thing's menu (the Index's page, not its list of zones,
-- wherever the focus is), so the right stick always scrolls the main part.
local function scrollTarget(): ScrollingFrame?
	local selected = GuiService.SelectedObject
	if not selected or inHud(selected) then
		return nil
	end
	local root: Instance? = groupOf(selected) or selected:FindFirstAncestorWhichIsA("LayerCollector")
	if not root then
		return nil
	end
	local best: ScrollingFrame? = nil
	for _, item in root:GetDescendants() do
		if item:IsA("ScrollingFrame") and scrollable(item) and shown(item) then
			local area = item.AbsoluteWindowSize.X * item.AbsoluteWindowSize.Y
			if not best or area > best.AbsoluteWindowSize.X * best.AbsoluteWindowSize.Y then
				best = item
			end
		end
	end
	return best
end

-- Focus the button in `frame` nearest the middle of its window, if the focused one has scrolled out of view.
local function refocusIn(frame: ScrollingFrame)
	local selected = GuiService.SelectedObject
	local top, bottom = frame.AbsolutePosition, frame.AbsolutePosition + frame.AbsoluteWindowSize
	local function inView(item: GuiObject): boolean
		local a, b = item.AbsolutePosition, item.AbsolutePosition + item.AbsoluteSize
		return a.X >= top.X - 2 and a.Y >= top.Y - 2 and b.X <= bottom.X + 2 and b.Y <= bottom.Y + 2
	end
	if not selected or not selected:IsDescendantOf(frame) or inView(selected) then
		return
	end
	local middle = (top + bottom) / 2
	local best: GuiButton?, bestDistance = nil, math.huge
	for _, item in frame:GetDescendants() do
		if item:IsA("GuiButton") and item.Selectable and shown(item) and inView(item) then
			local distance = (item.AbsolutePosition + item.AbsoluteSize / 2 - middle).Magnitude
			if distance < bestDistance then
				best, bestDistance = item, distance
			end
		end
	end
	if best then
		GuiService.SelectedObject = best
	end
end

local stick = Vector2.zero
local scrolling: ScrollingFrame? = nil
local DEAD = 0.18
local SPEED = 1500 -- pixels a second at full tilt

local function bindStick(on: boolean)
	if on then
		-- Over the camera's own right-stick binding, only while a menu has focus.
		ContextActionService:BindActionAtPriority("MenuScroll", function(_, state, input)
			stick = if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel
				then Vector2.zero
				else Vector2.new(input.Position.X, input.Position.Y)
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Thumbstick2)
	else
		ContextActionService:UnbindAction("MenuScroll")
		stick = Vector2.zero
	end
end

local stickBound = false
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	local selected = GuiService.SelectedObject
	local want = selected ~= nil and not inHud(selected)
	if want ~= stickBound then
		stickBound = want
		bindStick(want)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if stick.Magnitude < DEAD then
		if scrolling then
			refocusIn(scrolling)
			scrolling = nil
		end
		return
	end
	local frame = scrolling or scrollTarget()
	if not frame or not frame.Parent then
		scrolling = nil
		return
	end
	scrolling = frame
	-- Squared for fine control near the middle, full speed at the edge.
	local x = if math.abs(stick.X) > DEAD then stick.X * math.abs(stick.X) else 0
	local y = if math.abs(stick.Y) > DEAD then stick.Y * math.abs(stick.Y) else 0
	local canvas, window = frame.AbsoluteCanvasSize, frame.AbsoluteWindowSize
	local maxX, maxY = math.max(0, canvas.X - window.X), math.max(0, canvas.Y - window.Y)
	local now = frame.CanvasPosition
	frame.CanvasPosition =
		Vector2.new(math.clamp(now.X + x * SPEED * dt, 0, maxX), math.clamp(now.Y - y * SPEED * dt, 0, maxY))
end)

-- Where the D-pad goes -------------------------------------------------------------------------------------------
-- For the focused thing, the four NextSelection links are set from PadNav.pick over everything focusable in its
-- menu. A link a menu set itself is kept while its target is on screen. With nothing in a direction the link is
-- the thing itself, so focus stays put instead of Roblox choosing something far away.

local DIRECTIONS = { "Up", "Down", "Left", "Right" }
local linked: { [GuiObject]: { [string]: GuiObject } } = setmetatable({}, { __mode = "k" }) :: any

local function rectOf(object: GuiObject): PadNav.Rect
	local position, size = object.AbsolutePosition, object.AbsoluteSize
	return { x = position.X, y = position.Y, w = size.X, h = size.Y }
end

local function relink()
	local selected = GuiService.SelectedObject
	if not selected or not selected:IsDescendantOf(playerGui) then
		return
	end
	if not shown(selected) then
		-- Focus on something hidden takes A and the D-pad away with nothing to see: drop it.
		GuiService.SelectedObject = nil
		return
	end
	if inHud(selected) then
		return
	end
	local root: Instance? = groupOf(selected) or selected:FindFirstAncestorWhichIsA("LayerCollector")
	if not root then
		return
	end
	local own = selected:FindFirstAncestorWhichIsA("ScrollingFrame")
	local items: { GuiObject }, rects: { PadNav.Rect } = {}, {}
	for _, item in root:GetDescendants() do
		if
			item:IsA("GuiObject")
			and item.Selectable
			and item ~= selected
			and not item:IsA("ScrollingFrame")
			and not item:IsDescendantOf(selected)
			and not selected:IsDescendantOf(item)
			and shown(item)
		then
			local rect = rectOf(item)
			-- Into another list: only what is in view there. Inside the same list anything, and it scrolls.
			local frame = item:FindFirstAncestorWhichIsA("ScrollingFrame")
			local inView = true
			if frame and frame ~= own then
				local x = rect.x + rect.w / 2 - frame.AbsolutePosition.X
				local y = rect.y + rect.h / 2 - frame.AbsolutePosition.Y
				inView = x >= 0 and y >= 0 and x <= frame.AbsoluteWindowSize.X and y <= frame.AbsoluteWindowSize.Y
			end
			if inView then
				table.insert(items, item)
				table.insert(rects, rect)
			end
		end
	end
	local mine = linked[selected] or {}
	linked[selected] = mine
	local from = rectOf(selected)
	for _, direction in DIRECTIONS do
		local property = "NextSelection" .. direction
		local now = (selected :: any)[property] :: GuiObject?
		local menuOwn = now ~= nil and now ~= mine[direction] and now ~= selected and now.Selectable and shown(now)
		if not menuOwn then
			local index = PadNav.pick(from, rects, direction)
			local target = if index then items[index] else selected
			if now ~= target then
				(selected :: any)[property] = target
			end
			mine[direction] = target
		end
	end
end

-- Scroll the focused thing into view in its list (a card taller than the list shows its top).
local function reveal()
	local selected = GuiService.SelectedObject
	local frame = selected and selected:FindFirstAncestorWhichIsA("ScrollingFrame")
	if not selected or not frame or not selected:IsDescendantOf(playerGui) then
		return
	end
	local MARGIN = 12
	local top = selected.AbsolutePosition - frame.AbsolutePosition
	local bottom = top + selected.AbsoluteSize - frame.AbsoluteWindowSize
	local canvas, window = frame.AbsoluteCanvasSize, frame.AbsoluteWindowSize
	local at = frame.CanvasPosition
	local function shift(low: number, high: number): number
		return if low < MARGIN then low - MARGIN elseif high > -MARGIN then math.min(high + MARGIN, low - MARGIN) else 0
	end
	local x = math.clamp(at.X + shift(top.X, bottom.X), 0, math.max(0, canvas.X - window.X))
	local y = math.clamp(at.Y + shift(top.Y, bottom.Y), 0, math.max(0, canvas.Y - window.Y))
	if math.abs(x - at.X) > 1 or math.abs(y - at.Y) > 1 then
		frame.CanvasPosition = Vector2.new(x, y)
	end
end

GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	if Glyph.isGamepad() then
		reveal()
		relink()
	end
end)
-- Menus change under the focus (a CLAIM hides, a list is rebuilt, the page scrolls): keep the links fresh.
task.spawn(function()
	while true do
		task.wait(0.25)
		if GuiService.SelectedObject and Glyph.isGamepad() then
			relink()
		end
	end
end)

-- The Select button (Roblox's "toggle menu navigation") ----------------------------------------------------------
-- Roblox's own toggle focused whatever it found first, which could be nothing a player can see or use. Here it
-- focuses the open menu, else the HUD's left buttons, and pressed again on the HUD goes back to playing.
GuiService.AutoSelectGuiEnabled = false

local function openMenu(): GuiObject?
	local best: GuiObject?, bestOrder = nil, -math.huge
	for _, item in playerGui:GetDescendants() do
		if
			item:IsA("GuiObject")
			and item.SelectionGroup
			and not item:IsA("ScrollingFrame")
			and not inHud(item)
			and shown(item)
		then
			local layer = item:FindFirstAncestorWhichIsA("ScreenGui")
			local order = if layer then layer.DisplayOrder else 0
			-- A popup inside a menu (found later, deeper) wins over the menu it is in.
			if order >= bestOrder and firstButton(item) then
				best, bestOrder = item, order
			end
		end
	end
	return best
end

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode ~= Enum.KeyCode.ButtonSelect then
		return
	end
	-- It never starts HUD focus (the D-pad does that): it only gives focus back to an open menu, or lets go of
	-- a focus outside a menu, so it cannot leave the player stuck (console playtest 3).
	local selected = GuiService.SelectedObject
	if selected and not inMenu(selected) then
		GuiService.SelectedObject = nil
	elseif not selected then
		local menu = openMenu()
		if menu then
			GuiService.SelectedObject = firstButton(menu)
		end
	end
end)

-- Focus the stick carried onto a sign in the world (a SurfaceGui or BillboardGui) has no way back: drop it.
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	local selected = GuiService.SelectedObject
	if selected and selected:IsDescendantOf(playerGui) and not selected:FindFirstAncestorWhichIsA("ScreenGui") then
		GuiService.SelectedObject = nil
	end
end)

-- No jumping while a menu has focus: A on a card with nothing to press, or on a button that then hides, reached
-- the character as a jump. Jumping comes back once the menu lets go and A is up again.
local jumpOff = false
local function setJump(on: boolean)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, on)
	end
end
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	local want = inMenu(GuiService.SelectedObject)
	if want == jumpOff then
		return
	end
	jumpOff = want
	if want then
		setJump(false)
		return
	end
	task.spawn(function()
		while not jumpOff and UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA) do
			task.wait()
		end
		if not jumpOff then
			setJump(true)
		end
	end)
end)

-- Switching to mouse or touch leaves no stray focus behind.
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	if not Glyph.isGamepad() then
		GuiService.SelectedObject = nil
	end
end)

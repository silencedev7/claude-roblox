--!strict
-- Controller button pictures, shown only while a gamepad is the player's input.
-- The face buttons are drawn here to look like the real ones (console playtest, 2026-11-30): on Xbox a filled
-- circle in the button's colour with its letter (green A, red B, blue X, yellow Y); on PlayStation a dark button
-- with its coloured symbol (blue cross, red circle, pink square, green triangle). Every other button (D-pad,
-- bumpers, triggers) uses Roblox's own picture for the controller: UserInputService:GetImageForKeyCode.

local UserInputService = game:GetService("UserInputService")

local Glyph = {}

local INK = Color3.fromRGB(30, 30, 50)
local WHITE = Color3.new(1, 1, 1)
local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")

local XBOX: { [Enum.KeyCode]: { letter: string, colour: Color3 } } = {
	[Enum.KeyCode.ButtonA] = { letter = "A", colour = Color3.fromRGB(96, 190, 60) },
	[Enum.KeyCode.ButtonB] = { letter = "B", colour = Color3.fromRGB(232, 56, 56) },
	[Enum.KeyCode.ButtonX] = { letter = "X", colour = Color3.fromRGB(40, 125, 235) },
	[Enum.KeyCode.ButtonY] = { letter = "Y", colour = Color3.fromRGB(255, 196, 0) },
}
local PLAYSTATION: { [Enum.KeyCode]: { shape: string, colour: Color3 } } = {
	[Enum.KeyCode.ButtonA] = { shape = "cross", colour = Color3.fromRGB(124, 178, 240) },
	[Enum.KeyCode.ButtonB] = { shape = "circle", colour = Color3.fromRGB(255, 96, 96) },
	[Enum.KeyCode.ButtonX] = { shape = "square", colour = Color3.fromRGB(230, 140, 210) },
	[Enum.KeyCode.ButtonY] = { shape = "triangle", colour = Color3.fromRGB(64, 226, 160) },
}
local PS_BUTTON = Color3.fromRGB(28, 28, 36)
local LINE = 0.11 -- the symbols' line width, as a share of the button

function Glyph.isGamepad(): boolean
	local input = UserInputService.PreferredInput
	return input == Enum.PreferredInput.Gamepad or input == Enum.PreferredInput.MicroGamepad
end

-- Whether the controller is a PlayStation one (its A button is the cross).
function Glyph.isPlayStation(): boolean
	return UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross"
end

-- Calls `changed(isGamepad)` now and whenever the input changes.
function Glyph.watch(changed: (boolean) -> ()): RBXScriptConnection
	local connection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		changed(Glyph.isGamepad())
	end)
	changed(Glyph.isGamepad())
	return connection
end

local function piece(parent: Instance, colour: Color3, size: UDim2, position: UDim2, round: boolean): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = colour
	frame.BorderSizePixel = 0
	frame.ZIndex = 21
	if round then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = frame
	end
	frame.Parent = parent
	return frame
end

-- A straight bar from a to b, in the button's scale (the button is square).
local function bar(parent: Instance, colour: Color3, a: Vector2, b: Vector2)
	local d = b - a
	local frame = piece(
		parent,
		colour,
		UDim2.fromScale(d.Magnitude + LINE * 0.9, LINE),
		UDim2.fromScale((a.X + b.X) / 2, (a.Y + b.Y) / 2),
		false
	)
	frame.Rotation = math.deg(math.atan2(d.Y, d.X))
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
end

local MIDDLE = UDim2.fromScale(0.5, 0.5)

-- Draws `key`'s face button into `face` (a full-size frame over the picture).
local function drawFace(face: Frame, key: Enum.KeyCode, playStation: boolean)
	if playStation then
		local entry = PLAYSTATION[key]
		local colour = entry.colour
		piece(face, PS_BUTTON, UDim2.fromScale(1, 1), MIDDLE, true)
		if entry.shape == "circle" then
			piece(face, colour, UDim2.fromScale(0.56, 0.56), MIDDLE, true)
			piece(face, PS_BUTTON, UDim2.fromScale(0.56 - LINE * 2, 0.56 - LINE * 2), MIDDLE, true).ZIndex = 22
		elseif entry.shape == "square" then
			piece(face, colour, UDim2.fromScale(0.48, 0.48), MIDDLE, false)
			piece(face, PS_BUTTON, UDim2.fromScale(0.48 - LINE * 2, 0.48 - LINE * 2), MIDDLE, false).ZIndex = 22
		elseif entry.shape == "cross" then
			bar(face, colour, Vector2.new(0.3, 0.3), Vector2.new(0.7, 0.7))
			bar(face, colour, Vector2.new(0.3, 0.7), Vector2.new(0.7, 0.3))
		else
			local side = 0.54
			local r = side / math.sqrt(3)
			local top = Vector2.new(0.5, 0.53 - r)
			local leftPoint = Vector2.new(0.5 - side / 2, 0.53 + r / 2)
			local rightPoint = Vector2.new(0.5 + side / 2, 0.53 + r / 2)
			bar(face, colour, top, leftPoint)
			bar(face, colour, leftPoint, rightPoint)
			bar(face, colour, rightPoint, top)
		end
	else
		local entry = XBOX[key]
		piece(face, entry.colour, UDim2.fromScale(1, 1), MIDDLE, true)
		local letter = Instance.new("TextLabel")
		letter.AnchorPoint = Vector2.new(0.5, 0.5)
		letter.Position = UDim2.fromScale(0.5, 0.52)
		letter.Size = UDim2.fromScale(0.7, 0.7)
		letter.BackgroundTransparency = 1
		letter.FontFace = FONT
		letter.TextScaled = true
		letter.TextColor3 = WHITE
		letter.Text = entry.letter
		letter.ZIndex = 22
		local stroke = Instance.new("UIStroke")
		stroke.Color = INK
		stroke.Thickness = 1.5
		stroke.Parent = letter
		letter.Parent = face
	end
end

-- An ImageLabel of `key`'s button, under `parent`, seen only on a gamepad. `props` sets its size and place.
function Glyph.attach(parent: Instance, key: Enum.KeyCode, props: { [string]: any }): ImageLabel
	local image = Instance.new("ImageLabel")
	image.Name = "Glyph" .. key.Name
	image.BackgroundTransparency = 1
	image.ScaleType = Enum.ScaleType.Fit
	image.Active = false
	image.ZIndex = 20
	local isFace = XBOX[key] ~= nil
	if isFace or key.Name:sub(1, 4) == "DPad" then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = image
		-- An ink rim, so the button reads on any colour behind it.
		local rim = Instance.new("UIStroke")
		rim.Color = INK
		rim.Thickness = 2
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.Parent = image
	end
	if not isFace and key.Name:sub(1, 4) == "DPad" then
		-- The D-pad pictures are a thin white cross: a dark disc behind makes them read on any colour.
		image.BackgroundTransparency = 0.1
		image.BackgroundColor3 = INK
	end
	for name, value in props do
		(image :: any)[name] = value
	end
	local face: Frame? = nil
	local drawnFor: boolean? = nil
	image.Parent = parent
	local connection = Glyph.watch(function(on)
		image.Visible = on
		if not isFace then
			image.Image = UserInputService:GetImageForKeyCode(key)
			return
		end
		local playStation = Glyph.isPlayStation()
		if on and drawnFor ~= playStation then
			drawnFor = playStation
			if face then
				face:Destroy()
			end
			local made = Instance.new("Frame")
			made.Name = "Face"
			made.BackgroundTransparency = 1
			made.Size = UDim2.fromScale(1, 1)
			made.ZIndex = 21
			drawFace(made, key, playStation)
			made.Parent = image
			face = made
		end
	end)
	image.Destroying:Once(function()
		connection:Disconnect()
	end)
	return image
end

return Glyph

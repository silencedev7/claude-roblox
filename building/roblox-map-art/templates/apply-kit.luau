-- TEMPLATE from the roblox-map-art skill. Run in a TEST place with the Studio MCP execute_luau,
-- after building. Applies the map kit (ReplicatedStorage.Shared.MapKit) to every BasePart under
-- Workspace with a Kit attribute, and reports what is wrong. Change ROOT to limit it to one zone.
local ROOT = workspace
local MapKit = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("MapKit"))
local MaterialService = game:GetService("MaterialService")

local applied, unknown, untagged, missingVariant, badMaterial = 0, {}, 0, {}, {}
for _, part in ROOT:GetDescendants() do
	if not part:IsA("BasePart") or part:IsA("Terrain") then
		continue
	end
	local name = part:GetAttribute("Kit")
	if typeof(name) ~= "string" then
		-- Characters, tools and scripted parts are not map surfaces; only count plain map parts.
		if not part:FindFirstAncestorWhichIsA("Tool") and not part.Parent:FindFirstChildOfClass("Humanoid") then
			untagged += 1
		end
		continue
	end
	local entry = MapKit.resolve(name)
	if not entry then
		unknown[name] = (unknown[name] or 0) + 1
		continue
	end
	if entry.material then
		local ok, material = pcall(function()
			return (Enum.Material :: any)[entry.material]
		end)
		if ok then
			part.Material = material
		else
			badMaterial[entry.material] = true
		end
	end
	if entry.color then
		part.Color = Color3.fromHex(entry.color)
	end
	if entry.variant then
		if not MaterialService:FindFirstChild(entry.variant, true) then
			missingVariant[entry.variant] = true
		end
		part.MaterialVariant = entry.variant
	else
		part.MaterialVariant = ""
	end
	if entry.transparency then
		part.Transparency = entry.transparency
	end
	if entry.reflectance then
		part.Reflectance = entry.reflectance
	end
	applied += 1
end

local lines = { `applied the kit to {applied} parts` }
for name, count in unknown do
	table.insert(lines, `UNKNOWN kit name "{name}" on {count} parts: add it to MapKit or fix the attribute`)
end
for material in badMaterial do
	table.insert(lines, `UNKNOWN material "{material}" in MapKit: use an Enum.Material name`)
end
for variant in missingVariant do
	table.insert(lines, `MISSING MaterialVariant "{variant}" in MaterialService`)
end
if untagged > 0 then
	table.insert(lines, `{untagged} map parts have no Kit attribute: tag them`)
end
return table.concat(lines, "\n")

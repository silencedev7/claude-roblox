--!strict
-- One menu open at a time. Each menu registers how to close itself and calls Menus.opened when it opens;
-- every other menu then closes, and the menu-open swoosh plays.

-- No `game` when tests/Menus.test.luau runs this in Lune: no sound there.
local Sfx = if typeof(game) == "Instance" then require(game:GetService("ReplicatedStorage").Shared.Sfx) else nil

local closers: { [string]: () -> () } = {}
-- These call Menus.opened to close the menus, but are scenes, not menus: no swoosh.
local SILENT = { ThrowScene = true, EggOpen = true }

local Menus = {}

function Menus.register(name: string, close: () -> ())
	closers[name] = close
end

function Menus.opened(name: string)
	if Sfx and not SILENT[name] then
		Sfx.play("menu_open", nil, 0.05)
	end
	for other, close in closers do
		if other ~= name then
			close()
		end
	end
end

return Menus

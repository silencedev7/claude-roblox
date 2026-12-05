-- Claude Code hook: test places Claude makes are closed and deleted once it is done with them
-- (owner, 2026-11-27: "after claude is done with it, it deletes it ... and closes the window").
--   PostToolUse on Bash|PowerShell:  lune run .claude/hooks/studio-cleanup.luau record
--     Records each test place a command builds or opens (`tools/rebuild.ps1 <work>`,
--     `rojo build -o build-<work>.rbxl`, `tools/studio.ps1 open build-<work>.rbxl`) against this
--     session in .claude/test-places.json.
--   Stop and SessionEnd:              lune run .claude/hooks/studio-cleanup.luau clean
--     Runs `tools/studio.ps1 done <place>` for each place this session recorded: its window is closed
--     and the file deleted. Places other sessions made are left alone (they may still be testing).
-- Only build-<work>.rbxl(x) in the repo's top folder is ever touched, and studio.ps1 checks that
-- again (and that git does not track it). The owner's main place is the synced cloud place: its
-- window's title is its name, never a file path, so nothing here can match, close or delete it.

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local STATE = ".claude/test-places.json"
local PATTERN = "^build%-[%w_%.%-]+%.rbxlx?$"

local mode = process.args[1]
local ok, event = pcall(serde.decode, "json" :: "json", stdio.readToEnd())
if not ok or type(event) ~= "table" then
	process.exit(0)
end
local session = if type(event.session_id) == "string" then event.session_id else "unknown"

local function readState(): { [string]: string }
	if not fs.isFile(STATE) then
		return {}
	end
	local good, data = pcall(serde.decode, "json" :: "json", fs.readFile(STATE))
	return if good and type(data) == "table" then data else {}
end

local function writeState(state: { [string]: string })
	fs.writeFile(STATE, serde.encode("json" :: "json", state, true))
end

if mode == "record" then
	local input = if type(event.tool_input) == "table" then event.tool_input else {}
	local command = if type(input.command) == "string" then input.command else ""
	if
		not (
			command:find("rojo build", 1, true)
			or command:find("studio.ps1", 1, true)
			or command:find("rebuild.ps1", 1, true)
		)
	then
		process.exit(0)
	end
	local state = readState()
	local changed = false
	-- `tools/rebuild.ps1 <work>` (also with -Name) makes and opens build-<work>.rbxl. The command
	-- never spells that file name, so it is worked out here.
	local plain = command:gsub("%-[Nn]ame%s+", "")
	for work in plain:gmatch("rebuild%.ps1[\"']?%s+[\"']?([a-z0-9][a-z0-9%-]*)") do
		local name = "build-" .. work .. ".rbxl"
		if state[name] ~= session then
			state[name] = session
			changed = true
		end
	end
	-- A place name standing alone or after ./ or .\ (so another folder's build file is never taken
	-- for one in this repo).
	for lead, name in (" " .. command):gmatch("([%s\"'=]%.?[/\\]?)(build%-[%w_%.%-]+%.rbxlx?)") do
		if name:match(PATTERN) and (#lead == 1 or lead:sub(2, 2) == ".") and state[name] ~= session then
			state[name] = session
			changed = true
		end
	end
	if changed then
		writeState(state)
	end
	process.exit(0)
end

if mode ~= "clean" then
	process.exit(0)
end

local state = readState()
local left = {}
local failed = {}
for name, owner in state do
	if owner ~= session then
		left[name] = owner
		continue
	end
	if not name:match(PATTERN) then
		continue
	end
	local ran, result = pcall(
		process.exec,
		"powershell",
		{ "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "tools/studio.ps1", "done", name }
	)
	if not ran or not result.ok then
		left[name] = owner
		local why = if ran then (result.stdout .. result.stderr) else tostring(result)
		table.insert(failed, name .. ": " .. why:gsub("%s+$", ""))
	end
end
writeState(left)
if #failed > 0 then
	stdio.ewrite("studio-cleanup: could not close or delete " .. table.concat(failed, "; ") .. "\n")
end
process.exit(0)

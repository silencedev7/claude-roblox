-- Claude Code hook (L-186): everything Claude does in Roblox Studio (testing, viewing, capturing,
-- reading or changing a place) happens in a Studio window of its own, opened on a test place built
-- from this folder. Never in the owner's main window (the synced cloud place) or any other window.
--   PostToolUse on list_roblox_studios:  lune run .claude/hooks/studio-check.luau list
--     Records each listed window in .claude/studio-windows.json as "main" (persistedToCloud), "own"
--     (its file is a test place build-<work>.rbxl in this folder) or "other" (any other place file).
--   PreToolUse on the Studio MCP:         lune run .claude/hooks/studio-check.luau guard
--     Refuses a call unless its studio_id is a recorded "own" window. Tools that do not touch a place
--     (listing windows, skills, docs, Open Cloud) are let through. Exit code 2 sends the reason back.
--     One exception: a Server execute_luau in the main window that gives the owner bonuses they asked
--     for, its first line quoting their latest message (see grantedBonus below).

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local STATE = ".claude/studio-windows.json"
local PREFIX = "mcp__Roblox_Studio__"

-- Tools that do not look at or change the place in a window, so any studio_id will do.
local NO_WINDOW_TOOLS = {
	list_roblox_studios = true,
	list_roblox_skills = true,
	get_roblox_skill = true,
	create_skill = true,
	edit_skill = true,
	http_get = true,
	open_cloud_invoke = true,
	wait_job_finished = true,
	submit_feedback = true,
}
-- A test place: build-<work>.rbxl, the name tools/rebuild.ps1 gives it.
local TEST_PLACE = "^build%-[%w_%.%-]+%.rbxlx?$"

local mode = process.args[1]
local ok, event = pcall(serde.decode, "json" :: "json", stdio.readToEnd())
if not ok or type(event) ~= "table" then
	process.exit(0)
end
local toolName = event.tool_name
if type(toolName) ~= "string" or toolName:sub(1, #PREFIX) ~= PREFIX then
	process.exit(0)
end
local short = toolName:sub(#PREFIX + 1)

local function readState(): { [string]: string }
	if not fs.isFile(STATE) then
		return {}
	end
	local good, data = pcall(serde.decode, "json" :: "json", fs.readFile(STATE))
	return if good and type(data) == "table" then data else {}
end

-- Finds the listing's `studios` array wherever the MCP result put its text.
local function findStudios(value: any): { any }?
	if type(value) == "string" then
		if value:find("studios", 1, true) then
			local good, data = pcall(serde.decode, "json" :: "json", value)
			if good then
				return findStudios(data)
			end
		end
		return nil
	elseif type(value) == "table" then
		if type(value.studios) == "table" then
			return value.studios
		end
		for _, child in value do
			local found = findStudios(child)
			if found then
				return found
			end
		end
	end
	return nil
end

if mode == "list" then
	if short ~= "list_roblox_studios" then
		process.exit(0)
	end
	local studios = findStudios(event.tool_response)
	if not studios then
		process.exit(0)
	end
	-- Ids change each time a window opens, so the listing replaces what was recorded.
	local state = {}
	for _, studio in studios do
		if type(studio) == "table" and type(studio.id) == "string" then
			local file = if type(studio.file) == "string" then studio.file:match("[^/\\]+$") else nil
			state[studio.id] = if studio.persistedToCloud == true
				then "main"
				elseif file ~= nil and file:match(TEST_PLACE) ~= nil and fs.isFile(file) then "own"
				else "other"
		end
	end
	fs.writeFile(STATE, serde.encode("json" :: "json", state, true))
	process.exit(0)
end

if mode ~= "guard" then
	process.exit(0)
end
local input = if type(event.tool_input) == "table" then event.tool_input else {}
if NO_WINDOW_TOOLS[short] then
	process.exit(0)
end

local id = input.studio_id
local kind = if type(id) == "string" then readState()[id] else nil
if kind == "own" then
	process.exit(0)
end

-- The owner's latest typed message, from the transcript (tool results and meta entries skipped).
local function latestPrompt(): string?
	local path = event.transcript_path
	if type(path) ~= "string" or not fs.isFile(path) then
		return nil
	end
	local latest: string? = nil
	for line in fs.readFile(path):gmatch("[^\n]+") do
		local good, entry = pcall(serde.decode, "json" :: "json", line)
		if not good or type(entry) ~= "table" or entry.type ~= "user" or entry.isMeta then
			continue
		end
		local content = type(entry.message) == "table" and entry.message.content
		if type(content) == "string" then
			latest = content
		elseif type(content) == "table" then
			local text = {}
			local isResult = false
			for _, block in content do
				if type(block) == "table" and block.type == "tool_result" then
					isResult = true
				elseif type(block) == "table" and block.type == "text" and type(block.text) == "string" then
					table.insert(text, block.text)
				end
			end
			if not isResult and #text > 0 then
				latest = table.concat(text, "\n")
			end
		end
	end
	return latest
end

-- The one exception (owner, 2026-11-26): giving the owner bonuses in their own running playtest when
-- they ask for it. Only execute_luau on the Server, and only when the code's first line is
--   -- owner-request: "<words copied exactly from the owner's latest message>"
-- with at least 12 characters quoted, which the hook finds in that message. Never play, captures,
-- input or the Client.
local function grantedBonus(): boolean
	if kind ~= "main" or short ~= "execute_luau" or input.datamodel_type ~= "Server" then
		return false
	end
	local code = if type(input.code) == "string" then input.code else ""
	local quote = code:match('^%s*%-%-%s*owner%-request:%s*"([^\n]+)"%s*\n')
	if quote == nil or #quote < 12 then
		return false
	end
	local prompt = latestPrompt()
	local function squash(s: string): string
		return s:lower():gsub("%s+", " ")
	end
	return prompt ~= nil and squash(prompt):find(squash(quote), 1, true) ~= nil
end
if grantedBonus() then
	process.exit(0)
end

local why = if kind == "main"
	then "this studio_id is the owner's MAIN window (the synced cloud place)."
	elseif kind == "other" then "this studio_id is a window Claude did not open (not a build-<work>.rbxl test place of this folder)."
	else "this studio_id is not a window recorded as Claude's own (call list_roblox_studios first)."
stdio.ewrite(
	"Refused (L-186): "
		.. why
		.. " Everything Claude does in Studio (testing, viewing, capturing, reading or changing a place) "
		.. "goes in a SEPARATE Studio window of its own: `powershell -File tools/rebuild.ps1 <work>` "
		.. "builds build-<work>.rbxl from this folder and opens it; then call list_roblox_studios and use "
		.. "the id whose `file` is that build. When the work is checked, run "
		.. "`powershell -File tools/studio.ps1 done build-<work>.rbxl` to close the window and delete the "
		.. "test place. Never use the owner's main window, even when it is already in Play, and never a "
		.. "window you did not open. Only exception: when the owner's "
		.. "latest message asks for bonuses in their current playtest, a Server execute_luau whose first "
		.. 'line is `-- owner-request: "<12+ characters copied exactly from that message>"`.\n'
)
process.exit(2)

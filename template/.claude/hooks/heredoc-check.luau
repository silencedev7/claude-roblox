-- Claude Code PreToolUse hook (L-089): refuses a Bash command whose heredoc body holds an apostrophe.
-- Run by `.claude/settings.json` on the Bash tool as: lune run .claude/hooks/heredoc-check.luau
-- The shell tool fails on such a heredoc with "unexpected EOF while looking for matching `''" and
-- writes nothing, even when the delimiter is quoted (<<'EOF'). Exit code 2 sends the reason back.

local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local ok, event = pcall(serde.decode, "json" :: "json", stdio.readToEnd())
if not ok or type(event) ~= "table" then
	process.exit(0)
end
local toolInput = event.tool_input
local command = if type(toolInput) == "table" then toolInput.command else nil
if type(command) ~= "string" then
	process.exit(0)
end

-- Each heredoc: `<<`, an optional `-`, then a word, perhaps quoted; its body runs from the next line to
-- the line that is only that word.
local function bodyHasApostrophe(): boolean
	local from = 1
	while true do
		local at, finish, word = command:find("<<%-?%s*['\"]?([%w_]+)['\"]?", from)
		if not at then
			return false
		end
		local bodyStart = command:find("\n", finish :: number, true)
		if not bodyStart then
			return false
		end
		local close = command:find("\n%s*" .. word .. "%s*\n", bodyStart)
			or command:find("\n%s*" .. word .. "%s*$", bodyStart)
		local body = command:sub(bodyStart, close or #command)
		if body:find("'", 1, true) then
			return true
		end
		from = close or #command
	end
end

if bodyHasApostrophe() then
	stdio.ewrite(
		"Refused (L-089): this heredoc's body holds an apostrophe, which makes the shell tool fail with "
			.. '"unexpected EOF" and write nothing. Write the file (or the edit script) with the Write tool, '
			.. "into the scratchpad if it is a script, and run it from there. A Python script that writes a "
			.. ".luau file opens it with newline='' (L-143), or Windows line endings fail the format check.\n"
	)
	process.exit(2)
end
process.exit(0)

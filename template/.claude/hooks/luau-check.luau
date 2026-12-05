-- Claude Code PostToolUse hook: formats and lints the Luau file that was just edited.
-- Run by `.claude/settings.json` as: lune run .claude/hooks/luau-check.luau
-- Exit code 2 sends the lint output back to Claude so it fixes the file.
-- When the formatter changed the file, Claude is told in one line, so its next edit does not
-- fail on text that is no longer there (a failed edit costs a re-read of the whole file).

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

-- Lint output beyond this many lines is cut: the first problems are enough to act on,
-- and the hook runs again after the fix.
local MAX_LINT_LINES = 40

local ok, event = pcall(serde.decode, "json" :: "json", stdio.readToEnd())
if not ok or type(event) ~= "table" then
	process.exit(0)
end

local toolInput = event.tool_input
local path = if type(toolInput) == "table" then toolInput.file_path else nil
if type(path) ~= "string" then
	process.exit(0)
end
if not (path:match("%.luau$") or path:match("%.lua$")) then
	process.exit(0)
end
if not fs.isFile(path) then
	process.exit(0)
end

local cwd = process.env.CLAUDE_PROJECT_DIR or process.cwd

local function run(program: string, args: { string })
	local ran, result = pcall(process.exec, program, args, { cwd = cwd })
	if not ran then
		-- The tool is not installed: say so once, but do not block the edit.
		stdio.ewrite(`luau-check: could not run {program} (is it in rokit.toml?)\n`)
		return nil
	end
	return result
end

local function read(): string?
	local readOk, text = pcall(fs.readFile, path)
	return if readOk then text else nil
end

local before = read()
run("stylua", { path })
local reformatted = before ~= nil and read() ~= before

local lint = run("selene", { path })
if lint and not lint.ok then
	local lines = {}
	for line in (lint.stdout .. lint.stderr):gmatch("[^\r\n]+") do
		table.insert(lines, line)
	end
	local total = #lines
	if total > MAX_LINT_LINES then
		lines = table.move(lines, 1, MAX_LINT_LINES, 1, {})
		table.insert(lines, `... {total - MAX_LINT_LINES} more lines. Fix these first; the hook runs again.`)
	end
	if reformatted then
		table.insert(lines, "StyLua also reformatted this file: read it again before editing it.")
	end
	stdio.ewrite(table.concat(lines, "\n") .. "\n")
	process.exit(2)
end

if reformatted then
	stdio.write(serde.encode("json", {
		hookSpecificOutput = {
			hookEventName = "PostToolUse",
			additionalContext = "StyLua reformatted this file after your edit, so its text differs from what you wrote. Read the part you are about to change before editing it again.",
		},
	}))
end

process.exit(0)

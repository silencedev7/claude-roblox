// SessionStart hook: turn caveman mode and ponytail mode on at the start of every session in this
// project (also after /clear, resume and compaction). It sends each skill's text to Claude, so no
// /caveman or /ponytail is needed. "stop caveman" or "stop ponytail" turns one off for that session;
// "normal mode" turns both off.
const fs = require("fs");
const path = require("path");

// In a game the skills sit next to this hook, in .claude/skills. In the setup folder this hook is
// template/.claude/hooks/modes-on.js and the skills are in always-on/.
const skillsDirs = [path.join(__dirname, "..", "skills"), path.join(__dirname, "..", "..", "..", "always-on")];

function skillText(name) {
  for (const dir of skillsDirs) {
    try {
      const text = fs.readFileSync(path.join(dir, name, "SKILL.md"), "utf8");
      return text.replace(/^---[\s\S]*?\n---\s*\n/, ""); // drop the frontmatter
    } catch {}
  }
  return null; // skill missing: leave that mode off
}

const parts = [];

const caveman = skillText("caveman");
if (caveman) {
  parts.push(
    "Caveman mode: caveman\n" +
      "Caveman mode is on from the start of this session (project hook), as if the user had typed /caveman. " +
      'Follow the caveman skill below in every reply until the user says "stop caveman" or "normal mode".\n\n' +
      caveman
  );
}

const ponytail = skillText("ponytail");
if (ponytail) {
  parts.push(
    "Ponytail mode: full\n" +
      "Ponytail mode is on from the start of this session (project hook), as if the user had typed /ponytail. " +
      'Follow the ponytail skill below on every task until the user says "stop ponytail" or "normal mode". ' +
      "Where caveman and ponytail both give reply rules, the shorter reply wins.\n\n" +
      ponytail
  );
}

if (parts.length === 0) return;

process.stdout.write(
  JSON.stringify({
    hookSpecificOutput: {
      hookEventName: "SessionStart",
      additionalContext: parts.join("\n\n---\n\n"),
    },
  })
);

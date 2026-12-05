// Creates a Roblox game folder from this setup, or updates one after the setup changes.
//
//   node setup-game.js new <game folder> "<Game Name>"
//   node setup-game.js update <game folder>
//   node setup-game.js test                 (self-check in a temp folder)
//
// new:    the folder must not exist, or hold only .git. Copies template/ (with {{GAME_NAME}} filled
//         in), writes GAME.md from the new-game-setup skill's template, then does everything update does.
// update: replaces only what the setup owns: every skill in .claude/skills that came from here, the
//         hooks and rules in template/.claude, tools/, and the setup's parts of .claude/settings.json.
//         It never touches the game's own files (CLAUDE.md, GAME.md, src/, plan/, references/ and the
//         rest), and never removes a skill the game added itself.
// Neither command commits: the caller does.
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const SETUP = __dirname;
const TEMPLATE = path.join(SETUP, "template");
const GAME_TEMPLATE = path.join(SETUP, "game-creation", "new-game-setup", "references", "GAME-template.md");
const MANAGED = [".claude/hooks", ".claude/rules", "tools"]; // copied fresh from template/ on every update
const VERSION_FILE = ".claude/setup-version.json";
const TEXT = /\.(md|json|luau|lua|js|ps1|toml|txt)$/i;

// Skills are folders with a SKILL.md one level inside a group folder (animations/, ui/, ...).
// modelling/references has no SKILL.md but is shared by the modelling skills as ../references.
function findSkills() {
  const found = new Map();
  for (const g of fs.readdirSync(SETUP, { withFileTypes: true })) {
    if (!g.isDirectory() || g.name.startsWith(".") || g.name === "template") continue;
    for (const s of fs.readdirSync(path.join(SETUP, g.name), { withFileTypes: true })) {
      const src = path.join(SETUP, g.name, s.name);
      if (!s.isDirectory()) continue;
      if (!fs.existsSync(path.join(src, "SKILL.md")) && !(g.name === "modelling" && s.name === "references")) continue;
      if (found.has(s.name)) throw new Error(`Two skills are named ${s.name}: ${found.get(s.name)} and ${src}`);
      found.set(s.name, src);
    }
  }
  return found;
}

function copyTree(src, dst, name) {
  fs.mkdirSync(dst, { recursive: true });
  for (const e of fs.readdirSync(src, { withFileTypes: true })) {
    const s = path.join(src, e.name);
    const d = path.join(dst, e.name);
    if (e.isDirectory()) copyTree(s, d, name);
    else if (name && TEXT.test(e.name)) fs.writeFileSync(d, fs.readFileSync(s, "utf8").split("{{GAME_NAME}}").join(name));
    else fs.copyFileSync(s, d);
  }
}

function setupCommit() {
  try {
    return execFileSync("git", ["rev-parse", "--short", "HEAD"], { cwd: SETUP, encoding: "utf8" }).trim();
  } catch {
    return "unknown";
  }
}

function update(game) {
  const done = [];
  const versionPath = path.join(game, VERSION_FILE);
  const before = fs.existsSync(versionPath) ? JSON.parse(fs.readFileSync(versionPath, "utf8")) : { skills: [] };

  // Skills: replace each one whole, so files removed from a skill go too. Remove skills this setup
  // installed before but no longer has. Skills the game added itself are left alone.
  const skills = findSkills();
  const skillsDir = path.join(game, ".claude", "skills");
  fs.mkdirSync(skillsDir, { recursive: true });
  for (const old of before.skills) {
    if (!skills.has(old)) {
      fs.rmSync(path.join(skillsDir, old), { recursive: true, force: true });
      done.push(`removed skill ${old} (no longer in the setup)`);
    }
  }
  for (const [name, src] of skills) {
    const dst = path.join(skillsDir, name);
    fs.rmSync(dst, { recursive: true, force: true });
    copyTree(src, dst);
  }
  done.push(`copied ${skills.size} skill folders into .claude/skills`);

  // Hooks, rules and tools: replace the setup's files, keep any extra files the game added.
  for (const rel of MANAGED) copyTree(path.join(TEMPLATE, rel), path.join(game, rel));
  done.push(`copied ${MANAGED.join(", ")}`);

  // settings.json: the setup's hooks, env and permissions, plus any permission the game added.
  const settingsPath = path.join(game, ".claude", "settings.json");
  const mine = JSON.parse(fs.readFileSync(path.join(TEMPLATE, ".claude", "settings.json"), "utf8"));
  const theirs = fs.existsSync(settingsPath) ? JSON.parse(fs.readFileSync(settingsPath, "utf8")) : {};
  // The shared sound library is sound-library/ in this setup (not in git); sfx-library finds it by this.
  mine.env = { ...mine.env, ROBLOX_SOUND_LIBRARY: path.join(SETUP, "sound-library") };
  const merged = { ...theirs, ...mine, env: { ...(theirs.env || {}), ...mine.env } };
  merged.permissions = { ...(theirs.permissions || {}), ...mine.permissions };
  for (const kind of ["allow", "deny", "ask"]) {
    const all = [...(mine.permissions[kind] || []), ...((theirs.permissions || {})[kind] || [])];
    if (all.length) merged.permissions[kind] = [...new Set(all)];
  }
  fs.writeFileSync(settingsPath, JSON.stringify(merged, null, 2) + "\n");
  done.push("updated .claude/settings.json (game's own permissions kept)");

  // A game made before a template file existed gets that file, if it is missing. Never overwritten.
  for (const rel of [".mcp.json", "rokit.toml", "selene.toml", "stylua.toml"]) {
    const dst = path.join(game, rel);
    if (!fs.existsSync(dst)) {
      fs.copyFileSync(path.join(TEMPLATE, rel), dst);
      done.push(`added ${rel}`);
    }
  }

  // The references layout, plans and concepts folders: anything missing is added; existing files and
  // folders (and the game's own references) are never changed. Old flat folders are left for the
  // game-references skill to sort with the owner.
  let added = 0;
  const addMissing = (rel) => {
    const src = path.join(TEMPLATE, rel);
    const dst = path.join(game, rel);
    if (fs.statSync(src).isDirectory()) {
      if (!fs.existsSync(dst)) fs.mkdirSync(dst, { recursive: true });
      for (const e of fs.readdirSync(src)) addMissing(path.join(rel, e));
    } else if (!fs.existsSync(dst)) {
      const text = fs.readFileSync(src, "utf8");
      const name = path.basename(game);
      fs.mkdirSync(path.dirname(dst), { recursive: true });
      fs.writeFileSync(dst, text.split("{{GAME_NAME}}").join(name));
      added++;
    }
  };
  for (const rel of ["references", "concepts", "recordings", "plan/approvals.md"]) addMissing(rel);
  if (added) done.push(`added ${added} missing reference, concept and plan files`);

  // Files the hooks write, and reference clips, stay out of git, also in games made before them.
  const ignorePath = path.join(game, ".gitignore");
  const ignore = fs.existsSync(ignorePath) ? fs.readFileSync(ignorePath, "utf8") : "";
  const wantIgnored = fs
    .readFileSync(path.join(TEMPLATE, ".gitignore"), "utf8")
    .split(/\r?\n/)
    .filter((l) => l.startsWith(".claude/skill-state.json") || l.startsWith("references/") || l.startsWith("recordings/"));
  const missing = wantIgnored.filter((l) => !ignore.split(/\r?\n/).includes(l));
  if (missing.length) {
    fs.writeFileSync(ignorePath, ignore + (ignore && !ignore.endsWith("\n") ? "\n" : "") + missing.join("\n") + "\n");
    done.push(`added ${missing.join(", ")} to .gitignore`);
  }

  fs.writeFileSync(
    versionPath,
    JSON.stringify({ setup: setupCommit(), updated: new Date().toISOString(), skills: [...skills.keys()].sort() }, null, 2) + "\n"
  );
  done.push(`recorded setup version in ${VERSION_FILE}`);
  return done;
}

function create(game, name) {
  name = (name || "").trim();
  if (!name) throw new Error('Give the game a name: node setup-game.js new <folder> "<Game Name>"');
  if (/[<>:"/\\|?*{}]/.test(name)) throw new Error('A game name cannot contain < > : " / \\ | ? * { }');
  if (fs.existsSync(game)) {
    const extra = fs.readdirSync(game).filter((f) => f !== ".git");
    if (extra.length) throw new Error(`${game} already has files in it (${extra.slice(0, 3).join(", ")}). Use "update" for an existing game.`);
  }
  copyTree(TEMPLATE, game, name);
  const gameMd = fs.readFileSync(GAME_TEMPLATE, "utf8").replace("<Game name>", name);
  fs.writeFileSync(path.join(game, "GAME.md"), gameMd);
  return ["copied template/ and wrote GAME.md", ...update(game)];
}

function selfTest() {
  const assert = require("assert");
  const os = require("os");
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "setup-game-"));
  const game = path.join(tmp, "Test Game");
  try {
    create(game, "Test Game");
    const has = (rel) => fs.existsSync(path.join(game, rel));
    for (const rel of ["CLAUDE.md", "GAME.md", "default.project.json", ".claude/settings.json", ".claude/rules/game-work.md",
      ".claude/hooks/skill-router.js", ".claude/skills/roblox-player-animations/SKILL.md", ".claude/skills/references",
      ".claude/skills/caveman/SKILL.md", ".claude/skills/roblox-lessons/references/ui.md", ".claude/skills/sfx-library/scripts/audition.py","tools/rebuild.ps1", "tools/LayoutCheck.luau", "plan/roadmap.md", "plan/approvals.md", "concepts", "references/INDEX.md", VERSION_FILE]) {
      assert.ok(has(rel), `missing ${rel}`);
    }
    assert.ok(fs.readFileSync(path.join(game, "default.project.json"), "utf8").includes('"name": "Test Game"'));
    assert.ok(fs.readFileSync(path.join(game, "GAME.md"), "utf8").startsWith("# Test Game"));
    assert.ok(!fs.readFileSync(path.join(game, "CLAUDE.md"), "utf8").includes("{{GAME_NAME}}"));
    assert.throws(() => create(game, "Test Game"), /already has files/);

    // Update keeps the game's own work, its own skill and its own permission, and removes a dropped skill.
    fs.writeFileSync(path.join(game, "GAME.md"), "# mine\n");
    fs.mkdirSync(path.join(game, ".claude/skills/my-own-skill"));
    const v = JSON.parse(fs.readFileSync(path.join(game, VERSION_FILE), "utf8"));
    v.skills.push("old-dropped-skill");
    fs.writeFileSync(path.join(game, VERSION_FILE), JSON.stringify(v));
    fs.mkdirSync(path.join(game, ".claude/skills/old-dropped-skill"));
    const s = JSON.parse(fs.readFileSync(path.join(game, ".claude/settings.json"), "utf8"));
    s.permissions.allow.push("Bash(my-tool *)");
    fs.writeFileSync(path.join(game, ".claude/settings.json"), JSON.stringify(s));
    update(game);
    assert.equal(fs.readFileSync(path.join(game, "GAME.md"), "utf8"), "# mine\n");
    assert.ok(has(".claude/skills/my-own-skill"));
    assert.ok(!has(".claude/skills/old-dropped-skill"));
    const s2 = JSON.parse(fs.readFileSync(path.join(game, ".claude/settings.json"), "utf8"));
    assert.ok(s2.permissions.allow.includes("Bash(my-tool *)"));
    assert.ok(s2.permissions.deny.includes("Agent"));
    assert.ok(s2.hooks.SessionStart);
    assert.equal(s2.env.ROBLOX_SOUND_LIBRARY, path.join(SETUP, "sound-library"));

    // An older game: no new reference folders, its own index and an old flat folder, an old .gitignore.
    const old = path.join(tmp, "Old Game");
    fs.mkdirSync(path.join(old, "references", "thumbnails"), { recursive: true });
    fs.writeFileSync(path.join(old, "references", "INDEX.md"), "# my old index\n");
    fs.writeFileSync(path.join(old, "references", "thumbnails", "a.png"), "x");
    fs.writeFileSync(path.join(old, "default.project.json"), "{}");
    fs.writeFileSync(path.join(old, ".gitignore"), "*.rbxl\n");
    update(old);
    const oldHas = (rel) => fs.existsSync(path.join(old, rel));
    assert.equal(fs.readFileSync(path.join(old, "references", "INDEX.md"), "utf8"), "# my old index\n", "own index kept");
    assert.ok(oldHas("references/thumbnails/a.png"), "old files kept");
    for (const rel of ["references/ui/shop", "references/ui/INDEX.md", "references/_inbox", "plan/approvals.md", "concepts", "recordings/INDEX.md"]) {
      assert.ok(oldHas(rel), `older game gets ${rel}`);
    }
    assert.ok(!fs.readFileSync(path.join(old, "references", "ui", "INDEX.md"), "utf8").includes("{{GAME_NAME}}"));
    const gi = fs.readFileSync(path.join(old, ".gitignore"), "utf8");
    assert.ok(gi.includes("references/**/*.mp4") && gi.includes("recordings/**/*.mp4") && gi.includes(".claude/skill-state.json") && gi.startsWith("*.rbxl"));
    update(old);
    assert.equal(fs.readFileSync(path.join(old, ".gitignore"), "utf8"), gi, "a second update adds nothing twice");
    assert.ok(has("references/models/animals-pets/.gitkeep") && has("references/own-art/sketches/.gitkeep"));

    console.log(`setup-game: all checks passed (${findSkills().size} skill folders)`);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
}

const [cmd, folder, name] = process.argv.slice(2);
try {
  if (cmd === "test") selfTest();
  else if (cmd === "new" && folder) console.log(create(path.resolve(folder), name).map((l) => "- " + l).join("\n"));
  else if (cmd === "update" && folder) {
    const game = path.resolve(folder);
    if (!fs.existsSync(path.join(game, "default.project.json")) && !fs.existsSync(path.join(game, ".claude")))
      throw new Error(`${game} does not look like a game folder (no default.project.json or .claude).`);
    console.log(update(game).map((l) => "- " + l).join("\n"));
  } else {
    console.error('Usage:\n  node setup-game.js new <folder> "<Game Name>"\n  node setup-game.js update <folder>\n  node setup-game.js test');
    process.exit(1);
  }
} catch (e) {
  console.error(e.message);
  process.exit(1);
}

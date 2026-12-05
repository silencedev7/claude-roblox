// Skill routing for Roblox game work. One file, three jobs:
//
//   UserPromptSubmit (no argument): reads the prompt, names the skills for each area of work it
//     touches, and records the required ones for this session in .claude/skill-state.json.
//   PreToolUse on Skill (--mark): records each skill Claude loads.
//   PreToolUse on edits (--guard): blocks Edit/Write and Studio or Blender changes until at least
//     one skill from every required area has been loaded since the prompt. Reading is never blocked.
//
// The table in .claude/rules/game-work.md gives the same advice for combined tasks.
//   Self-check: node skill-router.js --test
const fs = require("fs");
const path = require("path");

// Each area: a test for the prompt, the skills (most important first), whether it is required
// (edits are blocked until one of its skills is loaded) and a short note.
// Optional areas are too broad to enforce (almost every prompt says "make" or "fix").
const AREAS = [
  {
    name: "new game or game plan",
    test: /\b(new game|set ?up (this|the) game|(no|an?) (game )?idea|ideas? for (a|my|the) game|game\.md|what (should|do) (i|we) (build|do|make) next|next step|which stage|ready (for|to) (release|launch|publish)|mvp|prototype)\b/i,
    skills: ["new-game-setup", "game-creation"],
    required: true,
    note: "new-game-setup when GAME.md has empty or OPEN items the task needs; game-creation for stages and exit tests",
  },
  {
    name: "UI",
    test: /\b(ui|gui|hud|menus?|buttons?|screens?|pop-?ups?|frames?|(text|image)?labels?|textbox(es)?|icons?|(health|progress|xp|exp|loading|stamina|mana) ?bars?|counters?|displays?|notifications?|toasts?|banners?|tooltips?|inventory|backpack|hotbar|tabs?|scrolling ?frames?|(billboard|surface|screen) ?guis?|layouts?|tweens?|tweening|timers?|countdowns?|dialog(ue)?s?|(loading|title|start|end|death|win|lose) screen|main menu|settings|text( size| colou?r| font)?|fonts?|shows? (on|at) (the )?(top|bottom|screen|side)|on[\s-]?screen|leaderboard (ui|board|display))\b/i,
    skills: ["roblox-ui-first-pass", "roblox-controller-menus", "roblox-ui", "game-ui-ux"],
    required: true,
    note: "roblox-ui-first-pass before building something new (references, mock-ups, the look); roblox-controller-menus for every menu, popup or button; roblox-ui to build it; game-ui-ux for layout",
  },
  {
    name: "input and controls",
    test: /\b(inputs?|controls?|controllers?|gamepads?|console|xbox|playstation|ps[45]|tv remote|touch|mobile buttons?|key ?binds?|keybinds?|keyboard|mouse|clicks?|tap|thumbstick|cross[\s-]?platform|proximity ?prompts?|press(es)? [a-z]\b|hold [a-z]\b|click ?detectors?|hotkeys?|shift ?lock|sprint key)\b/i,
    skills: ["roblox-input", "roblox-controller-menus", "roblox-ui"],
    required: true,
    note: "roblox-input for binds, touch and gamepad actions and prompts; roblox-controller-menus when a menu is involved",
  },
  {
    name: "player character and movement",
    test: /\b(characters?|humanoids?|walk ?speed|jump ?(power|height)|run(s|ning)? faster|speed boost|sprint\w*|double[\s-]?jump|dash(es|ing)?|wall[\s-]?jump|crouch\w*|respawn\w*|spawn ?points?|health|heal\w*|die|dies|death|kill ?bricks?|lava|morphs?|avatars?|r6|r15|first[\s-]?person|camera)\b/i,
    skills: ["roblox-characters", "roblox-input", "game-feel"],
    required: true,
    note: "",
  },
  {
    name: "tools, weapons and combat",
    test: /\b(tools?|swords?|guns?|weapons?|blasters?|bows?|arrows?|combat|fight\w*|hitbox(es)?|damage|attacks?|melee|ranged|punch\w*|kick\w*|abilit(y|ies)|skills? (move|attack)|cooldowns?|pvp)\b/i,
    skills: ["roblox-networking", "roblox-physics", "roblox-characters", "game-feel", "roblox-vfx"],
    required: true,
    note: "the server decides hits and damage; the client only shows them",
  },
  {
    name: "character animation",
    test: /\b(animat\w*|walk cycle|idle|emotes?|dances?|dancing|keyframes?|rig(s|ged|ging)?|mocap|mixamo|poses?|(swing|throw|attack|punch|jump|run|walk) animation)\b/i,
    skills: ["roblox-player-animations", "roblox-object-animations", "roblox-animation-playback", "animate-roblox-characters", "roblox-characters"],
    required: true,
    note: "roblox-player-animations to make or change a character animation (spec, Blender, GIF approval, ship); roblox-object-animations when an object moves (a gun flip, a door, a spinning pickup); roblox-animation-playback when one does not play or blend. UI motion (tweens) is not character animation",
  },
  {
    name: "object animation",
    test: /\b(flip(s|ped|ping)?|twirl\w*|spin(s|ning)?|bob(s|bing|ble)?|wobbl\w*|viewmodels?|first[\s-]?person (arms|gun|weapon|view)|reload\w*|inspect(ing)? (the )?(gun|weapon|sword)|equip (animation|flourish)|(door|chest|lid|gate|lever|drawbridge|trap ?door|hatch)e?s? (that )?(open|opens|opening|close|closes|swing|swings|slide|slides)|open(s|ing)? (the|a) (door|chest|lid|gate|trap ?door)|(gun|weapon|sword|tool|item|object|coin|pickup|egg|crate) (animation|flip|spin|twirl|motion|flourish)|animate (the|a|an) (gun|weapon|sword|tool|door|chest|lid|object|item|coin|pickup|egg|crate))\b/i,
    skills: ["roblox-object-animations"],
    required: true,
    note: "route A (keyed with the character through a Motor6D) when the hand must follow, route B (ObjectMotion on the client) for simple or world motion, route C for a first-person viewmodel; spec and video approved first",
  },
  {
    name: "reward or unlock moment",
    test: /\b(unlock(s|ed|ing)?|rewards?|hatch(es|ing)?|reveal(s|ed|ing)?|cut[\s-]?scenes?|level[\s-]?ups?|rebirth\w*|prestige|celebrat\w*|confetti|fanfare|claim(s|ed|ing)?|chests?|gacha|spin(s| the wheel)|juice|juicy|satisfying|cooler|feel(s)? (flat|weak|boring))\b/i,
    skills: ["roblox-hero-moments", "game-feel", "roblox-vfx", "roblox-ui", "sfx-library"],
    required: true,
    note: "roblox-hero-moments first: reference, beat sheet and rarity ladder agreed before building; review it as video",
  },
  {
    name: "visual effects",
    test: /\b(vfx|visual effects?|(hit|impact|spawn|death|pickup|sparkle|glow|fire|magic) effects?|particles?|beams?|trails?|explosions?|explode\w*|sparkles?|sparks?|auras?|glow\w*|slash(es)?|smoke|flames?|fire ?balls?|shockwaves?|lightning|highlights?|flash(es|ing)?|camera shake|screen shake)\b/i,
    skills: ["roblox-vfx", "game-feel"],
    required: true,
    note: "",
  },
  {
    name: "sound",
    test: /\b(sfx|sound\s*effects?|sounds?|audio|music|ambien(ce|t)|jingles?|soundtrack|volume|footsteps?|voice ?lines?)\b/i,
    skills: ["sfx-library", "roblox-audio", "roblox-sfx", "earshot"],
    required: true,
    note: "sfx-library first: rank the local sound library by listening (earshot), the owner picks from the audition page, only the picks are uploaded; roblox-audio to play it; roblox-sfx (Creator Store by id, picked blind) only for what the library lacks; earshot to make one",
  },
  {
    name: "3D models",
    test: /\b(3d|model(s|ling|ing)?|mesh(es|part)?|meshparts?|blender|props?|low[\s-]?poly|sculpt\w*|textur\w*|fbx|glb|obj file|concept art|reference (image|sheet)s?|(tree|rock|house|car|boat|sword|chest|pet|egg) model)\b/i,
    skills: ["blender-core", "art-styles", "roblox-blender-export", "blender-asset-qa", "prop-artist", "blender-modeler", "model-from-reference", "blender-game-optimization"],
    required: true,
    note: "art-styles uses the style in GAME.md; model-from-reference only when a reference is supplied (own art, photos or licensed art); blender-asset-qa before calling it done",
  },
  {
    name: "building and maps",
    test: /\b(maps?|terrain|lighting|atmosphere|skybox|sky|fog|day[\s/-]?night|level design|obby|obbies|obstacles?|parkour|lobby|lobbies|spawn (area|island)|islands?|biomes?|zones?|areas?|worlds?|stages?|checkpoints?|doors?|walls?|floors?|bridges?|stairs|ladders?|platforms?|build(ing)? (a|an|the) (house|shop|base|area|zone|world|level|room))\b/i,
    skills: ["roblox-building", "roblox-world-level-design", "roblox-lighting"],
    required: true,
    note: "layout first (roblox-world-level-design), then build with the map kit (roblox-map-art), lighting last",
  },
  {
    name: "map look and surfaces",
    test: /\b(maps?|zones?|areas?|islands?|biomes?|lobby|lobbies|worlds?|floors?|flooring|walls?|ground|grass|paths?|roads?|trims?|cliffs?|edges?|surfaces?|materials?|material ?variants?|textur\w*|tiles?|tiling|checker\w*|studs?|colou?r (scheme|palette|family|families)|palette|(map|zone|area|world) (look|style|colou?rs?)|looks? (bland|plain|boring|flat|ugly|samey)|environment art|map kit|kit pieces?|modular)\b/i,
    skills: ["roblox-map-art", "roblox-building"],
    required: true,
    note: "roblox-map-art decides every surface's look from the map kit (src/shared/MapKit.luau); never set a map part's colour or material by hand",
  },
  {
    name: "shop and monetization",
    test: /\b(shops?|stores?(?! page| listing)|buy\w*|sell\w*|purchas\w*|game ?pass(es)?|dev(eloper)? products?|robux|premium|vip|2x|double (coins|cash|xp|luck)|monetiz\w*|pric(e|es|ing)|eggs?|crates?|spins?|subscriptions?|private servers?)\b/i,
    skills: ["roblox-monetization", "roblox-security", "roblox-policy", "roblox-retention-monetization", "roblox-ui"],
    required: true,
    note: "ProcessReceipt must grant once; paid random items show odds from the server's own table",
  },
  {
    name: "economy and progression",
    test: /\b(economy|currency|coins?|gems?|cash|money|points|xp|levels?|stats|leaderstats|income|upgrades?|cost curve|rebirths?|multipliers?|boosts?|offline earnings|tycoon|droppers?|conveyors?|progression|quests?|missions?|achievements?|badges?|daily rewards?|streaks?)\b/i,
    skills: ["roblox-simulator-economy", "roblox-data", "roblox-quest-progression-systems", "roblox-game-systems"],
    required: true,
    note: "",
  },
  {
    name: "saving and server data",
    test: /\b(sav(e|es|ed|ing)|data ?stores?|player data|persist\w*|profiles?|leaderboards?|global (leaderboard|event)s?|cross[\s-]?server|memory ?store|messaging ?service|teleport\w*|matchmak\w*|reserved servers?)\b/i,
    skills: ["roblox-data"],
    required: true,
    note: "",
  },
  {
    name: "networking and security",
    test: /\b(remotes?|remote ?events?|remote ?functions?|server[\s-]?side|client[\s-]?side|replicat\w*|exploit\w*|cheat\w*|hack\w*|anti[\s-]?cheat|server authority|secur\w*|validat\w*|rate[\s-]?limit\w*)\b/i,
    skills: ["roblox-networking", "roblox-security"],
    required: true,
    note: "",
  },
  {
    name: "physics and movement of objects",
    test: /\b(throw\w*|projectiles?|launch(es|ed|ing)?|physics|knockback|forces?|velocity|gravity|bounc\w*|ragdolls?|trajector\w*|collisions?|collide\w*|raycasts?|jump ?pads?|launch ?pads?|vehicles?|cars?|boats?|planes?|moving parts?|spinning|rotat\w*|constraints?|welds?)\b/i,
    skills: ["roblox-physics", "roblox-networking", "game-feel"],
    required: true,
    note: "",
  },
  {
    name: "NPCs, animals and pets",
    test: /\b(npcs?|animals?|creatures?|pets?|enem(y|ies)|zombies?|monsters?|mobs?|boss(es)?|guards?|shop ?keepers?|villagers?|pathfind\w*|chase\w*|follow(s|ing|ers?)?|wander\w*|patrol\w*|ai)\b/i,
    skills: ["roblox-npc-ai", "roblox-game-systems", "roblox-characters"],
    required: true,
    note: "",
  },
  {
    name: "game design",
    test: /\b(game design|game idea|core loop|retention|retain\w*|come back|coming back|replay\w*|pacing|steal a|grow a|trend game|simulator game|social features?|trading|gifting|friend boosts?|grind\w*|boring|balanc\w*|fun(ner)?)\b/i,
    skills: ["roblox-game-design", "roblox-trend-game", "roblox-social-systems"],
    required: true,
    note: "genre mechanics are fine; names, characters, art, UI and maps must be original",
  },
  {
    name: "onboarding",
    test: /\b(onboarding|tutorial|ftue|first (session|minute|time)|new players?|players? (leave|quit)|guide arrows?)\b/i,
    skills: ["onboarding-ftue", "game-feel"],
    required: true,
    note: "",
  },
  {
    name: "translation",
    test: /\b(translat\w*|locali[sz]\w*|languages?)\b/i,
    skills: ["roblox-localization"],
    required: true,
    note: "",
  },
  {
    name: "code review",
    test: /\b(code review|review (the |my )?code|clean ?up (the )?code|simplif\w*|unused code|dead code|refactor\w*)\b/i,
    skills: ["roblox-code-review"],
    required: true,
    note: "report first, fix only what the owner approves",
  },
  {
    name: "performance",
    test: /\b(lag\w*|fps|frame ?rate|performance|optimi[sz]\w*|memory|stutter\w*|slow|low[\s-]?end)\b/i,
    skills: ["roblox-performance"],
    required: true,
    note: "",
  },
  {
    name: "release and policy",
    test: /\b(release|publish\w*|go live|launch(ing)? (the )?game|maturity|questionnaire|age rating|polic(y|ies)|community standards|odds|moderat\w*|game page|game description)\b/i,
    skills: ["roblox-policy", "roblox-publishing-discovery"],
    required: true,
    note: "look up each current Roblox rule before ruling on it",
  },
  {
    name: "store page, thumbnails and icon",
    test: /\b(thumbnails?|(game|store|place) icons?|icons? for (the|my) game|key art|gemini|store page|game page|click[\s-]?through|ctr|clicks? on (the|my) game|first impression|game (name|title|description)|name (the|my) game)\b/i,
    skills: ["thumbnail-prompter", "roblox-publishing-discovery"],
    required: true,
    note: "one glance at icon size decides the click; Claude writes Gemini prompts, the owner makes the images",
  },
  {
    name: "graphics and image sizes",
    test: /\b(graphics?|images?|pictures?|pics?|icons?|logos?|banners?|badges?|decals?|thumbnails?|key art|artwork|gemini|(pass|product|badge|shop|button) (icon|image)s?|png|jpe?g|resolution|pixels?|aspect ratio|image size)\b/i,
    skills: ["roblox-image-sizes", "thumbnail-prompter"],
    required: true,
    note: "roblox-image-sizes for the exact size, shape and safe area of every graphic (game icon 512×512 square, thumbnail 1920×1080, pass/product/badge icons 512×512 shown as a circle); thumbnail-prompter to write Gemini prompts for store and promo graphics",
  },
  {
    name: "promotion",
    test: /\b(promot\w*|marketing|ads?|advert\w*|sponsor\w*|tiktok|shorts|reels|youtube|trailer|viral|influencers?|get(ting)? players)\b/i,
    skills: ["roblox-growth-marketing", "social", "hyperframes", "openverse-sfx"],
    required: true,
    note: "capture gameplay with Studio video_capture",
  },
  {
    name: "live game",
    test: /\b(updates?|patch notes?|hotfix\w*|live ?ops|events?|season\w*|weekend|limited[\s-]?time|holiday)\b/i,
    skills: ["live-ops"],
    required: false,
    note: "",
  },
  {
    name: "growth stats",
    test: /\b(analytics|creator dashboard|ccu|concurrent|playtime|metrics|retention|d1|d7|a\/b test\w*|home recommendations?)\b/i,
    skills: ["roblox-growth-design"],
    required: true,
    note: "",
  },
  {
    name: "known Roblox traps",
    test: /\b(ui|gui|hud|menus?|buttons?|text|labels?|scrolling ?frames?|studio|mcp|play ?test\w*|test(s|ing)?|sav(e|es|ed|ing)|data ?stores?|migrat\w*|purchas\w*|receipts?|game ?pass(es)?|dev(eloper)? products?|robux|open cloud|api keys?|import\w*|free models?|toolbox|creator store|mesh(es|parts?)?|particles?|bones?|skinned|motor6ds?|custom characters?|npcs?|terrain|water|pickups?)\b/i,
    skills: ["roblox-lessons"],
    required: false,
    note: "measured traps from shipped games; read only the reference file for this work: ui, studio-mcp, data, monetization, open-cloud, animation-rigs, characters-movement, assets-visuals, world-building or economy",
  },
  {
    name: "Luau code",
    test: /\b(luau|lua|scripts?|modules?|code|types?|functions?|bugs?|errors?|broken|doesn'?t work|not working)\b/i,
    skills: ["luau-expert", "roblox-studio-workflow"],
    required: false,
    note: "",
  },
  {
    name: "testing and QA",
    test: /\b(test(s|ing)?|playtest\w*|qa|bugs?|broken|doesn'?t work|not working|mobile|phones?|tablets?|device simulator)\b/i,
    skills: ["roblox-feature-done", "roblox-playtest-qa", "roblox-mobile-playtest"],
    required: false,
    note: "prove it as a player, with a fresh save and a second player; say what was checked",
  },
  {
    name: "references",
    test: /\b(references?|refs?|inbox|mood ?boards?|inspiration|add (this|these|them|it) to (the )?ref\w*|here (is|are) (a |some )?(screenshots?|clips?|images?|pics?))\b/i,
    skills: ["game-references"],
    required: true,
    note: "sort files from references/_inbox into the right subfolder, rename, save clip key frames, write desc: lines for described looks, and index each with Take and Ignore",
  },
  {
    name: "visual design approval",
    test: /\b(ui|gui|hud|menus?|buttons?|screens?|pop-?ups?|icons?|logos?|banners?|graphics?|images?|thumbnails?|models?|meshe?s?|props?|characters? models?|animals?|pets?|creatures?|maps?|zones?|areas?|floors?|walls?|ground|surfaces?|materials?|textures?|colou?rs?|palette|look(s|ing)?|style|design\w*|art|vfx|effects?|particles?|animat\w*|emotes?|flips?|spins?|concepts?|mock[\s-]?ups?|redesign\w*)\b/i,
    skills: ["visual-approval"],
    required: true,
    note: "concepts on one labelled sheet, the owner picks, logged in plan/approvals.md, before anything visual goes into the game; items inside an approved SET need only an overview sheet afterwards",
  },
  {
    name: "building or fixing a feature",
    test: /\b(add|build|make|create|implement|fix|change|rework|redo|finish|wire|put|give|let)\b/i,
    skills: ["roblox-feature-done"],
    required: false,
    note: "before reporting: run its checks and use its report shape; for a small change, only its sections 1 and 2",
  },
];

// Phrases that use an area's words without asking for that work.
const NOT_REQUESTS = [/\bsounds?\s+(good|great|fine|right|like|ok|okay|perfect|cool|fair)\b/gi, /\blooks?\s+good\b/gi];

// Reference subfolders to point at for each area ("folder/subfolder", or "folder" for all of it).
// Only folders whose references/<folder>/INDEX.md has real entries are named; style and bad always
// come along when they have entries.
const REF_FOLDERS = {
  sound: ["sound"],
  "reward or unlock moment": ["vfx/pickups-rewards", "animation/objects", "ui/rewards-popups"],
  "visual effects": ["vfx"],
  "character animation": ["animation/characters"],
  "object animation": ["animation/objects"],
  UI: ["ui", "own-art/ui"],
  "input and controls": ["ui/mobile-layouts"],
  "3D models": ["models", "own-art/characters", "own-art/concept-art"],
  "building and maps": ["maps/layouts", "maps/zones-biomes", "maps/landmarks", "maps/obstacles"],
  "map look and surfaces": ["maps/surfaces-materials", "maps/zones-biomes", "style/palette"],
  "shop and monetization": ["ui/shop", "gameplay/monetization-moments"],
  "NPCs, animals and pets": ["models/animals-pets", "animation/creatures"],
  "tools, weapons and combat": ["models/weapons-tools", "vfx/hits-impacts", "animation/objects"],
  onboarding: ["gameplay/first-minute"],
  "game design": ["gameplay"],
  "economy and progression": ["gameplay/progression"],
  "store page, thumbnails and icon": ["store"],
  "graphics and image sizes": ["store"],
  promotion: ["marketing", "store"],
};

// Which top reference folders have at least one real entry (an image line or a desc: line).
function refsWithEntries(readIndex) {
  const tops = new Set();
  for (const top of ["own-art", "style", "gameplay", "ui", "vfx", "animation", "models", "maps", "sound", "store", "marketing", "bad"]) {
    if (/^- (`|desc:)/m.test(readIndex(top) || "")) tops.add(top);
  }
  return tops;
}

// Tools that change the game. Reading, searching and git are never blocked.
const EDIT_TOOLS =
  /^(Edit|Write|MultiEdit|NotebookEdit|mcp__Roblox_Studio__(multi_edit|execute_luau|insert_asset|generate_\w+)|mcp__blender__(execute_blender_code|import_asset|generate_3d))$/;

const STATE = path.join(__dirname, "..", "skill-state.json");
const readState = () => {
  try {
    return JSON.parse(fs.readFileSync(STATE, "utf8"));
  } catch {
    return {};
  }
};
const writeState = (s) => {
  try {
    fs.writeFileSync(STATE, JSON.stringify(s));
  } catch {}
};

// Returns the matched areas with only the installed skills, or [] when the prompt is not game work.
function match(prompt, installed) {
  // Prompts about the setup itself (skills, hooks, plugins) are not game work.
  if (/^\s*\/(find-skills|caveman|ponytail)\b/i.test(prompt)) return [];
  if (/\b(skills?|plugins?|hooks?)\b/i.test(prompt) && /\b(find|install|remove|uninstall|search|add|recommend)\b/i.test(prompt)) return [];
  let text = prompt;
  for (const re of NOT_REQUESTS) text = text.replace(re, "");
  return AREAS.filter((a) => a.test.test(text))
    .map((a) => ({ ...a, skills: installed ? a.skills.filter((s) => installed.has(s)) : a.skills }))
    .filter((a) => a.skills.length);
}

function message(hits, withEntries) {
  if (hits.length === 0) return null;
  const required = hits.filter((a) => a.required);
  const lines = hits.map(
    (a) => `- ${a.required ? "REQUIRED " : ""}${a.name}: ${a.skills.join(", ")}${a.note ? ` (${a.note})` : ""}`
  );
  let refLine = "";
  const has = withEntries || new Set();
  const wanted = [...new Set(hits.flatMap((a) => REF_FOLDERS[a.name] || []))].filter((f) => has.has(f.split("/")[0]));
  if (wanted.length) {
    for (const extra of ["style", "bad"]) if (has.has(extra) && !wanted.some((f) => f.split("/")[0] === extra)) wanted.push(extra);
    const byTop = {};
    for (const f of wanted) {
      const [top, sub] = f.split("/");
      byTop[top] = byTop[top] || new Set();
      if (sub) byTop[top].add(sub + "/");
      else byTop[top].add("*");
    }
    const parts = Object.entries(byTop).map(([top, subs]) =>
      subs.has("*") ? `references/${top}/INDEX.md` : `references/${top}/INDEX.md (sections ${[...subs].join(", ")})`
    );
    refLine =
      `\n- references: open ${parts.join("; ")}. Read only those sections, open only the 2 or 3 files that match best, ` +
      "follow their Take and Ignore notes and say which you used (game-references skill).";
  }
  return (
    "Skill routing for this prompt.\n" +
    (required.length
      ? "Before you change anything, load at least the first skill of every REQUIRED line with the Skill tool, and follow it. " +
        "A hook blocks edits (Edit, Write, Studio and Blender changes) until one skill from each REQUIRED line is loaded. " +
        "Load the other skills on a line when the task uses that part (for example roblox-ui-first-pass for a new UI element). " +
        "Even for a small change, load the first skill of each REQUIRED line; the \"Small changes\" rule in .claude/rules/game-work.md then keeps the rest short. " +
        "If this prompt only asks a question, answer it; nothing is blocked until you edit.\n"
      : "Load the skills below that apply with the Skill tool and follow them.\n") +
    lines.join("\n") +
    refLine
  );
}

const skillName = (s) => String(s || "").split(":").pop().trim();

// Returns a block reason, or null to allow.
function guard(state, tool) {
  if (!EDIT_TOOLS.test(tool) || !state.required || state.required.length === 0) return null;
  const loaded = new Set(state.loaded || []);
  const missing = state.required.filter((a) => !a.skills.some((s) => loaded.has(s)));
  if (missing.length === 0) return null;
  return (
    "Load the skills for this task before changing anything. Still needed, one skill from each line, with the Skill tool:\n" +
    missing.map((a) => `- ${a.name}: ${a.skills.join(", ")}`).join("\n") +
    "\nThen retry the edit."
  );
}

const installedSkills = () => {
  try {
    return new Set(fs.readdirSync(path.join(__dirname, "..", "skills")));
  } catch {
    return null;
  }
};

if (process.argv[2] === "--test") {
  const assert = require("assert");
  const all = new Set(AREAS.flatMap((a) => a.skills));
  const names = (p) => match(p, all).map((a) => a.name);
  const firstSkills = (p) => match(p, all).filter((a) => a.required).map((a) => a.skills[0]);
  // Typical requests and the skill that must be loaded for each.
  const CASES = [
    ["make a button on my game", "roblox-ui-first-pass"],
    ["make a button on my game", "visual-approval"],
    ["add these screenshots to the references", "game-references"],
    ["i put some images in the inbox", "game-references"],
    ["add a reference: i want the shop to feel like a candy store", "game-references"],
    ["here are some clips of games i like", "game-references"],
    ["model a cow for the farm", "visual-approval"],
    ["make 80 more animals like the ones i approved", "visual-approval"],
    ["redesign the shop menu", "visual-approval"],
    ["change the wall colour in the ice zone", "visual-approval"],
    ["add a sparkle effect when you pick up a coin", "visual-approval"],
    ["add a coin counter to the screen", "roblox-ui-first-pass"],
    ["make the text bigger", "roblox-ui-first-pass"],
    ["make the timer show on top", "roblox-ui-first-pass"],
    ["add a loading screen", "roblox-ui-first-pass"],
    ["make a door that opens when you press E", "roblox-input"],
    ["make a door that opens when you press E", "roblox-building"],
    ["add a sword that does damage", "roblox-networking"],
    ["make the player run faster", "roblox-characters"],
    ["add a double jump", "roblox-characters"],
    ["add a leaderstats coins value", "roblox-simulator-economy"],
    ["make a zombie that chases players", "roblox-npc-ai"],
    ["make a pet that follows you", "roblox-npc-ai"],
    ["make an obby stage with checkpoints", "roblox-building"],
    ["add a proximity prompt to the shop keeper", "roblox-input"],
    ["give players a 2x coins gamepass", "roblox-monetization"],
    ["add a dance emote", "roblox-player-animations"],
    ["make a throw animation", "roblox-player-animations"],
    ["when you aim, flip the gun in the air and catch it", "roblox-object-animations"],
    ["make the chest lid open when you claim it", "roblox-object-animations"],
    ["make the coins spin and bob", "roblox-object-animations"],
    ["add a reload animation to the gun", "roblox-object-animations"],
    ["make the door that opens when you press E", "roblox-object-animations"],
    ["add first person arms holding the gun", "roblox-object-animations"],
    ["make a teleport to the lobby", "roblox-data"],
    ["save the player's coins", "roblox-data"],
    ["add a sparkle effect when you pick up a coin", "roblox-vfx"],
    ["add a sound when you click", "sfx-library"],
    ["the sound effects you found are not good", "sfx-library"],
    ["make an egg hatch", "roblox-hero-moments"],
    ["make a tree model in blender", "blender-core"],
    ["add lighting and fog to the map", "roblox-building"],
    ["what should the flooring and walls look like", "roblox-map-art"],
    ["make the ice zone look different", "roblox-map-art"],
    ["the map looks bland", "roblox-map-art"],
    ["change the grass to a checker pattern", "roblox-map-art"],
    ["add a stud texture to the floors", "roblox-map-art"],
    ["the game lags on phones", "roblox-performance"],
    ["players leave in the first minute", "onboarding-ftue"],
    ["stop exploiters spamming the remote", "roblox-networking"],
    ["add a launch pad that throws you up", "roblox-physics"],
    ["i don't have an idea yet", "new-game-setup"],
    ["review my code", "roblox-code-review"],
    ["translate the game to spanish", "roblox-localization"],
    ["make a thumbnail", "thumbnail-prompter"],
    ["nobody clicks on my game", "thumbnail-prompter"],
    ["improve the store page and ctr", "thumbnail-prompter"],
    ["make a new icon for the game", "thumbnail-prompter"],
    ["write the game description", "thumbnail-prompter"],
    ["make a game icon", "roblox-image-sizes"],
    ["give me gemini prompts for a game pass icon", "roblox-image-sizes"],
    ["make a badge image for beating the boss", "roblox-image-sizes"],
    ["make a 16:9 picture for the ad", "roblox-image-sizes"],
    ["make an image for the shop button", "roblox-image-sizes"],
    ["get the game ready to publish", "roblox-policy"],
    ["make a tiktok for the game", "roblox-growth-marketing"],
    ["what is my d7 retention telling me", "roblox-growth-design"],
    ["how do i make players come back tomorrow", "roblox-game-design"],
    ["improve retention and pacing", "roblox-game-design"],
    ["players are not retaining after day one", "roblox-game-design"],
  ];
  for (const [p, skill] of CASES) assert.ok(firstSkills(p).includes(skill), `"${p}" should require ${skill}; got ${firstSkills(p).join(", ") || "nothing"}`);
  assert.ok(names("make the shop menu work on console").includes("input and controls"));
  assert.ok(names("make the text bigger").includes("known Roblox traps"));
  assert.ok(names("save the player's coins").includes("known Roblox traps"));
  assert.deepEqual(names("that sounds good"), []);
  assert.deepEqual(names("find a skill for sound"), []);
  assert.deepEqual(match("add sfx", new Set(["roblox-sfx"])).find((a) => a.name === "sound").skills, ["roblox-sfx"]);
  // References: only folders with entries are named, with the right sections, plus style and bad.
  const fakeIndex = { vfx: "## hits-impacts/\n- `vfx/hits-impacts/a.png`: x", style: "- desc: bright", ui: "## shop/\n" };
  const tops = refsWithEntries((t) => fakeIndex[t]);
  assert.deepEqual([...tops].sort(), ["style", "vfx"]);
  assert.match(message(match("add a sword vfx", all), tops), /references\/vfx\/INDEX\.md; references\/style\/INDEX\.md/);
  assert.match(message(match("add a sword that does damage", all), tops), /references\/vfx\/INDEX\.md \(sections hits-impacts\/\)/);
  assert.doesNotMatch(message(match("make the shop menu", all), tops), /references\/ui/, "ui has no entries yet");
  assert.doesNotMatch(message(match("add a sword vfx", all), new Set()), /references:/);
  assert.match(message(match("make a button", all), ""), /REQUIRED UI: roblox-ui-first-pass/);
  // The guard: blocks edits until each required area has a loaded skill; never blocks reading.
  const state = { required: match("make a button that plays a sound", all).filter((a) => a.required), loaded: [] };
  assert.match(guard(state, "Edit"), /UI: .*\n- sound: /);
  assert.equal(guard(state, "Read"), null);
  assert.equal(guard(state, "Bash"), null);
  state.loaded.push("roblox-ui");
  assert.match(guard(state, "mcp__Roblox_Studio__execute_luau"), /sound/);
  assert.doesNotMatch(guard(state, "Write"), /UI:/);
  state.loaded.push(skillName("plugin:roblox-sfx"));
  assert.match(guard(state, "Write"), /visual design approval/);
  state.loaded.push("visual-approval");
  assert.equal(guard(state, "Write"), null);
  assert.equal(guard({}, "Edit"), null);
  // Every skill named here must exist in the setup, so a renamed skill is caught.
  const setup = path.join(__dirname, "..", "..", "..");
  const real = new Set();
  for (const group of fs.readdirSync(setup, { withFileTypes: true })) {
    if (!group.isDirectory()) continue;
    for (const s of fs.readdirSync(path.join(setup, group.name), { withFileTypes: true })) {
      if (fs.existsSync(path.join(setup, group.name, s.name, "SKILL.md"))) real.add(s.name);
    }
  }
  if (real.size) for (const s of all) assert.ok(real.has(s), `router names a skill that is not in the setup: ${s}`);
  console.log(`skill-router: all checks passed (${AREAS.length} areas, ${all.size} skills, ${CASES.length} example prompts)`);
  return;
}

let input = "";
process.stdin.on("data", (c) => (input += c));
process.stdin.on("end", () => {
  let data = {};
  try {
    data = JSON.parse(input);
  } catch {
    return;
  }
  const session = data.session_id || "default";
  const mode = process.argv[2];

  if (mode === "--mark") {
    const all = readState();
    const s = all[session];
    if (s) {
      s.loaded = [...new Set([...(s.loaded || []), skillName(data.tool_input && data.tool_input.skill)])];
      writeState(all);
    }
    return;
  }

  if (mode === "--guard") {
    const reason = guard(readState()[session] || {}, data.tool_name || "");
    if (reason) {
      process.stderr.write(reason);
      process.exit(2); // blocks the tool call; Claude sees the reason
    }
    return;
  }

  // UserPromptSubmit
  const hits = match(data.prompt || "", installedSkills());
  // Keep the 5 most recent sessions (two Claude sessions can share a game), so the file never grows.
  const all = readState();
  delete all[session];
  const kept = Object.fromEntries(Object.entries(all).slice(-4));
  kept[session] = { required: hits.filter((a) => a.required).map((a) => ({ name: a.name, skills: a.skills })), loaded: [] };
  writeState(kept);
  const withEntries = refsWithEntries((top) => {
    try {
      return fs.readFileSync(path.join(__dirname, "..", "..", "references", top, "INDEX.md"), "utf8");
    } catch {
      return "";
    }
  });
  const context = message(hits, withEntries);
  if (!context) return;
  process.stdout.write(JSON.stringify({ hookSpecificOutput: { hookEventName: "UserPromptSubmit", additionalContext: context } }));
});

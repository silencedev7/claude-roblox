#!/usr/bin/env python3
"""Prepares sound candidates and builds the page the owner picks from.

    python audition.py <out folder> <spec.json>
    python audition.py pick <out folder> buy=C denied=A     (run from the game folder, after the owner picks)
    python audition.py --test

spec.json:
    { "title": "Lasso shop sounds",
      "roles": [ { "name": "buy", "for": "the player buys a lasso",
                   "files": [ "cc0-roles/coin-pickup/a.mp3",
                              { "file": "kenney/50-rpg-sound-effects/OGG/b.ogg", "start": 1.12, "end": 1.48,
                                "note": "strong match, z +5.6" } ] } ] }

A file is a path inside the sound library (or an absolute path, for a sound made with earshot).
`start` and `end` cut one take out of a longer file (seconds, from `earshot find`).

Each candidate has the silence at both ends removed and its peak set to -1 dB, so the owner
compares sounds and not loudness, and is saved as <out>/candidates/<role>-<letter>.ogg. The page is
<out>/audition.html (open it in a browser: one play button per candidate) and <out>/audition.json
records where every candidate came from, for the credits and the upload.
"""
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import library  # noqa: E402

LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
QUIET = "-50dB"  # below this counts as silence at the ends
PEAK = -1.0


def run(*args: str) -> str:
    done = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if done.returncode != 0:
        raise RuntimeError(done.stderr.strip().splitlines()[-1] if done.stderr.strip() else f"{args[0]} failed")
    return done.stderr + done.stdout


def length(path: Path) -> float:
    return float(run("ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)).strip())


def prepare(src: Path, out: Path, start: float | None, end: float | None) -> dict:
    cut = ["-ss", str(start)] if start is not None else []
    cut += ["-to", str(end)] if end is not None else []
    edge = f"silenceremove=start_periods=1:start_threshold={QUIET}:start_silence=0.005"
    trim = f"{edge},areverse,{edge},areverse"
    seen = run("ffmpeg", "-hide_banner", "-nostdin", *cut, "-i", str(src), "-af", f"{trim},volumedetect", "-f", "null", "-")
    peak = re.search(r"max_volume: (-?[\d.]+) dB", seen)
    gain = round(PEAK - float(peak.group(1)), 1) if peak else 0.0
    out.parent.mkdir(parents=True, exist_ok=True)
    run("ffmpeg", "-hide_banner", "-nostdin", "-y", *cut, "-i", str(src), "-af", f"{trim},volume={gain}dB",
        "-ar", "44100", "-c:a", "libvorbis", "-q:a", "6", str(out))
    return {"gain_db": gain, "length": round(length(out), 3)}


def licences() -> dict[str, str]:
    """SOURCES.md of the library: folder -> its licence line."""
    path = library.root() / "SOURCES.md"
    found, at = {}, None
    for line in path.read_text(encoding="utf-8").splitlines() if path.exists() else []:
        if line.startswith("## "):
            at = line[3:].strip()
        elif at and line.startswith("- Licence:"):
            found[at] = line[len("- Licence:"):].strip()
    return found


def licence_of(rel: str, known: dict[str, str]) -> str:
    best = max((k for k in known if rel == k or rel.startswith(k + "/")), key=len, default=None)
    return known[best] if best else "NOT RECORDED: find and note the licence before this sound is uploaded"


def build(out: Path, spec: dict) -> dict:
    known = licences()
    record = {"title": spec.get("title", "Sounds"), "roles": []}
    for role in spec["roles"]:
        name = re.sub(r"[^a-z0-9_]+", "_", role["name"].lower()).strip("_")
        entries = []
        for letter, item in zip(LETTERS, role["files"]):
            item = {"file": item} if isinstance(item, str) else item
            src = Path(item["file"])
            inside = not src.is_absolute()
            src = library.root() / src if inside else src
            rel = Path(item["file"]).as_posix() if inside else src.name
            entry = {"letter": letter, "candidate": f"candidates/{name}-{letter}.ogg", "source": rel,
                     "licence": licence_of(rel, known) if inside else item.get("licence", "made for this game (earshot)"),
                     "start": item.get("start"), "end": item.get("end"), "note": item.get("note", "")}
            entry.update(prepare(src, out / entry["candidate"], entry["start"], entry["end"]))
            entries.append(entry)
            print(f"{name}-{letter}: {entry['length']} s, {entry['gain_db']:+} dB, {rel}")
        record["roles"].append({"name": name, "for": role.get("for", ""), "candidates": entries})
    (out / "audition.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
    (out / "audition.html").write_text(page(record), encoding="utf-8")
    return record


def page(record: dict) -> str:
    e = html.escape
    rows = []
    for role in record["roles"]:
        rows.append(f"<h2>{e(role['name'])}</h2><p class=for>{e(role['for'])}</p>")
        for c in role["candidates"]:
            rows.append(
                f"<div class=c><b>{c['letter']}</b><audio controls preload=auto src=\"{e(c['candidate'])}\"></audio>"
                f"<span>{c['length']} s</span><small>{e(c['source'])}<br>{e(c['licence'])}"
                f"{'<br>' + e(c['note']) if c['note'] else ''}</small></div>")
    return (
        "<!doctype html><meta charset=utf-8><title>" + e(record["title"]) + "</title><style>"
        "body{font:16px system-ui;max-width:860px;margin:24px auto;padding:0 16px;background:#16181d;color:#e8e8ea}"
        "h2{margin:28px 0 2px}.for{margin:0 0 8px;color:#a9adb8}"
        ".c{display:flex;align-items:center;gap:14px;padding:8px 0;border-top:1px solid #2c303a}"
        ".c b{font-size:22px;width:24px}.c span{width:64px}small{color:#a9adb8}"
        "</style><h1>" + e(record["title"]) + "</h1><p>Pick one letter per sound. All are set to the same peak level, "
        "with the silence at both ends removed.</p>" + "".join(rows) + "\n")


def pick(out: Path, choices: list[str]) -> None:
    """Records the owner's picks and copies each to sounds/picked/<role>.ogg in the game: the master
    file of a sound the game ships, kept in git, and the folder Studio uploads from (the owner
    approves it once per game in Assistant Settings > MCP Permissions)."""
    record = json.loads((out / "audition.json").read_text(encoding="utf-8"))
    roles = {r["name"]: r for r in record["roles"]}
    game = re.sub(r"[^a-z0-9]+", "-", Path.cwd().name.lower()).strip("-")
    picked = Path.cwd() / "sounds" / "picked"
    picked.mkdir(parents=True, exist_ok=True)
    for choice in choices:
        name, _, letter = choice.partition("=")
        role = roles.get(name)
        chosen = next((c for c in role["candidates"] if c["letter"] == letter.upper()), None) if role else None
        if not chosen:
            sys.exit(f"no candidate {choice!r}: the roles are " + ", ".join(roles))
        target = picked / f"{name}.ogg"
        target.write_bytes((out / chosen["candidate"]).read_bytes())
        role["picked"] = chosen["letter"]
        request = {"assetType": "Audio", "displayName": f"{game} {name}"[:50],
                   "description": f"{chosen['source']}. {chosen['licence']}"[:1000],
                   "creationContext": {"creator": {"userId": "<the owner's user id, or groupId for a group game>"}}}
        print(f"{name} = {chosen['letter']} ({chosen['length']} s)\n  file: {target}\n  body: {json.dumps({'request': request})}")
    (out / "audition.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")


def self_test() -> None:
    tmp = Path(tempfile.mkdtemp(prefix="audition-test-"))
    try:
        # a quiet 0.3 s beep with 0.25 s of silence before it and 0.4 s after
        run("ffmpeg", "-hide_banner", "-nostdin", "-y", "-f", "lavfi", "-i",
            "sine=frequency=880:duration=0.3,volume=0.1,adelay=250:all=1,apad=pad_dur=0.4", str(tmp / "beep.wav"))
        assert 0.9 < length(tmp / "beep.wav") < 1.0
        record = build(tmp / "out", {"title": "T <est>", "roles": [
            {"name": "Buy It", "for": "a purchase", "files": [str(tmp / "beep.wav"), {"file": str(tmp / "beep.wav"), "end": 0.4}]}]})
        a, b = record["roles"][0]["candidates"]
        assert 0.27 < a["length"] < 0.34, a  # silence gone from both ends
        assert a["gain_db"] > 15, a  # the quiet beep was raised to the common peak
        assert b["length"] < 0.2 and b["letter"] == "B", b  # end=0.4 kept only the first part of the beep
        text = (tmp / "out" / "audition.html").read_text(encoding="utf-8")
        assert 'src="candidates/buy_it-A.ogg"' in text and "T &lt;est&gt;" in text
        assert licence_of("kenney/pack/Audio/x.ogg", {"kenney/pack": "CC0", "kenney": "no"}) == "CC0"
        assert licence_of("own/x.ogg", {"kenney/pack": "CC0"}).startswith("NOT RECORDED")
        os.chdir(tmp)  # pick runs from the game folder
        pick(tmp / "out", ["buy_it=b"])
        assert (tmp / "sounds" / "picked" / "buy_it.ogg").read_bytes() == (tmp / "out" / b["candidate"]).read_bytes()
        assert json.loads((tmp / "out" / "audition.json").read_text(encoding="utf-8"))["roles"][0]["picked"] == "B"
    finally:
        os.chdir(Path(__file__).parent)
        shutil.rmtree(tmp, ignore_errors=True)
    print("audition: all checks passed")


if __name__ == "__main__":
    if sys.argv[1:2] == ["--test"]:
        self_test()
    elif sys.argv[1:2] == ["pick"] and len(sys.argv) >= 4:
        pick(Path(sys.argv[2]), sys.argv[3:])
    elif len(sys.argv) == 3:
        build(Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text(encoding="utf-8")))
        print(f"open {Path(sys.argv[1]) / 'audition.html'}")
    else:
        sys.exit(__doc__)

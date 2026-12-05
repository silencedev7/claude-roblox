#!/usr/bin/env python3
"""The shared sound library: free sound files on this computer that every game picks from.

    python library.py path              where the library is
    python library.py fetch             download every source that is not there yet
    python library.py fetch kenney      one source only (kenney, cc0-roles)
    python library.py list              folders and how many sounds each holds
    python library.py --test            self-check (no network)

The library is one folder shared by every game and kept out of git: the folder named in the
ROBLOX_SOUND_LIBRARY environment variable (a game's .claude/settings.json sets it to sound-library
in the setup folder), or ~/roblox-sound-library when it is not set. `fetch` writes SOURCES.md there with each source's
licence, address and date. Only sound files and licence texts are taken out of a download.
Anything the owner adds (a bought pack, the Sonniss bundles) goes in own/<name>/ with a note of
its licence.
"""
import datetime
import io
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

AUDIO = {".ogg", ".wav", ".mp3", ".flac"}
KEEP = AUDIO | {".txt", ".md"}  # licence and readme texts ride along
AGENT = "Mozilla/5.0 (sound-library fetch)"

# Kenney's packs, from his own account on OpenGameArt (each page states CC0).
KENNEY = [
    "interface-sounds",
    "51-ui-sound-effects-buttons-switches-and-clicks",
    "54-casino-sound-effects-cards-dice-chips",
    "50-rpg-sound-effects",
    "63-digital-sound-effects-lasers-phasers-space-etc",
    "85-short-music-jingles",
    "sci-fi-sounds",
]
ROLES_REPO = "https://github.com/isaiahagi/roblox-ai.git"
ROLES_PATH = "sfx/cc0-audio"


def root() -> Path:
    named = os.environ.get("ROBLOX_SOUND_LIBRARY")
    if named:
        return Path(named)
    setup = Path(__file__).resolve().parents[3]  # this script run from the setup folder itself
    return setup / "sound-library" if (setup / "setup-game.js").exists() else Path.home() / "roblox-sound-library"


def get(url: str) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": AGENT}), timeout=120) as r:
        return r.read()


def safe_name(name: str) -> str:
    return re.sub(r"[^A-Za-z0-9._ -]+", "_", name).strip(" .") or "_"


def unzip_sounds(data: bytes, dest: Path) -> int:
    """Takes only sound files and texts out of a zip, flattening nothing and escaping nowhere."""
    count = 0
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        for info in z.infolist():
            parts = [safe_name(p) for p in Path(info.filename.replace("\\", "/")).parts if p not in ("", ".", "..")]
            if info.is_dir() or not parts or parts[0] == "__MACOSX" or Path(parts[-1]).suffix.lower() not in KEEP:
                continue
            out = dest.joinpath(*parts)
            if dest.resolve() not in out.resolve().parents:
                continue
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_bytes(z.read(info))
            count += Path(parts[-1]).suffix.lower() in AUDIO
    return count


def note(lines: list[str]) -> None:
    path = root() / "SOURCES.md"
    old = path.read_text(encoding="utf-8") if path.exists() else "# Sound library sources\n"
    path.write_text(old.rstrip("\n") + "\n\n" + "\n".join(lines) + "\n", encoding="utf-8")


def fetch_kenney() -> None:
    today = datetime.date.today().isoformat()
    for slug in KENNEY:
        dest = root() / "kenney" / slug
        if dest.exists():
            print(f"kenney/{slug}: already there")
            continue
        page = f"https://opengameart.org/content/{slug}"
        html = get(page).decode("utf-8", "replace")
        if "creativecommons.org/publicdomain/zero" not in html:
            print(f"kenney/{slug}: SKIPPED, the page no longer states CC0: {page}")
            continue
        zips = sorted(set(re.findall(r'https://opengameart\.org/sites/default/files/[^"\']+\.zip', html)))
        if not zips:
            print(f"kenney/{slug}: SKIPPED, no zip on {page}")
            continue
        count = sum(unzip_sounds(get(z), dest) for z in zips)
        note([f"## kenney/{slug}", f"- Licence: CC0 (stated on the page). Author: Kenney.", f"- From: {page}", f"- Fetched: {today}, {count} sounds"])
        print(f"kenney/{slug}: {count} sounds")


def fetch_roles() -> None:
    dest = root() / "cc0-roles"
    if dest.exists():
        print("cc0-roles: already there")
        return
    tmp = Path(tempfile.mkdtemp(prefix="sound-library-"))
    try:
        git = lambda *a: subprocess.run(["git", "-c", "core.longpaths=true", *a], check=True, capture_output=True, text=True)
        git("clone", "--depth", "1", "--filter=blob:none", "--sparse", ROLES_REPO, str(tmp / "repo"))
        git("-C", str(tmp / "repo"), "sparse-checkout", "set", ROLES_PATH)
        commit = git("-C", str(tmp / "repo"), "rev-parse", "--short", "HEAD").stdout.strip()
        count = 0
        for f in (tmp / "repo" / ROLES_PATH).rglob("*"):
            if f.is_file() and f.suffix.lower() in KEEP:
                out = dest / f.relative_to(tmp / "repo" / ROLES_PATH)
                out.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(f, out)
                count += f.suffix.lower() in AUDIO
        note(["## cc0-roles", "- Licence: CC0 as stated by the repo for the whole folder. It names no source per file, so this claim was not checked sound by sound.",
              f"- From: {ROLES_REPO} @ {commit}, folder {ROLES_PATH}", f"- Fetched: {datetime.date.today().isoformat()}, {count} sounds, sorted by what the sound is for"])
        print(f"cc0-roles: {count} sounds")
    finally:
        shutil.rmtree(tmp, ignore_errors=True, onexc=lambda fn, p, e: (os.chmod(p, 0o700), fn(p)))


SOURCES = {"kenney": fetch_kenney, "cc0-roles": fetch_roles}


def listing() -> str:
    lines = []
    for top in sorted(p for p in root().iterdir() if p.is_dir()) if root().exists() else []:
        for folder in sorted({f.parent for f in top.rglob("*") if f.suffix.lower() in AUDIO}):
            n = sum(1 for f in folder.iterdir() if f.suffix.lower() in AUDIO)
            lines.append(f"{n:5d}  {folder.relative_to(root()).as_posix()}")
    return "\n".join(lines) or f"empty: run `python {Path(__file__).name} fetch`"


def self_test() -> None:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as z:
        z.writestr("Pack/Audio/click.ogg", b"a")
        z.writestr("Pack/License.txt", b"CC0")
        z.writestr("Pack/run.exe", b"x")
        z.writestr("../../escape.ogg", b"x")
        z.writestr("__MACOSX/Pack/._click.ogg", b"x")
    tmp = Path(tempfile.mkdtemp(prefix="sound-library-test-"))
    try:
        assert unzip_sounds(buf.getvalue(), tmp / "out") == 2
        got = sorted(p.relative_to(tmp).as_posix() for p in tmp.rglob("*") if p.is_file())
        assert got == ["out/Pack/Audio/click.ogg", "out/Pack/License.txt", "out/escape.ogg"], got
        os.environ["ROBLOX_SOUND_LIBRARY"] = str(tmp / "out")
        assert "    1  Pack/Audio" in listing(), listing()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print("library: all checks passed")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["--test"]:
        self_test()
    elif args[:1] == ["path"]:
        print(root())
    elif args[:1] == ["list"]:
        print(listing())
    elif args[:1] == ["fetch"] and all(a in SOURCES for a in args[1:]):
        root().mkdir(parents=True, exist_ok=True)
        for name in args[1:] or SOURCES:
            SOURCES[name]()
        print(f"library: {root()}")
    else:
        sys.exit(__doc__)

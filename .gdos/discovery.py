"""Read-only adapters for existing Godot content. No imports of production tools."""

import ast
import hashlib
import json
import os
import re
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / ".gdos"
JARS = "stories/thursday_jars/"
CUR = "stories/curfew/"
LOST = "stories/lost_property/"
MANIFEST = JARS + "audio/dialogue.json"
KINDS = dict(
    gd="system",
    gdshader="art",
    tscn="scene",
    tres="resource",
    res="resource",
    scn="scene",
    anim="animation",
    blend="source",
    glb="model",
    gltf="model",
    obj="model",
    fbx="model",
    py="tool",
    cmd="tool",
    godot="project",
    wav="audio",
    mp3="audio",
    ogg="audio",
    png="art",
    jpg="art",
    jpeg="art",
    webp="art",
    svg="art",
    tga="art",
    exr="art",
    psd="source",
    json="data",
    md="document",
    txt="document",
    yaml="document",
    gdextension="plugin",
)


def unique(pairs):
    result = {}
    for k, v in pairs:
        if k in result:
            raise ValueError("duplicate key " + k)
        result[k] = v
    return result


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"), object_pairs_hook=unique)


def fid(path):
    return "file." + re.sub("[^a-z0-9]+", ".", path.lower()).strip(".")


def inspect_file(p, kind, errors):
    path = p.relative_to(ROOT).as_posix()
    data = p.read_bytes()
    if not data:
        errors.append("empty " + path)
    row = dict(id=fid(path), path=path, kind=kind, status="unverified", deps=[])
    if (
        kind
        in ("system", "scene", "project", "document", "tool", "art", "data", "resource")
        and b"\0" not in data
    ):
        data = data.replace(b"\r\n", b"\n")
    row["sha256"] = hashlib.sha256(data).hexdigest()
    if p.suffix in (".gd", ".tscn", ".godot", ".tres", ".gdshader"):
        source = data.decode("utf8")
        refs = re.findall(r"""['"]res://([^'"\n]+)['"]""", source)
        row["deps"] = sorted(
            {
                fid(r)
                for r in refs
                if not r.startswith(".godot")
                and not r.endswith("/")
                and "%" not in r
                and r != MANIFEST
            }
        )
        if p.suffix == ".gd":
            row["functions"] = re.findall(r"^(?:static )?func (\w+)", source, re.M)
    if p.suffix == ".wav":
        with wave.open(str(p)) as w:
            row.update(
                hz=w.getframerate(), channels=w.getnchannels(), frames=w.getnframes()
            )
            w.setpos(max(0, w.getnframes() - 1))
            if len(w.readframes(1)) != w.getsampwidth() * w.getnchannels():
                errors.append("truncated " + path)
    if p.suffix == ".glb":
        magic, version, size, length, chunk = struct.unpack("<4sIII4s", data[:20])
        if (magic, version, size, chunk) != (b"glTF", 2, len(data), b"JSON"):
            errors.append("invalid GLB " + path)
        gltf = json.loads(data[20 : 20 + length])
        for k in ("meshes", "materials", "animations", "images", "skins"):
            row[k] = [v.get("name", str(i)) for i, v in enumerate(gltf.get(k, []))]
        if not row["meshes"]:
            errors.append("no meshes " + path)
    return row


def constant(path, key):
    src = (ROOT / path).read_text(encoding="utf8")
    value = re.search(r"^const " + key + r" := (.*)$", src, re.M)
    if not value:
        raise ValueError(path + " needs adapter for " + key)
    body = value[1]
    if body == "{":
        body += src[value.end() :].split("\n}", 1)[0] + "\n}"
    return ast.literal_eval(body)


def dialogue(errors, gaps):
    rows = []

    def cue(source, key, actor, words, audio="", timing=""):
        deps = [fid(source), "character." + actor]
        if audio:
            deps.append(fid(audio))
        if timing:
            deps.append(fid(timing))
        rows.append(
            dict(
                id="cue." + key,
                kind="dialogue",
                text=words,
                speaker=deps[1],
                audio=fid(audio) if audio else None,
                deps=deps,
                status="unverified",
            )
        )

    director = CUR + "story_director.gd"
    timing = CUR + "story_words.gd"
    starts = constant(timing, "STARTS")
    jars_times = constant(JARS + "scripts/narration_times.gd", "STARTS")
    if len(jars_times) != len(constant(JARS + "scripts/jars.gd", "LINES")):
        errors.append("Jars narration timing count mismatch")
    for times in [
        *starts.values(),
        *jars_times,
        *constant(LOST + "scripts/lost_dialogue.gd", "STARTS").values(),
    ]:
        if not times or times != sorted(times) or times[0] < 0:
            errors.append("invalid word timings")
    banks = {k: constant(director, k.upper()) for k in ("narrator", "mom", "vale")}
    scenes = constant(director, "SCENES")
    watch = constant(director, "WATCH_TAKES")
    manifest_path = CUR + "audio/dialogue.json"
    voices = read(ROOT / manifest_path)
    for key, entry in voices.items():
        path = entry["path"]
        times = entry["starts"]
        if path != "res://" + CUR + "audio/voice_" + key + ".wav":
            errors.append("unexpected Curfew recording " + key)
        if not times or len(times) != len(entry["text"].split()) or times != sorted(times) or times[0] < 0:
            errors.append("invalid Curfew speech timing " + key)
        with wave.open(str(ROOT / path[6:])) as clip:
            if times[-1] >= clip.getnframes() / clip.getframerate():
                errors.append("Curfew timing outside clip " + key)
        cue(director, "curfew.voice." + key, entry["actor"], entry["text"], path[6:], manifest_path)
    for scene, shots in scenes.items():
        for i, shot in enumerate(shots):
            take = watch[scene][i] if scene in watch else shot[2]
            if take in starts or take in voices:
                continue
            if take not in ("", "knock", "static", "buzz", "latch", "toll"):
                errors.append("unknown director cue " + take)
            if len(shot) > 3 and shot[3]:
                rows.append(
                    dict(
                        id=f"caption.{scene}.{i}",
                        kind="caption",
                        label=shot[1],
                        text=shot[3],
                        status="unverified",
                        deps=[fid(director)],
                    )
                )
    transcript = CUR + "audio/Adam.txt"
    notes = dict(
        re.findall(
            r"^adam(\d+)\.wav\s+(.+)$",
            (ROOT / transcript).read_text(encoding="utf8"),
            re.M,
        )
    )
    for number, text in notes.items():
        if "narrator" + number not in starts:
            cue(
                transcript,
                "archive.adam" + number,
                "leo",
                text,
                CUR + "audio/adam" + number + ".wav",
            )
    for key in starts:
        group, n = re.fullmatch(r"([a-z]+)(\d+)", key).groups()
        i = int(n)
        actor = {"narrator": "leo", "mom": "mom", "vale": "shaw" if i < 3 else "vale"}[
            group
        ]
        if group == "narrator" and i >= 10:
            actor = "watcher"
            words = next(
                scenes[s][keys.index(key)][3]
                for s, keys in watch.items()
                if key in keys
            )
        else:
            words = banks[group][i]
        if not words:
            gaps.append("empty caption bank " + key)
            words = notes.get(n, "")
        cue(
            director,
            "curfew." + key,
            actor,
            words,
            CUR + "audio/" + key.replace("narrator", "adam") + ".wav",
            timing,
        )
    keeper = "shared/scripts/keeper_dialogue.gd"
    for topic, words in constant(keeper, "LINES").items():
        take = {"start": "vale6", "route": "shoproute", "copy": "vale3", "tape": "vale4"}[
            topic
        ]
        cue(
            keeper,
            "keeper." + topic,
            "vale",
            words,
            voices[take]["path"][6:],
            manifest_path,
        )
    lost = LOST + "scripts/lost_dialogue.gd"
    src = (ROOT / lost).read_text(encoding="utf8")
    takes = dict()
    for token, take in re.findall(r'^\s*(".+?"|\w+): "(\w+)",?$', src, re.M):
        words = (
            ast.literal_eval(token) if token.startswith('"') else constant(lost, token)
        )
        takes[take] = words
        actor = {"adam": "leo", "valf": "kit", "sully": "janitor"}[take.split("_")[0]]
        cue(lost, "lost." + take, actor, words, LOST + "audio/" + take + ".wav")
    calls = set(
        re.findall(
            r'\bsay\("(\w+)"',
            (ROOT / LOST / "scripts/lost_property.gd").read_text(encoding="utf8"),
        )
    )
    if set(takes) != set(constant(lost, "STARTS")) or calls - takes.keys():
        errors.append("Lost takes and timings differ")
    script = JARS + "scripts/jars.gd"
    for i, words in enumerate(constant(script, "LINES")):
        cue(
            script,
            f"jars.adam{i}",
            "leo",
            words,
            JARS + f"audio/adam{i}.wav",
            JARS + "scripts/narration_times.gd",
        )
    manifest = read(ROOT / MANIFEST) if (ROOT / MANIFEST).exists() else {}
    if not isinstance(manifest, dict):
        raise ValueError("invalid Jars manifest")
    for label, entry in manifest.items():
        ts = entry["starts"]
        path = entry["path"]
        if (
            not isinstance(ts, list)
            or not ts
            or any(type(t) not in (int, float) or not 0 <= t < 1e6 for t in ts)
            or ts != sorted(ts)
            or not path.startswith("res://")
            or not path.endswith(".wav")
            or ".." in path
            or not (ROOT / path[6:]).is_file()
        ):
            errors.append("bad Jars timing/audio for " + label)
    labels = set()
    for p in sorted((ROOT / JARS / "scripts").glob("*.gd")):
        for label in re.findall(
            r'"([A-Z][a-z]+: [^"\n]+)"', p.read_text(encoding="utf8")
        ):
            if label in labels:
                continue
            labels.add(label)
            key = hashlib.sha256(label.encode()).hexdigest()[:16]
            actor, words = label.split(": ", 1)
            cue(
                p.relative_to(ROOT).as_posix(),
                "jars." + key,
                actor.lower(),
                words,
                manifest.get(label, {}).get("path", "")[6:],
                MANIFEST if label in manifest else "",
            )
    missing = labels - manifest.keys()
    if missing:
        gaps.append(f"{len(missing)} Jars subtitle keys without mapped audio")
        if manifest:
            errors.append("partial Jars mapping")
    return rows


def scan(errors, gaps):
    rows = []
    candidates = []
    for parent, dirs, names in os.walk(ROOT):
        dirs[:] = [
            s
            for s in dirs
            if (not s.startswith(".") or s == ".agents")
            and s not in ("logs", "venv", "node_modules", "__pycache__", "build")
        ]
        candidates.extend(
            Path(parent) / n
            for n in names
            if not n.startswith(".")
            and not re.search(
                r"(?i)credential|secret|api[_-]?key|private[_-]?key|token\.json", n
            )
        )
    for p in sorted(candidates, key=lambda x: x.as_posix().lower()):
        rel = p.relative_to(ROOT)
        kind = KINDS.get(p.suffix.lower()[1:])
        if (
            kind
            and p.is_file()
            and p.name not in ("CLAUDE.md", "GEMINI.md", "AGENTS.md")
        ):
            if not p.resolve().is_relative_to(ROOT):
                raise ValueError("external link " + str(rel))
            if rel.parts[0] == "tests" or p.name == "test_lab.gd":
                kind = "test"
            rows.append(inspect_file(p, kind, errors))
    files = {r["path"]: r for r in rows}
    for stem in ("buzz", "static", "knock"):
        files[CUR + "story_director.gd"]["deps"].append(
            fid(CUR + "audio/" + stem + ".wav")
        )
    for i in range(5):
        if f"shared/audio/coastal/step{i}.wav" not in files:
            errors.append(f"missing step{i}.wav")
    for script in ("harbor", "harbor_detail"):
        src = (ROOT / f"shared/scripts/{script}.gd").read_text(encoding="utf8")
        for stem in re.findall(r'prop\("(\w+)"', src):
            if "shared/assets/harbor_kit/" + stem + ".glb" not in files:
                errors.append("missing prop " + stem)
    for path, row in files.items():
        if path.endswith((".gd", ".tscn", ".godot", ".tres", ".gdshader")):
            for ref in re.findall(
                r"""['"]res://([^'"\n]+)['"]""",
                (ROOT / path).read_text(encoding="utf8"),
            ):
                if (
                    ref != MANIFEST
                    and not ref.startswith(".godot")
                    and "%" not in ref
                    and not ref.endswith("/")
                    and ref not in files
                ):
                    errors.append(path + " broken res://" + ref)
    for script, group in [
        ("shared/scripts/harbor.gd", "shared/assets/"),
        ("shared/scripts/harbor_audio.gd", "shared/audio/coastal/"),
    ]:
        files[script]["deps"] = sorted(
            set(files[script]["deps"])
            | {
                r["id"]
                for p, r in files.items()
                if p.startswith(group) and r["kind"] in ("audio", "model")
            }
        )
    if MANIFEST not in files:
        gaps.append("missing " + MANIFEST)
    else:
        files[JARS + "scripts/jars.gd"]["deps"].append(fid(MANIFEST))
    return rows + dialogue(errors, gaps)

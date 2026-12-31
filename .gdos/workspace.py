"""Repository services. Keep CLI formatting and future MCP transport outside this module."""

import contextlib
import datetime
import graphlib
import json
import os
import re
import shutil
import subprocess
import tempfile
import uuid
from pathlib import Path

from discovery import BASE, ROOT, fid, read, scan

INDEX = BASE / "inventory.json"
SCHEMA = read(BASE / "schema.json")


def require(ok, message):
    if not ok:
        raise ValueError(message)


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        "w", dir=path.parent, encoding="utf8", delete=False, newline="\n"
    ) as f:
        json.dump(data, f, ensure_ascii=False, indent=2, allow_nan=False)
        f.write("\n")
    os.replace(f.name, path)


def valid_id(s):
    return isinstance(s, str) and re.fullmatch("[a-z][a-z0-9_.-]*", s)


def safe_path(s):
    return (
        isinstance(s, str)
        and s
        and "\\" not in s
        and ":" not in s
        and all(x not in ("", ".", "..", ".git", ".godot") for x in s.split("/"))
        and (ROOT / s).resolve().is_relative_to(ROOT)
    )


def check(record, spec, context):
    require(
        isinstance(record, dict) and record.keys() == spec.keys(),
        f"{context} wrong fields, expected {list(spec)}",
    )
    for k, t in spec.items():
        x = record[k]
        kind = t.split(":")[0]
        if kind in ("id", "ref"):
            ok = valid_id(x)
        elif kind in ("paths", "ids", "refs"):
            ok = (
                isinstance(x, list)
                and all((safe_path if kind == "paths" else valid_id)(v) for v in x)
                and len(set(x)) == len(x)
                and (x or kind == "ids")
            )
        elif kind == "positive":
            ok = type(x) is int and x > 0
        elif kind == "times":
            ok = (
                isinstance(x, list)
                and x
                and all(type(v) in (int, float) and 0 <= v < 1e6 for v in x)
                and x == sorted(x)
            )
        else:
            ok = isinstance(x, str) and (
                kind == "string" or (kind == "text" and x.strip())
            )
        require(ok, f"{context} invalid {k}")


def insert(table, row):
    key = row["id"]
    require(key not in table, "duplicate ID " + key)
    table[key] = row


def acyclic(rows):
    for key, row in rows.items():
        for dep in row["deps"]:
            require(dep in rows, f"{key} missing dependency {dep}")
    list(
        graphlib.TopologicalSorter(
            {k: r["deps"] for k, r in rows.items()}
        ).static_order()
    )


def content(snapshot, gaps, extra=()):
    rows, names, paths = {}, set(), set()
    for r in snapshot:
        insert(rows, r)
    custom = list(extra)
    for path in sorted((BASE / "content").glob("*.json")):
        records = read(path)
        require(
            isinstance(records, list) and records, "expected records in " + path.name
        )
        custom.extend(records)
    for r in custom:
        require(
            isinstance(r, dict) and r.get("kind") in SCHEMA["types"],
            "unknown record type",
        )
        kind = r["kind"]
        check(r, SCHEMA["common"] | SCHEMA["types"][kind], r.get("id", kind))
        require(
            r["id"].startswith(kind + ".") and r["status"] in SCHEMA["status"],
            "bad ID/status " + r["id"],
        )
        if r["status"] == "complete":
            require(r["evidence"].strip(), "completion needs evidence " + r["id"])
        if kind == "character":
            name = " ".join(r["name"].casefold().split())
            require(name not in names, "conflicting character " + name)
            names.add(name)
            if r["id"] == "character.leo":
                require(r["voice"] == "Adam", "Leo requires Adam")
        if kind == "asset":
            require(r["file"] not in paths, "duplicate asset binding " + r["file"])
            paths.add(r["file"])
        if kind == "requirement":
            require(safe_path(r["target"]), "unsafe target")
            exists = (ROOT / r["target"]).is_file()
            require(
                exists == (r["status"] != "missing"), "update requirement " + r["id"]
            )
        if r["status"] == "missing" and r["kind"] != "requirement":
            gaps.append(r["id"] + " missing")
        if (
            r["kind"] == "requirement"
            and r["status"] == "missing"
            and "missing " + r["target"] not in gaps
        ):
            gaps.append("missing " + r["target"])
        insert(rows, r)
    for r in custom:
        for field, typ in SCHEMA["types"][r["kind"]].items():
            if ":" not in typ:
                continue
            mode, target = typ.split(":")
            for ref in [r[field]] if mode == "ref" else r[field]:
                obj = rows.get(ref, {})
                require(
                    ("path" in obj if target == "file" else obj.get("kind") == target),
                    f"{r['id']} invalid {field} {ref}",
                )
                if ref not in r["deps"]:
                    r["deps"].append(ref)
        if r["kind"] == "animation":
            require(
                r["method"] in rows[r["script"]]["functions"],
                "missing method " + r["method"],
            )
        if r["kind"] == "story":
            require(
                r["music"] == fid("audio/inthistown_numbers.mp3"),
                "unexpected default track",
            )
            require(
                r["scene"] in rows["file.project.godot"]["deps"], "story host mismatch"
            )
            for item in snapshot:
                key = item["id"]
                if not key.startswith(("caption.", "cue.")):
                    continue
                package = "curfew"
                if key.startswith("cue.lost."):
                    package = "lost"
                elif key.startswith("cue.jars."):
                    package = "jars"
                elif item.get("speaker") == "character.watcher":
                    package = "watch"
                if r["id"] == "story." + package or (
                    r["id"] == "story.watch"
                    and key in ("cue.curfew.mom4", "cue.curfew.mom7")
                ):
                    if item.get("speaker"):
                        require(
                            item["speaker"] in r["cast"], "speaker outside cast " + key
                        )
                    if key not in r["deps"]:
                        r["deps"].append(key)
            for dep in r["deps"]:
                if rows.get(dep, {}).get("kind") == "line":
                    require(
                        rows[dep]["speaker"] in r["cast"], "speaker outside cast " + dep
                    )
    for r in snapshot:
        if r["kind"] in ("model", "art", "audio", "source") and r["id"] not in paths:
            gaps.append("unregistered asset " + r["id"])
    acyclic(rows)
    return rows


def tasks(rows):
    result = {}
    for p in sorted((BASE / "tasks").glob("*.json")):
        task = read(p)
        check(task, SCHEMA["task"], p.name)
        state = task["state"]
        require(
            task["id"] == p.stem and state in ("open", "active", "paused", "done"),
            "invalid task " + p.name,
        )
        require(
            bool(task["owner"]) == (state == "active"), "invalid ownership " + p.name
        )
        require(
            state != "done" or (task["progress"].strip() and task["outputs"]),
            "missing proof " + p.name,
        )
        require(set(task["outputs"]) <= rows.keys(), "unknown output " + p.name)
        insert(result, task)
    acyclic(result)
    for task in result.values():
        if task["state"] in ("active", "done"):
            require(ready(task, result), "unfinished prerequisite " + task["id"])
    closed = set()
    for p in (BASE / "handoffs").glob("*.json"):
        log = read(p)
        check(log, SCHEMA["handoff"], p.name)
        require(
            log["id"] == p.stem
            and log["task"] in result
            and log["state"] in ("done", "paused"),
            "bad handoff " + p.name,
        )
        if log["state"] == "done":
            closed.add(log["task"])
    require(
        all(t["id"] in closed for t in result.values() if t["state"] == "done"),
        "completion without handoff",
    )
    return result


def ready(task, board):
    return all(board[k]["state"] == "done" for k in task["deps"])


def audit(refresh=False, extra=()):
    errors, gaps = [], []
    current = scan(errors, gaps)
    require(not errors, "\n".join(errors))
    if not refresh:
        saved = read(INDEX)
        before = {r["id"]: r for r in saved}
        after = {r["id"]: r for r in current}
        changes = sorted(
            k for k in before.keys() | after.keys() if before.get(k) != after.get(k)
        )
        require(
            saved == current,
            "inventory drift, review before sync: " + ", ".join(changes[:25]),
        )
    elif INDEX.exists():
        lost = {r["path"] for r in read(INDEX) if "path" in r} - {
            r["path"] for r in current if "path" in r
        }
        require(
            not lost,
            "missing indexed files, review migration: " + ", ".join(sorted(lost)),
        )
    rows = content(current, gaps, extra)
    board = tasks(rows)
    if refresh:
        write(INDEX, current)
    return rows, board, gaps


def git(*args):
    if not shutil.which("git"):
        return ""
    return subprocess.run(
        ["git", *args], cwd=ROOT, capture_output=True, text=True
    ).stdout.strip()


def coordination():
    common = git("rev-parse", "--path-format=absolute", "--git-common-dir")
    require(
        common or not (ROOT / ".git").exists(), "cannot resolve shared Git directory"
    )
    return Path(common) / "gdos" if common else BASE / "local"


@contextlib.contextmanager
def locked():
    folder = coordination()
    folder.mkdir(parents=True, exist_ok=True)
    lock = folder / "writer.lock"
    try:
        lock.mkdir()
    except FileExistsError:
        raise ValueError("another writer holds " + str(lock)) from None
    try:
        yield folder
    finally:
        lock.rmdir()


def overlaps(a, b):
    x, y = a.casefold() + "/", b.casefold() + "/"
    return x.startswith(y) or y.startswith(x)


def assignments(board, folder):
    claims = {p.stem: read(p) for p in folder.glob("*.json")}
    for k, t in board.items():
        if t["state"] == "active" and k not in claims:
            claims[k] = dict(owner=t["owner"], scope=t["scope"], checkout="")
    return claims


def blockers(task, claims):
    return [
        k
        for k, c in claims.items()
        if k == task["id"]
        or any(overlaps(x, y) for x in task["scope"] for y in c["scope"])
    ]


def change(action, key, owner, note="", next_step="", outputs=(), asset=None):
    require(
        action in ("claim", "progress", "register", "complete", "handoff"),
        "unknown action",
    )
    require(valid_id(key) and valid_id(owner), "use lowercase task and agent IDs")
    with locked() as folder:
        rows, board, gaps = audit()
        require(key in board, "unknown task")
        task = board[key]
        p = BASE / "tasks" / (key + ".json")
        reservation = folder / (key + ".json")
        claims = assignments(board, folder)
        branch = (
            git("branch", "--show-current")
            or git("rev-parse", "--short", "HEAD")
            or "local"
        )
        lease = dict(
            owner=owner, scope=task["scope"], checkout=str(ROOT), branch=branch
        )
        if action == "claim":
            require(
                task["state"] in ("open", "paused") and ready(task, board),
                "task unavailable",
            )
            require(not blockers(task, claims), "reserved task or overlapping scope")
            write(reservation, lease)
            task.update(state="active", owner=owner)
            write(p, task)
            return task
        require(
            task["state"] == "active"
            and task["owner"] == owner
            and claims.get(key) == lease,
            "active reservation required in this checkout and branch",
        )
        if action == "register":
            target = rows.get(asset["file"], {}).get("path")
            require(
                asset["kind"] == "asset" and asset["status"] == "unverified",
                "expected unverified asset",
            )
            require(
                target and any(overlaps(target, s) for s in task["scope"]),
                "file outside task scope",
            )
            dest = BASE / "content" / (asset["id"] + ".json")
            require(
                valid_id(asset["id"]) and not dest.exists(), "invalid or taken asset ID"
            )
            audit(extra=[asset.copy() | {"deps": asset["deps"][:]}])
            write(dest, [asset])
            outputs = [asset["id"]]
        require(set(outputs) <= rows.keys() or action == "register", "unknown outputs")
        task["outputs"] = sorted(set(task["outputs"]) | set(outputs))
        if action in ("progress", "handoff", "complete"):
            require(note.strip(), "provide progress or validation evidence")
            task["progress"] = note
        if action in ("handoff", "complete"):
            state = "done" if action == "complete" else "paused"
            require(state != "done" or task["outputs"], "register or reference outputs")
            if state == "done":
                for r in rows.values():
                    if "unregistered asset " + r["id"] in gaps and any(
                        overlaps(r["path"], s) for s in task["scope"]
                    ):
                        raise ValueError("register " + r["id"] + " before completion")
            require(next_step.strip(), "provide next step")
            record = dict(
                id="h." + uuid.uuid4().hex,
                task=key,
                owner=owner,
                branch=branch,
                state=state,
                time=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                progress=note,
                next=next_step,
                outputs=task["outputs"],
            )
            check(record, SCHEMA["handoff"], key)
            write(BASE / "handoffs" / (record["id"] + ".json"), record)
            task.update(state=state, owner="")
        write(p, task)
        if action in ("handoff", "complete"):
            reservation.unlink()
        return task


def godot(exe):
    version = subprocess.check_output([exe, "--version"], text=True, timeout=15)
    require(version.startswith("4.8.stable"), "expected Godot 4.8 stable")
    failures = []
    for name in ["test_lab.gd"] + [
        "tests/test_" + s + ".gd"
        for s in (
            "hero",
            "harbor",
            "rooms",
            "keeper",
            "curfew",
            "story",
            "lost",
            "jars",
        )
    ]:
        cmd = [
            exe,
            "--headless",
            "--fixed-fps",
            "60",
            "--script",
            name,
            "--log-file",
            str(ROOT / ".godot/gdos.log"),
        ]
        result = subprocess.run(
            cmd,
            cwd=ROOT,
            capture_output=True,
            text=True,
            encoding="utf8",
            errors="replace",
            timeout=120,
        )
        log = result.stdout + result.stderr
        if result.returncode or "ERROR:" in log or "SCRIPT ERROR" in log:
            failures.append(name + "\n" + log[:1200])
    require(not failures, "\n".join(failures))
    return "9 fixed-step checks passed"

"""Run from any checkout with Python 3.10+."""

import argparse
import collections
import json
import os
import sys

import workspace as w


def main():
    parser = argparse.ArgumentParser(description="In This Town production workspace")
    commands = parser.add_subparsers(dest="command", required=True)
    for action in (
        "status",
        "tasks",
        "sync",
        "validate",
        "show",
        "claim",
        "progress",
        "register",
        "handoff",
        "complete",
    ):
        p = commands.add_parser(action)
        if action == "validate":
            p.add_argument("--strict", action="store_true", help="fail on known gaps")
            p.add_argument(
                "--godot", metavar="EXE", nargs="?", const=os.getenv("GODOT", "godot")
            )
        if action == "show":
            p.add_argument("id", help="record or task ID")
        if action in ("claim", "progress", "register", "handoff", "complete"):
            p.add_argument("task")
            p.add_argument("owner")
        if action in ("progress", "handoff", "complete"):
            p.add_argument("note")
            p.add_argument("--output", action="append", default=[])
        if action in ("handoff", "complete"):
            p.add_argument("--next", required=True)
        if action == "register":
            for key in ("id", "path", "purpose", "origin"):
                p.add_argument(key)
            p.add_argument("--dep", action="append", default=[])
    a = parser.parse_args()
    if a.command == "sync":
        with w.locked():
            rows, board, gaps = w.audit(True)
    elif a.command in ("claim", "progress", "handoff", "complete", "register"):
        asset = None
        if a.command == "register":
            w.require(
                w.safe_path(a.path) and (w.ROOT / a.path).is_file(),
                "expected project-relative file",
            )
            asset = dict(
                id=a.id,
                kind="asset",
                name=a.path,
                status="unverified",
                evidence="",
                deps=a.dep,
                file=w.fid(a.path),
                purpose=a.purpose,
                origin=a.origin,
            )
        return w.change(
            a.command,
            a.task,
            a.owner,
            getattr(a, "note", ""),
            getattr(a, "next", ""),
            getattr(a, "output", []),
            asset,
        )
    else:
        rows, board, gaps = w.audit()
    if a.command == "show":
        return (board | rows)[a.id]
    claims = w.assignments(board, w.coordination())
    if a.command == "tasks":
        return [
            dict(
                t,
                blocked_by=[k for k in t["deps"] if board[k]["state"] != "done"],
                reservations=w.blockers(t, claims),
                available=t["state"] in ("open", "paused")
                and w.ready(t, board)
                and not w.blockers(t, claims),
            )
            for t in board.values()
        ]
    result = dict(
        counts=collections.Counter(r["kind"] for r in rows.values()),
        stories={k: r["status"] for k, r in rows.items() if r["kind"] == "story"},
        tasks={k: t["state"] for k, t in board.items()},
        reservations={k: c["owner"] for k, c in claims.items()},
        gaps=gaps,
    )
    if a.command == "validate":
        if a.godot:
            result["godot"] = w.godot(a.godot)
        if a.strict:
            w.require(not gaps, "; ".join(gaps))
    return result


if __name__ == "__main__":
    try:
        print(json.dumps(main(), indent=2))
    except Exception as exc:
        print(f"GDOS {type(exc).__name__}: {exc}", file=sys.stderr)
        sys.exit(1)

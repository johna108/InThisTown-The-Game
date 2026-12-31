"""Negative checks and real local Git worktrees. Never mutate the game checkout."""

import copy
import os
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import workspace as w


class Checks(unittest.TestCase):
    def test_records(self):
        rows, _, _ = w.audit()
        data = w.read(w.INDEX)
        actor = rows["character.leo"]
        for override in (
            {},
            {"id": "character.other"},
            {"voice": "other", "id": "character.other", "name": "Leo "},
            {"name": None, "id": "character.other"},
            {"extra": True},
            {"status": "complete", "evidence": ""},
        ):
            with self.subTest(override=override), self.assertRaises(ValueError):
                w.content(data, [], [actor | override])
        for key in (
            "file.audio.inthistown.numbers.mp3",
            "file.scenes.player.tscn",
            "file.stories.lost.property.audio.adam.rule.wav",
        ):
            with (
                self.subTest(key=key),
                self.assertRaisesRegex(
                    ValueError, "missing dependency|invalid music|invalid file"
                ),
            ):
                w.content([r for r in data if r["id"] != key], [])
        with self.assertRaises(ValueError):
            w.acyclic({"a": {"deps": ["b"]}, "b": {"deps": ["a"]}})
        self.assertFalse(w.safe_path("../escape"))
        self.assertFalse(w.safe_path("C:/outside"))
        self.assertTrue(w.overlaps("Scenes", "scenes/Player.tscn"))
        self.assertFalse(w.overlaps("scenes", "scenes2"))

    def test_real_worktrees(self):
        # Tiny synthetic project stand-in keeps the supplied media out of Git.
        with tempfile.TemporaryDirectory() as tmp:
            a, b = Path(tmp) / "a", Path(tmp) / "b"
            a.mkdir()
            env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}

            def git(*args):
                subprocess.run(
                    ["git", "-c", "core.hooksPath=" + str(a / "no-hooks"), *args],
                    cwd=a,
                    env=env,
                    check=True,
                    capture_output=True,
                )

            git("init", "-b", "main")
            for key, scope, deps in [
                ("one", "art", []),
                ("two", "art/test.png", []),
                ("three", "tests", ["one"]),
            ]:
                w.write(
                    a / ".gdos/tasks" / (key + ".json"),
                    dict(
                        id=key,
                        title="Check",
                        scope=[scope],
                        deps=deps,
                        state="open",
                        owner="",
                        progress="",
                        outputs=[],
                        acceptance="Check test",
                    ),
                )
            git("add", ".gdos/tasks")
            git(
                "-c",
                "user.email=test@example.invalid",
                "-c",
                "user.name=Fixture",
                "commit",
                "--no-gpg-sign",
                "-m",
                "fixture",
            )
            git("worktree", "add", "-b", "other", str(b))
            snapshot = [
                dict(id="file.art.test.png", kind="art", path="art/test.png", deps=[])
            ]

            def switch(root):
                w.ROOT = root
                w.BASE = root / ".gdos"
                w.INDEX = w.BASE / "inventory.json"
                w.write(w.INDEX, snapshot)

            with (
                patch.multiple(w, ROOT=a, BASE=a, INDEX=a),
                patch.object(w, "scan", return_value=snapshot),
            ):
                switch(a)
                with self.assertRaises(ValueError):
                    w.change("claim", "three", "dev")
                w.change("claim", "one", "dev")
                switch(b)
                for key in ("one", "two"):
                    with self.assertRaises(ValueError):
                        w.change("claim", key, "other")
                switch(a)
                with w.locked(), self.assertRaises(ValueError):
                    w.change("claim", "two", "dev")
                with self.assertRaises(ValueError):
                    w.change("progress", "one", "other", "wrong")
                w.change("progress", "one", "dev", "started")
                w.change("handoff", "one", "dev", "checked", "register")
                w.change("claim", "one", "next")
                with self.assertRaises(ValueError):
                    w.change("complete", "one", "next", "proof", "merge")
                asset = dict(
                    id="asset.test",
                    kind="asset",
                    name="test",
                    status="unverified",
                    evidence="",
                    deps=[],
                    file="file.art.test.png",
                    purpose="test",
                    origin="fixture",
                )
                w.change("register", "one", "next", asset=asset)
                w.change("complete", "one", "next", "passed", "merge")
                self.assertEqual(w.change("claim", "three", "next")["state"], "active")
                self.assertEqual(len(list((w.BASE / "handoffs").glob("*.json"))), 2)
                with self.assertRaises(ValueError):
                    w.audit(True, extra=[copy.deepcopy(asset)])
                w.write(w.INDEX, snapshot + [dict(id="file.gone", path="gone")])
                with self.assertRaisesRegex(ValueError, "missing indexed"):
                    w.audit(True)


if __name__ == "__main__":
    unittest.main()

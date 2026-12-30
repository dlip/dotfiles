"""Exercise the feature handoff against an isolated file-only Git remote."""

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "assets/document-driven/features.py"


class Features(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.repo = Path(directory.name)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        self.env.update(
            GIT_CONFIG_GLOBAL=os.devnull,
            GIT_CONFIG_NOSYSTEM="1",
            GIT_ALLOW_PROTOCOL="file",
        )
        self.git("init", "-b", "trunk", "app")
        self.git("init", "--bare", "-b", "trunk", "remote.git")
        self.repo /= "app"
        self.git("config", "user.name", "Fixture")
        self.git("config", "user.email", "test@example.invalid")
        self.git("remote", "add", "source", "../remote.git")
        self.docs = self.repo / "docs/design"
        self.docs.mkdir(parents=True)
        self.base = self.commit("index", "Current product")
        self.git("push", "source", "trunk")

    def git(self, *args):
        return subprocess.check_output(
            ["git", *args],
            cwd=self.repo,
            env=self.env,
            text=True,
            stderr=subprocess.PIPE,
        ).strip()

    def inspect(self, *args, check=True):
        return subprocess.run(
            [sys.executable, SCRIPT, "source", "trunk", *args],
            cwd=self.repo,
            env=self.env,
            capture_output=True,
            text=True,
            check=check,
        )

    def commit(self, slug, message):
        (self.docs / f"{slug}.md").write_text(message.splitlines()[0] + "\n")
        self.git("add", "docs")
        self.git("commit", "-m", message)
        return self.git("rev-parse", "HEAD")

    def test_draft_promotion_and_branch_filters(self):
        self.git("switch", "-c", "wip/widgets")
        tip = self.commit(
            "widgets", "Widgets\n\nFeature-Id: widgets\nDesign-Base: " + self.base
        )
        self.git("push", "source", "wip/widgets", "HEAD:p4/widgets", "HEAD:unrelated")
        self.assertEqual(json.loads(self.inspect().stdout), [])
        self.assertEqual(json.loads(self.inspect("wip/widgets").stdout)["design"], tip)
        self.git(
            "push",
            "--atomic",
            "--force-with-lease=refs/heads/p2/widgets:",
            f"--force-with-lease=refs/heads/wip/widgets:{tip}",
            "source",
            f"{tip}:refs/heads/p2/widgets",
            ":refs/heads/wip/widgets",
        )
        self.assertEqual(
            json.loads(self.inspect().stdout),
            [{"branch": "p2/widgets", "tip": tip, "design": tip}],
        )
        self.git("push", "source", "HEAD:p0/widgets")
        result = self.inspect()
        self.assertEqual(json.loads(result.stdout), [])
        self.assertIn("Multiple priority branches", result.stderr)

    def test_stacked_design_survives_parent_cleanup(self):
        self.git("switch", "-c", "p1/users")
        parent = self.commit(
            "users", f"Users\n\nFeature-Id: users\nDesign-Base: {self.base}"
        )
        self.git("push", "source", "p1/users")
        self.git("switch", "-c", "p0/profile", parent)
        child = self.commit(
            "profile",
            "Profiles\n\nFeature-Id: profile\n"
            f"Design-Base: {parent}\nDepends-On: users\nDepends-On: storage",
        )
        self.git("push", "source", "p0/profile")
        self.assertEqual(len(json.loads(self.inspect().stdout)), 2)
        record = json.loads(self.inspect("p0/profile").stdout)
        self.assertEqual(record["dependencies"], ["users", "storage"])
        self.assertEqual(record["design_base"], parent)
        self.assertEqual(
            self.git("diff", "--name-only", parent, child), "docs/design/profile.md"
        )
        self.git("switch", "p1/users")
        (self.repo / "users.py").write_text("enabled = True\n")
        self.git("add", "users.py")
        self.git(
            "commit",
            "-m",
            f"Add users\n\nImplemented-Feature: users\nDesign-Commit: {parent}",
        )
        self.git("push", "source", "p1/users")
        delivered = self.git("rev-parse", "HEAD")
        pending = self.inspect()
        self.assertEqual(
            [r["branch"] for r in json.loads(pending.stdout)], ["p0/profile"]
        )
        self.assertIn("advanced beyond design", pending.stderr)
        self.assertEqual(json.loads(self.inspect("p1/users").stdout)["design"], parent)
        self.git("switch", "trunk")
        self.git("merge", "--no-ff", "--no-edit", "p1/users")
        integration = self.git("rev-parse", "HEAD")
        verify = ("p1/users", "--verify-merge", delivered, integration)
        self.assertNotEqual(self.inspect(*verify, check=False).returncode, 0)
        self.git("push", "source", "trunk")
        self.assertEqual(
            json.loads(self.inspect(*verify).stdout)["published_tip"], delivered
        )
        stale = self.inspect(
            "p1/users", "--verify-merge", parent, integration, check=False
        )
        self.assertNotEqual(stale.returncode, 0)
        self.assertIn("Remote feature moved", stale.stderr)
        self.assertEqual(
            [r["branch"] for r in json.loads(self.inspect().stdout)], ["p0/profile"]
        )
        self.git(
            "push",
            f"--force-with-lease=refs/heads/p1/users:{delivered}",
            "source",
            ":refs/heads/p1/users",
        )
        self.git("branch", "-d", "p1/users")
        self.assertIsNone(json.loads(self.inspect(*verify).stdout)["published_tip"])
        self.assertEqual(json.loads(self.inspect("p0/profile").stdout), record)

    def test_design_only_ref_cleanup_after_target_delivery(self):
        branch = "p2/widgets"
        ref = f"refs/heads/{branch}"
        self.git("switch", "-c", branch)
        design = self.commit(
            "widgets", f"Widgets\n\nFeature-Id: widgets\nDesign-Base: {self.base}"
        )
        self.git("push", "source", branch)
        self.git("switch", "-c", "local/widgets")
        (self.repo / "widgets.py").write_text("enabled = True\n")
        self.git("add", "widgets.py")
        self.git(
            "commit", "-m",
            f"Add widgets\n\nImplemented-Feature: widgets\nDesign-Commit: {design}",
        )
        delivered = self.git("rev-parse", "HEAD")
        verify = (branch, "--verify-merge", design, delivered)
        self.assertNotEqual(self.inspect(*verify, check=False).returncode, 0)
        self.git("push", "source", "HEAD:trunk")
        self.assertEqual(json.loads(self.inspect(*verify).stdout)["published_tip"], design)
        self.git("merge-base", "--is-ancestor", delivered, "source/trunk")
        self.git("push", "--no-follow-tags", f"--force-with-lease={ref}:{design}",
                 "source", f":{ref}")
        self.git("branch", "-d", branch)
        self.assertIsNone(json.loads(self.inspect(*verify).stdout)["published_tip"])
        self.assertEqual(self.git("rev-parse", "source/trunk"), delivered)

    def test_cleanup_lease_rejects_a_ref_that_moves_after_verification(self):
        branch = "p1/users"
        ref = f"refs/heads/{branch}"
        self.git("push", "source", f"HEAD:{ref}")
        self.inspect(branch, "--verify-merge", self.base, self.base)
        moved = self.commit("users", "New work")
        self.git("push", "source", f"HEAD:{ref}")
        with self.assertRaises(subprocess.CalledProcessError):
            self.git("push", "--no-follow-tags", f"--force-with-lease={ref}:{self.base}",
                     "source", f":{ref}")
        self.assertEqual(self.git("ls-remote", "--heads", "source", ref), f"{moved}\t{ref}")

    def test_reject_unrelated_changes_or_invalid_metadata(self):
        self.git("switch", "-c", "p1/settings")
        self.commit("settings", "Settings\n\nDepends-On: settings")
        self.git("push", "source", "p1/settings")
        self.assertIn("self-referencing", self.inspect().stderr)
        self.commit("settings", "Other\n\nFeature-Id: other")
        self.git("push", "source", "p1/settings")
        self.assertIn("another feature", self.inspect().stderr)
        self.commit("settings", "Updated\n\nDesign-Base: HEAD")
        self.git("push", "source", "p1/settings")
        self.assertNotEqual(self.inspect("p1/settings", check=False).returncode, 0)
        (self.repo / "settings.py").write_text("enabled = True\n")
        self.git("add", "settings.py")
        self.commit("settings", "Settings and code")
        self.git("push", "source", "p1/settings")
        result = self.inspect()
        self.assertEqual(json.loads(result.stdout), [])
        self.assertIn("outside the design", result.stderr)

    def test_declared_base_cannot_hide_earlier_code(self):
        self.git("switch", "-c", "p0/import")
        (self.repo / "import.py").write_text("enabled = True\n")
        self.git("add", "import.py")
        self.git("commit", "-m", "Earlier changes")
        earlier = self.git("rev-parse", "HEAD")
        self.commit("import", f"Import records\n\nDesign-Base: {earlier}")
        self.git("push", "source", "p0/import")
        result = self.inspect()
        self.assertEqual(json.loads(result.stdout), [])
        self.assertIn("outside the design", result.stderr)

    def test_unpublished_and_stale_refs_are_not_candidates(self):
        self.git("switch", "-c", "p3/local")
        self.commit("local", "Draft")
        self.assertEqual(json.loads(self.inspect().stdout), [])
        self.git("push", "source", "p3/local")
        self.git("update-ref", "refs/remotes/source/p3/local", self.base)
        result = self.inspect()
        self.assertEqual(json.loads(result.stdout), [])
        self.assertIn("Fetch source again", result.stderr)
        self.git("fetch", "source")
        self.assertEqual(len(json.loads(self.inspect().stdout)), 1)
        self.git("--git-dir=../remote.git", "update-ref", "-d", "refs/heads/p3/local")
        self.assertEqual(json.loads(self.inspect().stdout), [])


if __name__ == "__main__":
    unittest.main()

"""Exercise the report writer in disposable repositories without running agents."""

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/retro.py"


class RetroTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve() / "project"
        self.root.mkdir()
        self.git("init", "-q")
        (self.root / ".agents").mkdir()
        (self.root / ".agents/project.yaml").write_text("version: 1\nname: Example\n")
        self.draft = self.root.parent / "draft.md"
        self.draft.write_text("# Task\n\nA finding.\n")
        self.report = self.root / "retros/team-KOF-002.md"

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.root, text=True)

    def retro(self, *args, cwd=None, fail=False):
        result = subprocess.run(
            [sys.executable, SCRIPT, *args],
            cwd=cwd or self.root,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode != 0, fail, result.stdout + result.stderr)
        return result.stdout.strip()

    def test_preview_save_and_retry(self):
        args = ("team", "KOF-002")
        self.assertEqual(self.retro(*args, cwd=self.root / ".agents"), str(self.report))
        self.assertFalse(self.report.parent.exists())
        self.retro(*args, "--save", self.draft)
        original = self.report.stat().st_mtime_ns
        self.retro(*args, "--save", self.draft)
        self.assertEqual(self.report.stat().st_mtime_ns, original)
        self.assertEqual(self.report.read_text(), self.draft.read_text())
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "")
        self.retro("pm", "KOF-002", "--save", self.draft)
        self.assertTrue((self.root / "retros/pm-KOF-002.md").is_file())

    def test_follow_up_keeps_manual_notes_and_deduplicates(self):
        args = ("team", "KOF-002")
        self.retro(*args, "--save", self.draft)
        self.retro(*args, "--follow-up", self.draft, fail=True)
        previous = self.report.read_text() + "\nManual note.\n"
        self.report.write_text(previous)
        self.draft.write_text("## Follow-up 2027-01-01\n\nFewer retries.\n")
        self.retro(*args, "--save", self.draft, fail=True)
        self.assertEqual(self.report.read_text(), previous)
        for _ in range(2):
            self.retro(*args, "--follow-up", self.draft)
        self.assertEqual(
            self.report.read_text(), previous + "\n" + self.draft.read_text()
        )

    def test_invalid_keys_empty_and_ignored_reports(self):
        for key in ("../../other", ".secret", "bad/path", ""):
            self.retro("team", key, "--save", self.draft, fail=True)
        self.draft.write_text("## Follow-up 2027-01-01\n\nNew evidence.\n")
        self.retro("team", "missing", "--follow-up", self.draft, fail=True)
        (self.root / ".gitignore").write_text("retros/\n")
        self.retro("pm", "m-0", "--save", self.draft, fail=True)
        (self.root / ".gitignore").unlink()
        self.draft.write_text("   \n")
        self.retro("team", "sample", "--save", self.draft, fail=True)
        self.assertFalse(self.report.parent.exists())

    def test_redirected_paths_are_refused(self):
        self.report.parent.symlink_to(self.root.parent, target_is_directory=True)
        self.retro("team", "KOF-002", "--save", self.draft, fail=True)
        self.report.parent.unlink()
        self.report.parent.mkdir()
        self.report.symlink_to(self.draft)
        self.retro("team", "KOF-002", "--follow-up", self.draft, fail=True)
        self.assertEqual(self.draft.read_text(), "# Task\n\nA finding.\n")

    def test_report_survives_removing_linked_checkout(self):
        self.git("add", ".agents")
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qm",
            "Project",
        )
        child = self.root.parent / "child"
        self.git("worktree", "add", "-q", "--detach", str(child))
        self.retro("team", "KOF-002", "--save", self.draft, cwd=child)
        self.assertFalse((child / "retros").exists())
        self.git("worktree", "remove", str(child))
        self.assertEqual(self.report.read_text(), self.draft.read_text())

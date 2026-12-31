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

    def shipped_task(self, mode):
        (self.root / ".agents/project.yaml").write_text(
            f"version: 1\nname: Example\nretros: {{after_ship: {mode}}}\n"
            "shipping: {strategy: direct-merge, remote: origin, base: main, "
            "trusted_url: https://example.org/test.git}\n"
        )
        return self.publish(".agents")

    def publish(self, path):
        self.git("add", path)
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qm",
            "Task",
        )
        self.git("update-ref", "refs/remotes/origin/main", "HEAD")
        return self.git("rev-parse", "HEAD").strip()

    def test_manual_mode_does_not_disable_explicit_retros(self):
        tip = self.shipped_task("manual")
        self.retro(
            "team",
            "KOF-002",
            "--after-ship",
            tip,
            "--substantial",
            "--save",
            self.draft,
        )
        self.assertFalse(self.report.exists())
        self.retro("team", "KOF-002", "--save", self.draft)
        self.assertEqual(self.report.read_text(), self.draft.read_text())

    def test_substantial_mode_skips_routine_work(self):
        tip = self.shipped_task("substantial")
        args = ("team", "KOF-002", "--after-ship", tip, "--save", self.draft)
        self.retro(*args)
        self.assertFalse(self.report.exists())
        self.retro(*args, "--substantial")
        self.assertIn(tip, self.report.read_text())

    def test_all_mode_requires_published_team_work_and_skips_retries(self):
        tip = self.shipped_task("all")
        args = ("team", "KOF-002", "--after-ship", tip)
        self.retro("pm", "m-0", "--after-ship", tip, "--save", self.draft, fail=True)
        self.git("update-ref", "-d", "refs/remotes/origin/main")
        self.retro(*args, "--save", self.draft, fail=True)
        self.assertFalse(self.report.parent.exists())
        self.git("update-ref", "refs/remotes/origin/main", tip)
        self.assertEqual(self.retro(*args), str(self.report))
        self.assertFalse(self.report.exists())
        self.retro(*args, "--save", self.draft)
        original = self.report.read_text()
        self.assertIn(tip, original)
        self.draft.write_text("## Follow-up 2027-01-02\n\nDuplicate automatic retry.\n")
        self.retro(*args, "--follow-up", self.draft)
        self.assertEqual(self.report.read_text(), original)
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "")

    def test_branch_policy_checks_the_actual_topic(self):
        self.shipped_task("all")
        self.git("switch", "-q", "-c", "topic")
        config = self.root / ".agents/project.yaml"
        config.write_text(config.read_text().replace("direct-merge", "branch"))
        tip = self.publish(".agents")
        args = ("team", "small-fix", "--after-ship", tip, "--save", self.draft)
        self.retro(*args, fail=True)
        self.git("update-ref", "refs/remotes/origin/topic", tip)
        self.retro(*args)
        self.assertIn(tip, (self.report.parent / "team-small-fix.md").read_text())

    def test_report_only_publication_never_starts_another_retro(self):
        self.shipped_task("all")
        self.retro("team", "KOF-002", "--save", self.draft)
        tip = self.publish("retros")
        result = self.retro(
            "team", "reports", "--after-ship", tip, "--save", self.draft
        )
        self.assertIn("Skipped", result)
        self.assertFalse((self.report.parent / "team-reports.md").exists())

    def test_new_delivery_preserves_prior_review_and_records_feedback(self):
        first = self.shipped_task("all")
        args = ("team", "KOF-002", "--after-ship")
        self.retro(*args, first, "--save", self.draft)
        original = self.report.read_text()
        (self.root / "fix").write_text("Response to review")
        second = self.publish("fix")
        self.draft.write_text("## Follow-up 2027-01-02\n\nUser feedback addressed.\n")
        self.retro(*args, second, "--save", self.draft, fail=True)
        self.retro(*args, second, "--follow-up", self.draft)
        updated = self.report.read_text()
        self.assertTrue(updated.startswith(original))
        self.assertIn("User feedback addressed", updated)
        self.assertIn(second, updated)

    def test_report_survives_removing_linked_checkout(self):
        tip = self.shipped_task("all")
        child = self.root.parent / "child"
        self.git("worktree", "add", "-q", "--detach", str(child))
        self.retro(
            "team", "KOF-002", "--after-ship", tip, "--save", self.draft, cwd=child
        )
        self.assertFalse((child / "retros").exists())
        self.git("worktree", "remove", str(child))
        self.assertIn(self.draft.read_text(), self.report.read_text())
        self.assertIn(tip, self.report.read_text())

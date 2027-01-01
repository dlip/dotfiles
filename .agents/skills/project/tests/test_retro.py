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
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.org")
        self.git("config", "commit.gpgsign", "false")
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
        (self.root / "other.txt").write_text("keep staged\n")
        self.git("add", "other.txt")
        self.retro(*args, "--save", self.draft)
        original = self.report.stat().st_mtime_ns
        first_commit = self.git("rev-parse", "HEAD").strip()
        self.assertEqual(
            self.git("show", "--name-only", "--format=", "HEAD").strip(),
            "retros/team-KOF-002.md",
        )
        self.assertEqual(
            self.git("diff", "--cached", "--name-only").strip(), "other.txt"
        )
        self.retro(*args, "--save", self.draft)
        self.assertEqual(self.report.stat().st_mtime_ns, original)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), first_commit)
        self.assertEqual(self.report.read_text(), self.draft.read_text())
        self.retro("pm", "KOF-002", "--save", self.draft)
        self.assertTrue((self.root / "retros/pm-KOF-002.md").is_file())
        self.assertEqual(
            self.git("show", "--name-only", "--format=", "HEAD").strip(),
            "retros/pm-KOF-002.md",
        )
        self.assertEqual(
            self.git("diff", "--cached", "--name-only").strip(), "other.txt"
        )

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

    def shipped_task(self, mode, strategy="direct-merge"):
        self.origin = self.root.parent / "origin.git"
        if not self.origin.exists():
            subprocess.check_call(
                ["git", "init", "--bare", "-q", str(self.origin)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            self.git("remote", "add", "origin", str(self.origin))
        (self.root / ".agents/project.yaml").write_text(
            f"version: 1\nname: Example\nretros: {{after_ship: {mode}}}\n"
            f"shipping: {{strategy: {strategy}, remote: origin, base: main, "
            f"trusted_url: {self.origin}}}\n"
        )
        return self.publish(".agents")

    def publish(self, path, push=True):
        self.git("add", path)
        self.git("commit", "-qm", "Task")
        if push:
            branch = self.git("branch", "--show-current").strip()
            self.git("push", "-q", "origin", f"HEAD:refs/heads/{branch}")
        return self.git("rev-parse", "HEAD").strip()

    def remote_tip(self, branch="main"):
        return subprocess.check_output(
            ["git", "rev-parse", f"refs/heads/{branch}"],
            cwd=self.origin,
            text=True,
        ).strip()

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

    def test_all_mode_requires_branch_commit_and_skips_retries(self):
        tip = self.shipped_task("all")
        args = ("team", "KOF-002", "--after-ship", tip)
        self.retro("pm", "m-0", "--after-ship", tip, "--save", self.draft, fail=True)
        self.assertEqual(self.retro(*args), str(self.report))
        self.assertFalse(self.report.exists())
        self.retro(*args, "--save", self.draft)
        original = self.report.read_text()
        self.assertIn(tip, original)
        retro_commit = self.git("rev-parse", "HEAD").strip()
        self.assertEqual(self.remote_tip("main"), tip)
        self.assertEqual(
            self.git("show", "--name-only", "--format=", "HEAD").strip(),
            "retros/team-KOF-002.md",
        )
        self.draft.write_text("## Follow-up 2027-01-02\n\nDuplicate automatic retry.\n")
        self.retro(*args, "--follow-up", self.draft)
        self.assertEqual(self.report.read_text(), original)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), retro_commit)
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "")

    def test_rejects_commit_not_on_current_branch(self):
        self.shipped_task("all")
        self.git("switch", "-q", "-c", "other")
        (self.root / "other.txt").write_text("other branch\n")
        other_tip = self.publish("other.txt", push=False)
        self.git("switch", "-q", "main")
        self.retro(
            "team",
            "small-fix",
            "--after-ship",
            other_tip,
            "--save",
            self.draft,
            fail=True,
        )
        self.assertFalse((self.report.parent / "team-small-fix.md").exists())

    def test_report_only_commit_never_starts_another_retro(self):
        self.shipped_task("all")
        self.retro("team", "KOF-002", "--save", self.draft)
        tip = self.git("rev-parse", "HEAD").strip()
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
        second = self.publish("fix", push=False)
        self.draft.write_text("## Follow-up 2027-01-02\n\nUser feedback addressed.\n")
        self.retro(*args, second, "--save", self.draft, fail=True)
        self.retro(*args, second, "--follow-up", self.draft)
        updated = self.report.read_text()
        self.assertTrue(updated.startswith(original))
        self.assertIn("User feedback addressed", updated)
        self.assertIn(second, updated)

    def test_team_retro_commits_on_feature_worktree_to_ship_with_feature(self):
        self.shipped_task("all")
        child = self.root.parent / "child"
        self.git("worktree", "add", "-q", "-b", "KOF-005", str(child))
        (child / "feature.txt").write_text("feature work\n")
        subprocess.check_call(["git", "add", "feature.txt"], cwd=child)
        subprocess.check_call(["git", "commit", "-qm", "Feature"], cwd=child)
        feature_tip = subprocess.check_output(
            ["git", "rev-parse", "HEAD"], cwd=child, text=True
        ).strip()
        out = self.retro(
            "team",
            "KOF-005",
            "--after-ship",
            feature_tip,
            "--save",
            self.draft,
            cwd=child,
        )
        child_report = child / "retros/team-KOF-005.md"
        self.assertEqual(out, str(child_report))
        self.assertTrue(child_report.is_file())
        self.assertFalse((self.root / "retros").exists())
        self.assertEqual(
            subprocess.check_output(
                ["git", "show", "--name-only", "--format=", "HEAD"],
                cwd=child,
                text=True,
            ).strip(),
            "retros/team-KOF-005.md",
        )
        self.git("merge", "--ff-only", "KOF-005")
        self.git("worktree", "remove", str(child))
        self.assertTrue((self.root / "retros/team-KOF-005.md").is_file())
        self.assertIn(feature_tip, (self.root / "retros/team-KOF-005.md").read_text())

    def test_detached_head_refuses_commit_and_recovers_on_retry(self):
        tip = self.shipped_task("all")
        self.git("checkout", "-q", "--detach", "HEAD")
        args = ("team", "KOF-002", "--after-ship", tip, "--save", self.draft)
        self.retro(*args, fail=True)
        self.assertTrue(self.report.is_file())
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "")
        self.git("checkout", "-q", "main")
        self.retro(*args)
        self.assertEqual(
            self.git("show", "--name-only", "--format=", "HEAD").strip(),
            "retros/team-KOF-002.md",
        )

    def test_pm_retro_pushes_and_refuses_unrelated_unpushed_commits(self):
        self.shipped_task("all")
        self.retro("pm", "m-0", "--save", self.draft)
        pm_tip = self.git("rev-parse", "HEAD").strip()
        self.assertEqual(self.remote_tip("main"), pm_tip)
        (self.root / "local.txt").write_text("unpushed\n")
        self.publish("local.txt", push=False)
        self.retro("pm", "m-1", "--save", self.draft, fail=True)
        self.assertEqual(self.remote_tip("main"), pm_tip)
        self.assertEqual(
            self.git("show", "--name-only", "--format=", "HEAD").strip(),
            "retros/pm-m-1.md",
        )

    def test_pm_retro_untrusted_remote_refuses_push_and_recovers_on_retry(self):
        tip = self.shipped_task("all")
        self.git("remote", "set-url", "origin", "https://example.org/untrusted.git")
        args = ("pm", "m-0", "--save", self.draft)
        self.retro(*args, fail=True)
        self.assertEqual(self.remote_tip("main"), tip)
        self.git("remote", "set-url", "origin", str(self.origin))
        self.retro(*args)
        self.assertEqual(self.remote_tip("main"), self.git("rev-parse", "HEAD").strip())

    def test_pm_retro_cannot_publish_a_new_branch_or_use_a_stale_tracking_ref(self):
        tip = self.shipped_task("manual", "branch")
        self.git("switch", "-qc", "draft")
        self.retro("pm", "new-branch", "--save", self.draft, fail=True)
        self.assertEqual(self.git("ls-remote", "origin", "refs/heads/draft"), "")
        self.git("switch", "-q", "main")
        self.git("--git-dir", str(self.origin), "update-ref", "-d", "refs/heads/main")
        self.assertEqual(self.git("rev-parse", "origin/main").strip(), tip)
        self.retro("pm", "deleted-branch", "--save", self.draft, fail=True)
        self.assertEqual(self.git("ls-remote", "origin", "refs/heads/main"), "")

    def test_pm_retro_rejects_reverted_changes_in_outgoing_history(self):
        tip = self.shipped_task("manual")
        (self.root / "feature").write_text("private draft")
        self.publish("feature", push=False)
        self.git("revert", "--no-edit", "HEAD")
        self.retro("pm", "release", "--save", self.draft, fail=True)
        self.assertEqual(self.remote_tip(), tip)

    def test_pm_retro_local_policy_change_cannot_enable_direct_push(self):
        tip = self.shipped_task("manual", "pull-request")
        config = self.root / ".agents/project.yaml"
        config.write_text(config.read_text().replace("pull-request", "direct-merge"))
        self.retro("pm", "release", "--save", self.draft, fail=True)
        self.assertEqual(self.remote_tip(), tip)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), tip)

    def test_pm_retro_direct_merge_refuses_another_branch(self):
        tip = self.shipped_task("manual")
        self.git("switch", "-qc", "feature")
        self.git("push", "-q", "origin", "feature")
        self.retro("pm", "release", "--save", self.draft, fail=True)
        self.assertEqual(self.remote_tip(), tip)
        self.assertEqual(self.remote_tip("feature"), tip)

    def test_pm_retro_failed_push_can_retry_the_same_commit(self):
        tip = self.shipped_task("manual")
        hook = self.origin / "hooks/pre-receive"
        hook.write_text("#!/bin/sh\nexit 1\n")
        hook.chmod(0o755)
        args = ("pm", "release", "--save", self.draft)
        self.retro(*args, fail=True)
        report = self.git("rev-parse", "HEAD").strip()
        self.assertNotEqual(report, tip)
        self.assertEqual(self.remote_tip(), tip)
        hook.unlink()
        self.retro(*args)
        self.assertEqual(self.remote_tip(), report)

    def test_pm_retro_cannot_push_another_report(self):
        tip = self.shipped_task("manual")
        self.retro("team", "other", "--save", self.draft)
        self.retro("pm", "release", "--save", self.draft, fail=True)
        self.assertEqual(self.remote_tip(), tip)

    def test_pm_retro_branch_push_and_retry(self):
        self.shipped_task("manual", "branch")
        args = ("pm", "release", "--save", self.draft)
        self.retro(*args)
        tip = self.git("rev-parse", "HEAD").strip()
        self.assertEqual(self.remote_tip(), tip)
        self.retro(*args)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), tip)

    def test_pm_retro_pr_requires_source_branch_and_hands_off_for_review(self):
        tip = self.shipped_task("manual", "pull-request")
        args = ("pm", "release", "--save", self.draft)
        self.retro(*args, fail=True)
        self.assertEqual(self.git("rev-parse", "HEAD").strip(), tip)
        self.git("switch", "-qc", "reports/release")
        self.assertIn("Pending pull-request", self.retro(*args))
        self.assertEqual(self.remote_tip(), tip)
        self.assertEqual(
            self.git("ls-remote", "origin", "refs/heads/reports/release"), ""
        )
        self.assertEqual(
            self.git("show", "HEAD:retros/pm-release.md"), self.draft.read_text()
        )

    def test_pm_retro_custom_leaves_publication_to_guidance(self):
        guidance = self.root / ".agents/team/guidance.md"
        guidance.parent.mkdir()
        guidance.write_text("Open a review in the internal system.")
        tip = self.shipped_task("manual", "custom")
        out = self.retro("pm", "release", "--save", self.draft)
        self.assertIn("Pending custom", out)
        self.assertEqual(self.remote_tip(), tip)
        self.assertNotEqual(self.git("rev-parse", "HEAD").strip(), tip)

    def test_pm_retro_custom_without_a_remote_still_requires_handoff(self):
        guidance = self.root / ".agents/team/guidance.md"
        guidance.parent.mkdir()
        guidance.write_text("Archive the report locally.")
        config = self.root / ".agents/project.yaml"
        config.write_text(config.read_text() + "shipping: {strategy: custom}\n")
        out = self.retro("pm", "release", "--save", self.draft)
        self.assertIn("Pending custom", out)

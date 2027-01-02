"""Read-only project checks with disposable Git roots and simulated execution tools."""

import json
import subprocess
import sys
import tempfile
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import approvals
import project


class ProjectTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name).resolve()
        self.git("init", "-q", "-b", "main")
        self.path = self.root / ".agents/project.yaml"
        self.brief = self.root / ".agents/team/briefs/qa.md"
        self.brief.parent.mkdir(parents=True)
        self.brief.write_text("# Quality assurance\n")
        self.path.write_text(
            "version: 1\nname: Test\nteam:\n"
            "  defaults: {agent: codex, effort: high}\n"
            "  specialists:\n    qa: {effort: medium}\n"
        )

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.root, text=True).strip()

    def test_inheritance_and_repeat_load(self):
        before = self.git("status", "--porcelain", "-uall")
        data = project.load(self.brief.parent)
        self.assertEqual(data, project.load(self.root))
        self.assertEqual(self.git("status", "--porcelain", "-uall"), before)
        cfg = data["config"]
        self.assertEqual(cfg["team"]["lead"], {})
        self.assertEqual(cfg["retros"]["after_ship"], "manual")
        self.assertEqual(
            cfg["team"]["specialists"]["qa"],
            {
                "agent": "codex",
                "effort": "medium",
                "name": "Quality assurance",
                "brief": ".agents/team/briefs/qa.md",
            },
        )
        self.assertEqual(cfg["execution"], {"max_teams": 2, "max_workers": 3})
        self.assertEqual(cfg["shipping"]["strategy"], "disabled")
        self.assertEqual(cfg["shipping"]["authorization"], "explicit")
        self.brief.write_text("# QA\n")
        self.assertNotEqual(data["policy"], project.load(self.root)["policy"])

    def test_vision_is_optional_and_independent_of_roadmap(self):
        before = project.load(self.root)
        vision = self.root / "VISION.md"
        self.assertIsNone(before["vision"])
        self.assertFalse(vision.exists())
        vision.write_text("# Product direction\n")
        local = project.load(self.brief.parent)
        self.assertEqual(local["vision"], "VISION.md")
        self.assertIsNone(local["roadmap"])
        self.assertEqual(local["config"], before["config"])
        self.assertEqual(local["policy"], before["policy"])
        self.assertNotIn("VISION.md", local["inputs"])
        self.assertEqual(vision.read_text(), "# Product direction\n")

    def test_roadmap_is_optional_local_planning_context(self):
        before = project.load(self.root)
        roadmap = self.root / "ROADMAP.md"
        self.assertIsNone(before["roadmap"])
        self.assertFalse(roadmap.exists())
        roadmap.write_text("# Goal\n\n## Now\n")
        local = project.load(self.brief.parent)
        self.assertEqual(local["roadmap"], "ROADMAP.md")
        self.assertEqual(local["config"]["issues"]["backend"], "none")
        self.assertNotIn("ROADMAP.md", local["inputs"])
        self.assertEqual(local["policy"], before["policy"])
        self.assertEqual(roadmap.read_text(), "# Goal\n\n## Now\n")
        (self.root / "VISION.md").write_text("# Outer vision\n")
        self.git("init", "-q", "nested")
        nested = self.root / "nested"
        (nested / ".agents").mkdir()
        (nested / ".agents/project.yaml").write_text("version: 1\nname: Inner\n")
        inner = project.load(nested)
        self.assertIsNone(inner["vision"])
        self.assertIsNone(inner["roadmap"])

    def test_planning_files_must_be_regular_files_in_the_root(self):
        for key in ("vision", "roadmap"):
            with self.subTest(key=key):
                path = self.root / f"{key.upper()}.md"
                path.symlink_to(self.brief)
                self.assertIsNone(project.load(self.root)[key])
                path.unlink()
                path.mkdir()
                self.assertIsNone(project.load(self.root)[key])

    def test_planning_files_do_not_change_backlog_eligibility_or_policy(self):
        original = self.tracked_project()
        docs = self.root / "backlog/docs"
        docs.mkdir()
        for key in ("vision", "roadmap"):
            filename = f"{key.upper()}.md"
            (docs / filename).write_text("# Legacy document\n")
            self.assertIsNone(project.load(self.root)[key])
        for heading in ("First draft", "Updated"):
            (self.root / "VISION.md").write_text(f"# {heading}\n")
            (self.root / "ROADMAP.md").write_text(f"## {heading}\n")
            current = project.load(self.root)
            self.assertEqual(current["vision"], "VISION.md")
            self.assertEqual(current["roadmap"], "ROADMAP.md")
            self.assertEqual(current["policy"], original["policy"])
            self.assertIsNone(project.target_problem(current))

    def test_nested_repo_does_not_inherit_outer_config(self):
        self.git("init", "-q", "nested")
        with self.assertRaisesRegex(ValueError, "project.yaml"):
            project.load(self.root / "nested")

    def test_invalid_configuration(self):
        for extra in (
            "execution: {max_workers: 0}",
            "retros: {after_ship: sometimes}",
            "retros: {after_ship: true}",
            "shipping: {strategy: branch}",
            "shipping: {authorization: true}",
            "shipping: {authorization: always}",
            "shipping: {authorization: after-verification}",
            "issues: {backend: mystery}",
            "worktrees: {allowed: 'false'}",
            "design: {create_tasks_on_approval: true}",
            "team: {lead: {effrot: high}}",
        ):
            self.path.write_text(f"version: 1\nname: Test\n{extra}\n")
            with self.subTest(extra=extra), self.assertRaises(ValueError):
                project.load(self.root)
        self.path.write_text("version: 2\nname: Test\n")
        with self.assertRaisesRegex(ValueError, "version"):
            project.load(self.root)

    def test_missing_and_redirected_brief(self):
        self.brief.unlink()
        with self.assertRaisesRegex(ValueError, "qa.md"):
            project.load(self.root)
        self.brief.symlink_to(self.path)
        with self.assertRaisesRegex(ValueError, "unsafe"):
            project.load(self.root)

    def test_plan_approval_requires_an_approver_even_without_task_creation(self):
        self.tracked_project()
        reader = [sys.executable, "-B", project.__file__, "--require-approver"]
        result = subprocess.run(
            reader, check=False, cwd=self.root, capture_output=True, text=True
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("design.approver", result.stderr)
        policy = self.path.read_text()
        self.path.write_text(policy + '  approver: "  "\n')
        with self.assertRaisesRegex(ValueError, "design.approver"):
            project.load(self.root)
        self.path.write_text(policy + "  approver: Taylor\n")
        data = json.loads(subprocess.check_output(reader, cwd=self.root))
        self.assertEqual(data["config"]["design"]["approver"], "Taylor")

    def test_orca_requires_guide_and_matching_workspace(self):
        def current(path):
            return json.dumps({"result": {"worktree": {"path": str(path)}}})

        with patch.object(
            project,
            "command",
            side_effect=[
                FileNotFoundError(),
                "guide",
                current("/"),
                "guide",
                current(self.root),
            ],
        ) as calls:
            self.assertFalse(project.orca_available(self.root))
            self.assertFalse(project.orca_available(self.root))
            self.assertTrue(project.orca_available(self.root))
            for call in calls.call_args_list:
                self.assertIn(
                    call.args[1:3], [("skills", "get"), ("worktree", "current")]
                )

    @patch.object(project, "orca_available", return_value=False)
    def test_ordinary_team_needs_no_tracker_or_worktree(self, _):
        with patch.object(project.shutil, "which") as which:
            check = project.check(project.load(self.root), True, True)
        which.assert_not_called()
        self.assertEqual(check["execution"], "native")
        self.assertIn("no issue tracker", check["pm_blockers"])
        self.assertIn("project prohibits worktrees", check["pm_blockers"])

    def tracked_project(self):
        self.git("remote", "add", "upstream", "https://example.org/repo")
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "--allow-empty",
            "-qm",
            "Baseline",
        )
        baseline = self.git("rev-parse", "HEAD")
        self.path.write_text(
            self.path.read_text()
            + f"""
worktrees: {{allowed: true}}
issues: {{backend: backlog}}
shipping:
  strategy: direct-merge
  remote: upstream
  base: main
  trusted_url: https://example.org/repo
design:
  baseline: "{baseline}"
"""
        )
        board = self.root / "backlog/config.yml"
        board.parent.mkdir()
        board.write_text(
            "auto_commit: false\ncheck_active_branches: false\nremote_operations: false\n"
        )
        self.git("add", ".agents", "backlog")
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qm",
            "Policy",
        )
        self.git("update-ref", "refs/remotes/upstream/main", "HEAD")
        return project.load(self.root)

    @patch.object(project.shutil, "which", return_value="backlog")
    def test_dispatch_requires_isolation_and_nested_delegation_on_both_routes(self, _):
        data = self.tracked_project()
        for orca in (True, False):
            with patch.object(project, "orca_available", return_value=orca):
                self.assertEqual(
                    project.check(data)["execution"], "orca" if orca else "native"
                )
                self.assertTrue(project.check(data, isolated=True)["pm_blockers"])
                self.assertTrue(project.check(data, nested=True)["pm_blockers"])
                self.assertEqual(project.check(data, True, True)["pm_blockers"], [])
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_auto_ship_requires_a_published_tracked_direct_merge_policy(self):
        original = self.tracked_project()
        self.assertEqual(original["config"]["shipping"]["authorization"], "explicit")
        policy = self.path.read_text().replace(
            "shipping:", "shipping:\n  authorization: after-verification"
        )
        self.path.write_text(policy)
        changed = project.load(self.root)
        self.assertEqual(
            changed["config"]["shipping"]["authorization"], "after-verification"
        )
        self.assertNotEqual(changed["policy"], original["policy"])
        self.assertIsNotNone(project.target_problem(changed))
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qam",
            "Enable verified shipping",
        )
        self.assertIsNotNone(project.target_problem(changed))
        self.git("update-ref", "refs/remotes/upstream/main", "HEAD")
        self.assertIsNone(project.target_problem(project.load(self.root)))
        for before, after in (
            ("direct-merge", "pull-request"),
            ("backend: backlog", "backend: none"),
            ("allowed: true", "allowed: false"),
            ("baseline:", "other:"),
        ):
            with self.subTest(before=before), self.assertRaises(ValueError):
                self.path.write_text(policy.replace(before, after))
                project.load(self.root)

    def approval_cli(self, *args, cwd=None, error=None):
        result = subprocess.run(
            [sys.executable, "-B", approvals.__file__, *args],
            cwd=cwd or self.root,
            check=False,
            capture_output=True,
            text=True,
        )
        if error:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(error, result.stderr)
            return
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads(result.stdout)

    def levels_project(self):
        self.tracked_project()
        self.approval_cli(
            "boost", "4", "--by", "Taylor", "--for", "1h", error="Levels not enabled"
        )
        policy = self.path.read_text().replace(
            "shipping:", "shipping:\n  authorization: levels"
        )
        self.path.write_text(policy)
        with self.assertRaisesRegex(ValueError, "design.approver"):
            project.load(self.root)
        self.path.write_text(policy + "  approver: Taylor\n")
        self.approval_cli("status", error="unverified")
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qam",
            "Enable levels",
        )
        self.git("update-ref", "refs/remotes/upstream/main", "HEAD")

    def test_boost_survives_restart_and_is_shared_with_lead_until_reset(self):
        self.levels_project()
        cli = self.approval_cli
        self.assertEqual(cli("status"), {"level": 2, "grant": "normal"})
        self.assertFalse((self.root / ".git/pm-boost.json").exists())
        cli("check", "2", "--grant", "normal")
        cli("check", "3", "--grant", "normal", error="Escalate")
        cli("boost", "4", "--by", "Other", "--for", "1h", error="Wrong project")
        child = self.root / "lead"
        self.git("worktree", "add", "-q", "--detach", str(child), "HEAD")
        three = cli("boost", "3", "--by", "Taylor", "--for", "4h")
        self.assertEqual(cli("status", cwd=child), three)
        self.assertEqual(
            cli("check", "3", "--grant", three["grant"])["decision"], "discretionary"
        )
        cli("check", "4", "--grant", three["grant"], error="Escalate")
        cli("boost", "4", "--by", "Taylor", "--for", "4h", cwd=child, error="primary")
        end = datetime.now(timezone.utc) + timedelta(hours=1)
        four = cli("boost", "4", "--by", "Taylor", "--until", end.isoformat())
        cli("check", "2", "--grant", three["grant"], error="authority changed")
        for level in ("1", "2", "3", "4"):
            args = ("check", level, "--grant", four["grant"])
            cli(*args, error="positive recommendation")
            self.assertEqual(
                cli(*args, "--positive", cwd=child)["decision"], "automatic"
            )
        cli("reset")
        cli(*args, "--positive", cwd=child, error="authority changed")
        self.assertEqual(cli("status", cwd=child)["level"], 2)
        self.assertEqual(self.git("diff", "--name-only"), "")

    def test_expiration_invalidates_even_lower_level_confirmation(self):
        now = datetime.now(timezone.utc)
        for duration in ("0h", "-1d", "3", "never"):
            with self.assertRaises(ValueError):
                approvals.deadline(now, duration)
        for until in (now.isoformat(), "2030-12-01T10:00"):
            with self.assertRaises(ValueError):
                approvals.deadline(now, until=until)
        self.levels_project()
        state = self.approval_cli("boost", "4", "--by", "Taylor", "--for", "30m")
        scope = {key: state[key] for key in ("policy", "workflow", "by")}
        path = self.root / ".git/pm-boost.json"
        end = datetime.fromisoformat(state["expires"])
        self.assertEqual(
            end - datetime.fromisoformat(state["issued"]), timedelta(minutes=30)
        )
        with self.assertRaisesRegex(ValueError, "scope changed"):
            approvals.current(
                path, dict(scope, policy="different"), end - timedelta(seconds=1)
            )
        expired = approvals.current(path, scope, end)
        self.assertEqual(expired["level"], 2)
        with self.assertRaisesRegex(ValueError, "authority changed"):
            approvals.check(expired, 2, state["grant"], True)
        path.write_text("{}")
        self.approval_cli("status", error="Invalid PM boost")
        self.path.write_text("broken")
        self.approval_cli("reset")
        self.assertFalse(path.exists())

    def test_unpublished_policy_and_changed_push_url_block_dispatch(self):
        data = self.tracked_project()
        self.assertIsNone(project.target_problem(data))
        self.brief.write_text("# Edited QA\n")
        self.assertIsNotNone(project.target_problem(data))
        self.git("add", ".agents")
        self.assertIsNotNone(project.target_problem(data))
        self.git("remote", "set-url", "--push", "upstream", "https://example.org/other")
        self.assertIn("destination", project.target_problem(data))

    def test_design_guide_in_both_worktree_and_index_must_match_target(self):
        self.tracked_project()
        guide = self.root / "docs/guide.md"
        guide.parent.mkdir()
        guide.write_text("Reviewed")
        self.path.write_text(self.path.read_text() + "  guide: docs/guide.md\n")
        self.git("add", "docs", ".agents")
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qm",
            "Guide",
        )
        self.git("update-ref", "refs/remotes/upstream/main", "HEAD")
        self.assertIsNone(project.target_problem(project.load(self.root)))
        guide.write_text("Draft")
        self.assertIsNotNone(project.target_problem(project.load(self.root)))
        self.git("add", "docs")
        guide.write_text("Reviewed")
        self.assertIsNotNone(project.target_problem(project.load(self.root)))

    def test_untracked_brief_blocks_dispatch(self):
        data = self.tracked_project()
        self.brief.with_name("other.md").write_text("# Other")
        self.assertIsNotNone(project.target_problem(data))

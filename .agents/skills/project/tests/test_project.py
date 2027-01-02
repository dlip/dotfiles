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
        self.assertEqual(cfg["development"], "prototype")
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
        self.assertEqual(cfg["shipping"], {"strategy": "disabled"})
        self.brief.write_text("# QA\n")
        changed = project.load(self.root)
        self.assertEqual(data["policy"], changed["policy"])
        self.assertNotEqual(data["verification"], changed["verification"])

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
            "development: poc",
            "development: false",
            "development: null",
            "development: {stage: prototype}",
            "execution: {max_workers: 0}",
            "retros: {after_ship: sometimes}",
            "retros: {after_ship: true}",
            "shipping: {strategy: branch}",
            "shipping: {authorization: levels}",
            "shipping: {lock: other.lock}",
            "design: {guide: guide.md}",
            "spec: {approver: Taylor}",
            "issues: {backend: mystery}",
            "worktrees: {allowed: 'false'}",
            "spec: {create_tasks_on_approval: true}",
            "team: {lead: {effrot: high}}",
        ):
            self.path.write_text(f"version: 1\nname: Test\n{extra}\n")
            with self.subTest(extra=extra), self.assertRaises(ValueError):
                project.load(self.root)
        self.path.write_text("version: 2\nname: Test\n")
        with self.assertRaisesRegex(ValueError, "version"):
            project.load(self.root)

    def test_stage_changes_checks_not_authority_or_explicit_settings(self):
        base = self.path.read_text() + "retros: {after_ship: all}\n"
        self.path.write_text(base)
        original = project.load(self.root)
        hashes = set()
        for stage in ("prototype", "alpha", "production"):
            self.path.write_text(base + f"development: {stage}\n")
            data = project.load(self.root)
            self.assertEqual(
                data["config"], dict(original["config"], development=stage)
            )
            self.assertEqual(data["policy"], original["policy"])
            hashes.add(data["verification"])
            if stage == "prototype":
                self.assertEqual(data, original)
        self.assertEqual(len(hashes), 3)

    def test_stage_requires_publication_and_reassessment_not_a_new_grant(self):
        before = self.tracked_project()
        cli = self.approval_cli
        grant = cli("boost", "3", "1h")
        self.path.write_text(self.path.read_text() + "development: alpha\n")
        self.assertIsNotNone(project.target_problem(project.load(self.root)))
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qam",
            "Change development stage",
        )
        self.git("update-ref", "refs/remotes/upstream/main", "HEAD")
        self.assertEqual(cli("status"), grant)
        args = ("check", "3", "--grant", grant["grant"], "--verification")
        cli(*args, before["verification"], error="reassess affected evidence")
        cli(*args, project.load(self.root)["verification"])

    def test_missing_and_redirected_brief(self):
        self.brief.unlink()
        with self.assertRaisesRegex(ValueError, "qa.md"):
            project.load(self.root)
        self.brief.symlink_to(self.path)
        with self.assertRaisesRegex(ValueError, "unsafe"):
            project.load(self.root)

    def test_spec_has_no_approval_settings_with_or_without_backlog(self):
        self.assertEqual(project.load(self.root)["config"]["spec"], {})
        tracked = self.tracked_project()
        self.assertEqual(
            tracked["config"]["spec"], {"baseline": self.git("rev-parse", "HEAD^")}
        )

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
spec:
  baseline: "{baseline}"
"""
        )
        board = self.root / "backlog/config.yml"
        board.parent.mkdir()
        board.write_text(
            "statuses: [Approved, In Progress, In Review, Awaiting Ship, Done]\n"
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

    @patch.object(project, "orca_available", return_value=False)
    def test_dispatch_requires_the_review_column(self, _):
        data = self.tracked_project()
        data["config"]["issues"]["board"]["statuses"].remove("In Review")
        blockers = project.check(data, nested=True, isolated=True)["pm_blockers"]
        self.assertTrue(any("In Review" in problem for problem in blockers))

    def test_delegation_requires_a_tracked_isolated_direct_merge_target(self):
        baseline = self.tracked_project()["config"]["spec"]["baseline"]
        policy = self.path.read_text()
        for before, after in (
            ("direct-merge", "pull-request"),
            ("backend: backlog", "backend: none"),
            ("allowed: true", "allowed: false"),
            (f'spec:\n  baseline: "{baseline}"', ""),
        ):
            with self.subTest(before=before):
                self.path.write_text(policy.replace(before, after))
                self.approval_cli("status", error="PM delegation requires")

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

    @patch.object(project, "orca_available", return_value=False)
    def test_pause_blocks_only_new_dispatch_until_explicit_run(self, _):
        self.tracked_project()
        cli = self.approval_cli
        child = self.root / "lead"
        self.git("worktree", "add", "-q", "--detach", str(child), "HEAD")
        before = project.load(self.root)
        cli("dispatch")
        grant = cli("boost", "3", "4h")
        for _ in range(2):
            self.assertTrue(cli("pause")["dispatch_paused"])
        paused = project.load(child)
        self.assertTrue(paused["dispatch_paused"])
        for key in ("policy", "workflow", "verification"):
            self.assertEqual(before[key], paused[key])
        blockers = project.check(paused, True, True)["pm_blockers"]
        self.assertTrue(any("paused" in problem for problem in blockers))
        cli("dispatch", error="paused")
        cli("dispatch", cwd=child, error="paused")
        self.git("init", "-q", "unrelated")
        self.assertFalse(
            cli("dispatch", cwd=self.root / "unrelated")["dispatch_paused"]
        )
        cli("run", cwd=child, error="primary")
        cli("pause", cwd=child, error="primary")
        cli("check", "3", "--grant", grant["grant"])
        cli("boost", "4h")
        cli("dispatch", error="paused")
        cli("reset")
        cli("dispatch", error="paused")
        cli("check", "2", "--grant", "normal")
        self.assertFalse(cli("run")["dispatch_paused"])
        cli("dispatch")
        self.assertFalse(project.load(child)["dispatch_paused"])
        self.assertEqual(self.git("diff", "--name-only"), "")

    def test_duration_only_boost_defaults_to_three_and_four_is_explicit(self):
        self.tracked_project()
        cli = self.approval_cli
        for args in (("4h",), ("3", "4h"), ("--for", "4h")):
            self.assertEqual(cli("boost", *args)["level"], 3)
        cli("boost", "4", error="duration")
        cli("boost", "4h", "--for", "3h", error="only once")
        cli("boost", "2", "1h", error="duration")
        self.assertEqual(cli("status")["level"], 3)
        self.assertEqual(cli("boost", "4", "8h")["level"], 4)

    def test_verification_changes_recheck_evidence_without_replacing_grant(self):
        before = self.tracked_project()
        cli = self.approval_cli
        grant = cli("boost", "3", "1h")
        self.brief.write_text("# QA\nCheck contact.\n")
        self.git(
            "-c",
            "user.name=Test",
            "-c",
            "user.email=test@example.org",
            "-c",
            "commit.gpgsign=false",
            "commit",
            "-qam",
            "Revise QA",
        )
        self.git("update-ref", "refs/remotes/upstream/main", "HEAD")
        self.assertEqual(cli("status"), grant)
        args = ("check", "2", "--grant", grant["grant"], "--verification")
        cli(*args, before["verification"], error="reassess affected evidence")
        cli(*args, project.load(self.root)["verification"])
        self.path.write_text(self.path.read_text().replace("direct-merge", "branch"))
        self.assertNotEqual(project.load(self.root)["policy"], before["policy"])
        cli("status", error="PM delegation requires")

    def test_mixed_guidance_is_split_at_verification_boundary(self):
        guidance = self.brief.parent.parent / "guidance.md"
        guidance.write_text("# Team\nPM publishes.\n## Verification plan\nTest A.\n")
        before = project.load(self.root)
        guidance.write_text("# Team\nPM publishes.\n## Verification plan\nTest B.\n")
        checks = project.load(self.root)
        self.assertEqual(before["policy"], checks["policy"])
        self.assertNotEqual(before["verification"], checks["verification"])
        guidance.write_text("# Team\nDo not publish.\n## Verification plan\nTest B.\n")
        changed = project.load(self.root)
        self.assertNotEqual(checks["policy"], changed["policy"])
        self.assertEqual(checks["verification"], changed["verification"])

    def test_unpublished_policy_blocks_boost(self):
        self.tracked_project()
        self.brief.write_text("# Different QA requirements\n")
        self.approval_cli("boost", "4", "--for", "1h", error="unverified")
        self.assertFalse((self.root / ".git/pm-boost.json").exists())

    def test_boost_survives_restart_and_is_shared_with_lead_until_reset(self):
        self.tracked_project()
        cli = self.approval_cli
        self.assertEqual(cli("status"), {"level": 2, "grant": "normal"})
        self.assertFalse((self.root / ".git/pm-boost.json").exists())
        cli("check", "2", "--grant", "normal")
        cli("check", "3", "--grant", "normal", error="Escalate")
        child = self.root / "lead"
        self.git("worktree", "add", "-q", "--detach", str(child), "HEAD")
        three = cli("boost", "3", "--for", "4h")
        self.assertEqual(cli("status", cwd=child), three)
        self.assertEqual(
            cli("check", "3", "--grant", three["grant"])["decision"], "discretionary"
        )
        cli("check", "4", "--grant", three["grant"], error="Escalate")
        cli("boost", "4", "--for", "4h", cwd=child, error="primary")
        end = datetime.now(timezone.utc) + timedelta(hours=1)
        four = cli("boost", "4", "--until", end.isoformat())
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
        self.tracked_project()
        state = self.approval_cli("boost", "4", "--for", "30m")
        scope = {key: state[key] for key in ("policy", "workflow")}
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

    def test_spec_guide_edits_are_documentation_not_authority(self):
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
        original = project.load(self.root)
        grant = self.approval_cli("boost", "1h")
        guide.write_text("Draft")
        changed = project.load(self.root)
        self.assertNotEqual(changed["documentation"], original["documentation"])
        for key in ("policy", "workflow", "verification"):
            self.assertEqual(changed[key], original[key])
        self.assertIsNone(project.target_problem(changed))
        self.git("add", "docs")
        self.assertEqual(self.approval_cli("status"), grant)

    def test_untracked_brief_blocks_dispatch(self):
        data = self.tracked_project()
        self.brief.with_name("other.md").write_text("# Other")
        self.assertIsNotNone(project.target_problem(data))

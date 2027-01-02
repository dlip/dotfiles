"""Exercise the Backlog.md commands used by the shared skills on disposable boards."""

import json
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


class BacklogWorkflow(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.cli("init", "Example", "--defaults", "--no-git", "--no-agent-instructions",
                 "--check-branches", "false", "--include-remote", "false")
        config = self.root / "backlog/config.yml"
        fields = {
            "statuses": ["Approved", "In Progress", "In Review", "Awaiting Ship", "Done"],
            "default_status": "Approved",
            "priorities": ["P0", "P1", "P2", "P3"],
        }
        lines = [line for line in config.read_text().splitlines()
                 if line.partition(":")[0] not in fields]
        lines.extend(f"{k}: {json.dumps(v)}" for k, v in fields.items())
        config.write_text("\n".join(lines) + "\n")

    def cli(self, *args, cwd=None):
        return subprocess.check_output(
            ["backlog", *args], cwd=cwd or self.root, stderr=subprocess.PIPE, text=True
        )

    def ready(self, cwd=None):
        result = self.cli("task", "list", "--ready", "--unassigned",
                          "--sort", "priority", "--json", cwd=cwd)
        return [t["id"] for t in json.loads(result)["tasks"]]

    def view(self, kind, record):
        key = "document" if kind == "doc" else kind
        return json.loads(self.cli(kind, "view", record, "--json"))[key]

    def test_draft_promotion_and_document_drift(self):
        self.cli("doc", "create", "Movement", "-p", "motion", "-c", "Walk")
        self.cli("draft", "create", "Walk", "-l", "review")
        self.cli("draft", "edit", "DRAFT-1", "--doc", "doc-1", "--priority", "P2",
                 "--ac", "The actor moves", "--remove-label", "review")
        self.assertEqual(self.ready(), [])
        self.cli("draft", "promote", "DRAFT-1")
        self.assertEqual(self.ready(), ["TASK-1"])
        self.assertEqual(self.view("task", "TASK-1")["status"], "Approved")
        self.assertEqual(self.view("task", "TASK-1")["documentation"], ["doc-1"])
        rev = self.view("doc", "doc-1")["revision"]
        self.cli("doc", "edit", "doc-1", "--revision", rev, "--content", "Run")
        with self.assertRaises(subprocess.CalledProcessError):
            self.cli("doc", "edit", "doc-1", "--revision", rev, "--content", "Walk")

    def test_stale_claim_and_duplicate_dispatch(self):
        self.cli("task", "create", "Paint", "--priority", "P0")
        rev = self.view("task", "TASK-1")["revision"]
        self.cli("task", "edit", "TASK-1", "--revision", rev,
                 "--assignee", "@one", "--status", "In Progress")
        self.assertEqual(self.ready(), [])
        with self.assertRaises(subprocess.CalledProcessError):
            self.cli("task", "edit", "TASK-1", "--revision", rev,
                     "--assignee", "@two", "--status", "In Progress")
        self.assertEqual(self.view("task", "TASK-1")["assignees"], ["@one"])

    def test_release_known_failed_start(self):
        self.cli("task", "create", "Sample")
        original = self.view("task", "TASK-1")["revision"]
        self.cli("task", "edit", "TASK-1", "--revision", original,
                 "--assignee", "@one", "--status", "In Progress")
        claim = self.view("task", "TASK-1")
        release = ("task", "edit", "TASK-1", "--revision", claim["revision"],
                   "--status", "Approved", "--clear-assignees")
        with self.assertRaises(subprocess.CalledProcessError) as error:
            self.cli(*release)
        token = re.search(r"--take-over (\w+)", error.exception.stderr).group(1)
        self.assertEqual(self.view("task", "TASK-1")["assignees"], ["@one"])
        self.cli(*release, "--take-over", token)
        self.assertEqual(self.ready(), ["TASK-1"])
        self.assertEqual(self.view("task", "TASK-1")["revision"], original)

    def test_review_and_rework_keep_the_claim_and_block_dependents(self):
        self.cli("task", "create", "CSV export", "--ac", "One header")
        self.cli("task", "create", "Download", "--dep", "TASK-1")
        self.assertEqual(self.ready(), ["TASK-1"])

        def transition(status, *edits):
            revision = self.view("task", "TASK-1")["revision"]
            self.cli("task", "edit", "TASK-1", "--revision", revision,
                     "--status", status, *edits)
            task = self.view("task", "TASK-1")
            self.assertEqual(task["status"], status)
            self.assertEqual(task["assignees"], ["@lead"])
            self.assertEqual(self.ready(), ["TASK-2"] if status == "Done" else [])
            return task

        transition("In Progress", "--assignee", "@lead", "--plan", "Test pagination")
        transition("In Review", "--check-ac", "1")
        task = transition("In Progress", "--uncheck-ac", "1", "--notes", "QA found a duplicate")
        self.assertEqual(task["acceptanceCriteriaCompleted"], 0)
        transition("In Review", "--check-ac", "1")
        transition("Awaiting Ship")
        task = transition("In Progress", "--uncheck-ac", "1", "--notes", "User requested a fix")
        self.assertEqual(task["acceptanceCriteriaCompleted"], 0)
        transition("In Review", "--check-ac", "1")
        transition("Awaiting Ship")
        transition("Done", "--final-summary", "Verified delivery")

    def test_authorized_delivery_can_close_directly_from_review(self):
        self.cli("task", "create", "Export", "--ac", "One header")
        self.cli("task", "edit", "TASK-1", "--status", "In Progress", "-a", "@lead")
        self.cli("task", "edit", "TASK-1", "--status", "In Review", "--check-ac", "1")
        task = self.view("task", "TASK-1")
        self.assertEqual(task["status"], "In Review")
        self.cli("task", "edit", "TASK-1", "--revision", task["revision"],
                 "--append-notes", "Fixture: authorized, integration verified",
                 "--status", "Done", "--final-summary", "Delivered")
        task = self.view("task", "TASK-1")
        self.assertEqual(task["status"], "Done")
        self.assertIn("authorized, integration verified", task["implementationNotes"])

    def test_approval_receipts_preserve_levels_and_previous_evidence(self):
        description = "Keep frame timing.\n\n## Approvals\n- visual L3: Pose\n- ship L2: Merge"
        self.cli("task", "create", "Pose", "-d", description, "--ac", "Timing matches")
        decision = "visual L3 accepted by PM at L4 (automatic), grant abc, QA on v1"
        for note in ("Independent QA passed on v1", decision, "v2 invalidates visual"):
            task = self.view("task", "TASK-1")
            self.cli("task", "edit", "TASK-1", "--revision", task["revision"],
                     "--append-notes", note)
        task = self.view("task", "TASK-1")
        self.assertIn(description, task["description"])
        self.assertIn("Independent QA passed", task["implementationNotes"])
        self.assertIn(decision, task["implementationNotes"])
        self.assertIn("invalidates visual", task["implementationNotes"])
        self.assertEqual(task["acceptanceCriteriaCompleted"], 0)

    def test_priority_join_and_checkout_isolation(self):
        self.cli("task", "create", "First", "--priority", "P2", "--ac", "Check first")
        self.cli("task", "create", "Second", "--priority", "P0")
        self.cli("task", "create", "Both", "--dep", "TASK-1", "--dep", "TASK-2")
        self.cli("doctor")
        self.assertEqual(self.ready(), ["TASK-2", "TASK-1"])
        self.cli("task", "edit", "TASK-2", "--status", "Done", "--final-summary", "Verified")
        self.cli("task", "edit", "TASK-1", "--status", "In Progress", "--plan", "Verify")
        self.cli("task", "edit", "TASK-1", "--status", "In Review")
        self.assertEqual(self.ready(), [])
        self.cli("task", "edit", "TASK-1", "--status", "Awaiting Ship")
        self.assertEqual(self.ready(), [])
        with self.assertRaises(subprocess.CalledProcessError):
            self.cli("task", "edit", "TASK-1", "--status", "Done")
        other = self.root / "isolated"
        shutil.copytree(self.root / "backlog", other / "backlog")
        finish = ("task", "edit", "TASK-1", "--check-ac", "1", "--status", "Done",
                  "--final-summary", "Verified")
        self.cli(*finish, cwd=other)
        self.assertEqual(self.ready(other), ["TASK-3"])
        self.assertEqual(self.ready(), [])
        self.cli(*finish)
        self.assertEqual(self.ready(), ["TASK-3"])


if __name__ == "__main__":
    unittest.main()

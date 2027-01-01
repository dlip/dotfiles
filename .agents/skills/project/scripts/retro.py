"""Print or persist and commit a Markdown retrospective in the current Git checkout."""

import argparse
import fcntl
import os
import re
import subprocess
from datetime import date
from pathlib import Path

from project import command, load, remote_matches, require, verify_policy


def destination(kind, key):
    require(
        re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]{0,119}", key),
        "Use an issue ID, milestone ID or short stable slug",
    )
    root = Path(command("git", "rev-parse", "--show-toplevel")).resolve()
    require(
        (root / ".agents/project.yaml").is_file(),
        "Missing project configuration in current checkout",
    )
    path = root / "retros" / f"{kind}-{key}.md"
    require(
        not path.parent.is_symlink() and not path.is_symlink(),
        "Refusing a redirected retrospective path",
    )
    require(not path.exists() or path.is_file(), "Expected a Markdown file")
    return path


def automatic_skip(path, commit, substantial):
    """Check policy and local feature commit before shipping the branch."""
    root = path.parent.parent
    cfg = load(root)["config"]
    mode = cfg["retros"]["after_ship"]
    if mode == "manual" or (mode == "substantial" and not substantial):
        return "outside project policy"

    require(
        re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", commit),
        "Use the full shipped commit ID",
    )
    require(
        command("git", "cat-file", "-t", commit, cwd=root) == "commit",
        "Expected a commit",
    )
    on_branch = subprocess.run(
        ["git", "merge-base", "--is-ancestor", commit, "HEAD"],
        check=False,
        cwd=root,
        capture_output=True,
    )
    require(on_branch.returncode == 0, "Commit is not on the current branch")
    rel = path.relative_to(root).as_posix()
    if (
        path.exists()
        and ship_marker(commit) in path.read_text(encoding="utf-8")
        and not command("git", "status", "--porcelain", "--", rel, cwd=root)
    ):
        return "already recorded"

    ship = cfg["shipping"]
    require(ship["strategy"] != "disabled", "Shipping is disabled")
    changes = command(
        "git",
        "diff-tree",
        "--root",
        "--no-commit-id",
        "-r",
        "-m",
        "--name-only",
        "--no-renames",
        "-z",
        commit,
        cwd=root,
    )
    if not any(name and not name.startswith("retros/") for name in changes.split("\0")):
        return "no changes outside retros/"
    return None


def ship_marker(commit):
    return f"<!-- dlip:after-ship {commit} -->"


def save(path, draft, follow_up, commit=None):
    body = draft.read_text(encoding="utf-8").strip()
    require(body, "Refusing an empty report")
    if commit:
        body += "\n\n" + ship_marker(commit)
    root = path.parent.parent
    ignored = subprocess.run(
        ["git", "check-ignore", "-q", "--", path.relative_to(root)],
        check=False,
        cwd=root,
    )
    require(ignored.returncode == 1, "Report path ignored or Git visibility unknown")
    if not follow_up:
        if path.exists():
            require(
                path.read_text(encoding="utf-8").strip() == body,
                "Report exists. Review it and use --follow-up for new findings",
            )
            return
        path.parent.mkdir(exist_ok=True)
        with path.open("x", encoding="utf-8") as report:
            report.write(body + "\n")
        return

    heading, _, notes = body.partition("\n")
    require(
        re.fullmatch(r"## Follow-up \d{4}-\d{2}-\d{2}", heading) and notes.strip(),
        "Start with '## Follow-up YYYY-MM-DD' followed by findings",
    )
    date.fromisoformat(heading.split()[-1])
    # Never truncate an earlier report, including manually added notes.
    with path.open("r+", encoding="utf-8") as report:
        require(
            os.fstat(report.fileno()).st_nlink == 1, "Refusing a hard-linked report"
        )
        previous = report.read()
        if body not in re.split(r"\n+(?=## Follow-up )", previous.rstrip()):
            report.seek(0, os.SEEK_END)
            report.write(("\n" if previous.endswith("\n") else "\n\n") + body + "\n")


def git_network(*args, cwd):
    return command("git", *args, cwd=cwd, timeout=60)


def commit_report(root, rel, message):
    status = command("git", "status", "--porcelain", "--", rel, cwd=root)
    if not status:
        return
    untracked = status.startswith("??")
    if untracked:
        command("git", "add", "-N", "--", rel, cwd=root)
    try:
        command("git", "commit", "--only", "-m", message, "--", rel, cwd=root)
    except (ValueError, subprocess.TimeoutExpired):
        if untracked:
            subprocess.run(
                ["git", "reset", "-q", "--", rel],
                check=False,
                cwd=root,
                capture_output=True,
            )
        raise


def fetch_report_base(project, branch):
    root = project["root"]
    ship = project["config"]["shipping"]
    require(remote_matches(root, ship), "Remote differs from trusted destination")
    remote = ship["remote"]
    ref = f"refs/remotes/{remote}/{branch}"
    git_network(
        "fetch", "--no-tags", "--", remote, f"refs/heads/{branch}:{ref}", cwd=root
    )
    tip = command("git", "rev-parse", "--verify", ref, cwd=root)
    head = command("git", "rev-parse", "HEAD", cwd=root)
    verify_policy(project, tip)
    if head != tip and command("git", "merge-base", head, tip, cwd=root) == head:
        command("git", "merge", "--ff-only", tip, cwd=root)
    return tip


def verify_report_history(root, tip, head, rel):
    """A net diff can hide reverted changes, merges or unrelated reports."""
    command("git", "merge-base", "--is-ancestor", tip, head, cwd=root)
    commits = command("git", "rev-list", "--parents", f"{tip}..{head}", cwd=root)
    for entry in commits.splitlines():
        commit, *parents = entry.split()
        require(len(parents) == 1, f"Unexpected history at {commit}")
        changed = command(
            "git",
            "diff-tree",
            "-r",
            "--no-renames",
            "--name-only",
            "-z",
            parents[0],
            commit,
            cwd=root,
        )
        require(changed == rel + "\0", f"Refusing to push unrelated commit {commit}")


def push_report(root, ship, branch, tip, rel):
    head = command("git", "rev-parse", "HEAD", cwd=root)
    if head == tip:
        return
    verify_report_history(root, tip, head, rel)
    remote = ship["remote"]
    ref = f"refs/heads/{branch}"
    require(remote_matches(root, ship), "Remote differs from trusted destination")
    git_network("push", "--no-follow-tags", "--", remote, f"{head}:{ref}", cwd=root)
    actual = git_network(
        "ls-remote", "--exit-code", "--refs", "--", remote, ref, cwd=root
    )
    require(actual == f"{head}\t{ref}", f"Unverified report delivery on {branch}")


def publish_report(path, args):
    root = path.parent.parent
    rel = path.relative_to(root).as_posix()
    project = load(root)
    ship = project["config"]["shipping"]
    strategy = ship["strategy"] if args.kind == "pm" else "disabled"
    common = Path(
        command(
            "git", "rev-parse", "--path-format=absolute", "--git-common-dir", cwd=root
        )
    )
    lock_path = common / ship.get("lock", "dlip-ship.lock")
    with lock_path.open("a+", encoding="utf-8") as lock_file:
        fcntl.flock(lock_file.fileno(), fcntl.LOCK_EX)
        branch = command("git", "branch", "--show-current", cwd=root)
        if strategy == "pull-request":
            require(branch != ship["base"], "Use a report source branch for the PR")
        if strategy == "direct-merge":
            require(
                branch == ship["base"],
                "Run the PM retrospective on the configured base",
            )
        tip = None
        if strategy in ("branch", "direct-merge"):
            require(branch, "Refusing to publish from detached HEAD")
            tip = fetch_report_base(project, branch)
            # A fast-forward can replace the report directory or file.
            destination(args.kind, args.key)

        follow_up = args.follow_up is not None
        save(path, args.save or args.follow_up, follow_up, args.after_ship)
        require(branch, "Refusing to commit a retrospective on a detached HEAD")
        action = "follow-up" if follow_up else "save"
        commit_report(root, rel, f"retro({args.kind}): {action} {args.key}")
        if tip:
            push_report(root, ship, branch, tip, rel)
        elif strategy in ("pull-request", "custom"):
            print(
                f"Pending {strategy} delivery. Follow the project shipping procedure."
            )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=["team", "pm"])
    parser.add_argument("key")
    parser.add_argument(
        "--after-ship",
        metavar="COMMIT",
        help="apply the automatic team policy before shipping the reviewed commit",
    )
    parser.add_argument(
        "--substantial",
        action="store_true",
        help="the shipped team task was substantial",
    )
    action = parser.add_mutually_exclusive_group()
    action.add_argument(
        "--save", type=Path, help="create a report from a Markdown draft"
    )
    action.add_argument(
        "--follow-up", type=Path, help="append a dated Markdown section"
    )
    args = parser.parse_args()
    try:
        require(
            not args.substantial or args.after_ship,
            "--substantial requires --after-ship",
        )
        require(
            args.after_ship is None or args.kind == "team",
            "Only team tasks have automatic retros",
        )
        target = destination(args.kind, args.key)
        if args.after_ship is not None:
            reason = automatic_skip(target, args.after_ship, args.substantial)
            if reason:
                print(f"Skipped: {reason}")
                raise SystemExit(0)
        if args.save or args.follow_up:
            publish_report(target, args)
        print(target)
    except (OSError, ValueError, subprocess.TimeoutExpired) as exc:
        parser.error(str(exc))

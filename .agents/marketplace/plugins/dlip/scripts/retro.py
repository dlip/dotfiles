"""Print or persist, commit and push a Markdown retrospective in the primary Git checkout."""

import argparse
import fcntl
import os
import re
import subprocess
from datetime import date
from pathlib import Path

from project import command, load, require


def destination(kind, key):
    require(
        re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]{0,119}", key),
        "Use an issue ID, milestone ID or short stable slug",
    )
    # Git lists the primary worktree first. Never save in a disposable child.
    listing = command("git", "worktree", "list", "--porcelain", "-z")
    first = listing.split("\0\0", 1)[0].split("\0")
    require(
        first[0].startswith("worktree ") and "bare" not in first,
        "A primary checkout is required",
    )
    root = Path(first[0].removeprefix("worktree "))
    require(
        (root / ".agents/project.yaml").is_file(),
        "Missing primary project configuration",
    )
    common = ("git", "rev-parse", "--path-format=absolute", "--git-common-dir")
    require(
        Path(command(*common)).samefile(command(*common, cwd=root)),
        "Primary checkout belongs to a different repository",
    )
    path = root / "retros" / f"{kind}-{key}.md"
    require(
        not path.parent.is_symlink() and not path.is_symlink(),
        "Refusing a redirected retrospective path",
    )
    require(not path.exists() or path.is_file(), "Expected a Markdown file")
    return path


def automatic_skip(path, commit, substantial):
    """Check policy and local delivery evidence after the Lead verifies shipping."""
    cfg = load()["config"]
    mode = cfg["retros"]["after_ship"]
    if mode == "manual" or (mode == "substantial" and not substantial):
        return "outside project policy"

    require(
        re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", commit),
        "Use the full shipped commit ID",
    )
    require(command("git", "cat-file", "-t", commit) == "commit", "Expected a commit")
    root = path.parent.parent
    rel = path.relative_to(root).as_posix()
    ship = cfg["shipping"]
    if (
        path.exists()
        and ship_marker(commit) in path.read_text(encoding="utf-8")
        and not command("git", "status", "--porcelain", "--", rel, cwd=root)
        and is_published(root, ship)
    ):
        return "already recorded"

    ship = cfg["shipping"]
    strategy = ship["strategy"]
    require(strategy != "disabled", "Shipping is disabled")
    if strategy in ("branch", "direct-merge"):
        branch = (
            ship["base"]
            if strategy == "direct-merge"
            else command("git", "branch", "--show-current")
        )
        require(branch, "Cannot verify a detached branch")
        target = f"refs/remotes/{ship['remote']}/{branch}"
        published = subprocess.run(
            ["git", "merge-base", "--is-ancestor", commit, target],
            check=False,
            capture_output=True,
        )
        require(published.returncode == 0, f"Delivery unverified on {target}")
    # PR and custom stopping points require the Lead's provider-specific receipt.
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


def is_published(root, ship):
    if ship["strategy"] == "disabled" or "remote" not in ship:
        return True
    branch = command("git", "branch", "--show-current", cwd=root)
    if not branch:
        return False
    remote_ref = f"refs/remotes/{ship['remote']}/{branch}"
    check = subprocess.run(
        ["git", "merge-base", "--is-ancestor", "HEAD", remote_ref],
        check=False,
        cwd=root,
        capture_output=True,
    )
    return check.returncode == 0


def git_network(*args, cwd):
    result = subprocess.run(
        ("git", *args), check=False, cwd=cwd, text=True, capture_output=True, timeout=60
    )
    require(result.returncode == 0, result.stderr.strip() or f"git {args[0]} failed")
    return result.stdout.strip()


def verify_remote(root, ship):
    remote = ship["remote"]
    for flags in ((), ("--push",)):
        urls = command(
            "git", "remote", "get-url", *flags, "--all", "--", remote, cwd=root
        )
        require(urls == ship["trusted_url"], "Remote differs from trusted destination")


def publish_report(path, kind, key, follow_up):
    root = path.parent.parent
    rel = path.relative_to(root).as_posix()
    cfg = load(root)["config"]
    ship = cfg["shipping"]
    common = Path(
        command("git", "rev-parse", "--path-format=absolute", "--git-common-dir", cwd=root)
    )
    lock_path = common / ship.get("lock", "dlip-ship.lock")
    with lock_path.open("a+", encoding="utf-8") as lock_file:
        fcntl.flock(lock_file.fileno(), fcntl.LOCK_EX)
        branch = command("git", "branch", "--show-current", cwd=root)
        require(branch, "Refusing to commit a retrospective on a detached HEAD")
        should_push = ship["strategy"] != "disabled" and "remote" in ship
        if should_push:
            verify_remote(root, ship)
            remote = ship["remote"]
            remote_ref = f"refs/remotes/{remote}/{branch}"
            fetch = subprocess.run(
                ["git", "fetch", "--", remote, f"refs/heads/{branch}:{remote_ref}"],
                check=False,
                cwd=root,
                text=True,
                capture_output=True,
                timeout=60,
            )
            if fetch.returncode == 0:
                has_head = (
                    subprocess.run(
                        ["git", "rev-parse", "--verify", "--quiet", "HEAD"],
                        check=False,
                        cwd=root,
                        capture_output=True,
                    ).returncode
                    == 0
                )
                if has_head:
                    head = command("git", "rev-parse", "HEAD", cwd=root)
                    remote_tip = command("git", "rev-parse", remote_ref, cwd=root)
                    if head != remote_tip:
                        behind = subprocess.run(
                            ["git", "merge-base", "--is-ancestor", head, remote_tip],
                            check=False,
                            cwd=root,
                            capture_output=True,
                        )
                        if behind.returncode == 0:
                            command("git", "merge", "--ff-only", remote_tip, cwd=root)

        status = command("git", "status", "--porcelain", "--", rel, cwd=root)
        if status:
            untracked = status.startswith("??")
            if untracked:
                command("git", "add", "-N", "--", rel, cwd=root)
            action = "follow-up" if follow_up else "save"
            message = f"retro({kind}): {action} {key}"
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

        if not should_push:
            return
        remote = ship["remote"]
        remote_ref = f"refs/remotes/{remote}/{branch}"
        has_remote = (
            subprocess.run(
                ["git", "rev-parse", "--verify", "--quiet", remote_ref],
                check=False,
                cwd=root,
                capture_output=True,
            ).returncode
            == 0
        )
        if has_remote:
            head = command("git", "rev-parse", "HEAD", cwd=root)
            remote_tip = command("git", "rev-parse", remote_ref, cwd=root)
            if head == remote_tip:
                return
            changed = command(
                "git",
                "diff",
                "--name-only",
                "-z",
                f"{remote_tip}..{head}",
                cwd=root,
            )
            non_retro = [
                name for name in changed.split("\0") if name and not name.startswith("retros/")
            ]
            require(
                not non_retro,
                f"Refusing to push unrelated unpushed commits on {branch}",
            )
        git_network("push", "--", remote, f"HEAD:refs/heads/{branch}", cwd=root)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=["team", "pm"])
    parser.add_argument("key")
    parser.add_argument(
        "--after-ship",
        metavar="COMMIT",
        help="apply the project's automatic team policy after verified delivery",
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
            save(
                target,
                args.save or args.follow_up,
                args.follow_up is not None,
                args.after_ship,
            )
            publish_report(target, args.kind, args.key, args.follow_up is not None)
        print(target)
    except (OSError, ValueError, subprocess.TimeoutExpired) as exc:
        parser.error(str(exc))

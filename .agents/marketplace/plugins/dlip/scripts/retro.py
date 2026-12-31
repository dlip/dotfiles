"""Print or persist a Markdown retrospective in the primary Git checkout."""

import argparse
import os
import re
import subprocess
from datetime import date
from pathlib import Path

from project import command, require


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


def save(path, draft, follow_up):
    body = draft.read_text(encoding="utf-8").strip()
    require(body, "Refusing an empty report")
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


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=["team", "pm"])
    parser.add_argument("key")
    action = parser.add_mutually_exclusive_group()
    action.add_argument(
        "--save", type=Path, help="create a report from a Markdown draft"
    )
    action.add_argument(
        "--follow-up", type=Path, help="append a dated Markdown section"
    )
    args = parser.parse_args()
    try:
        target = destination(args.kind, args.key)
        if args.save or args.follow_up:
            save(target, args.save or args.follow_up, args.follow_up is not None)
        print(target)
    except (OSError, ValueError, subprocess.TimeoutExpired) as exc:
        parser.error(str(exc))

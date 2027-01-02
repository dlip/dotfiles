"""Local PM delegation for one Git repository. Never edits tasks or ships."""

import argparse
import json
import re
import subprocess
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from uuid import uuid4

import project
from project import command, require


def deadline(now, duration=None, until=None):
    if duration is not None:
        match = re.fullmatch(r"([1-9][0-9]*)([mhd])", duration)
        require(match, "Use a positive duration like 30m, 4h or 1d")
        minutes = int(match[1]) * {"m": 1, "h": 60, "d": 1440}[match[2]]
        return now + timedelta(minutes=minutes)
    end = datetime.fromisoformat(until.replace("Z", "+00:00"))
    require(end.tzinfo and end > now, "Use a future ISO timestamp with UTC offset")
    return end.astimezone(timezone.utc)


def current(path, scope, now):
    normal = {"level": 2, "grant": "normal"}
    require(not path.is_symlink(), "Unsafe PM state")
    try:
        data = project.mapping(json.loads(path.read_text()), "PM state")
    except FileNotFoundError:
        return normal
    require(
        data.keys() == scope.keys() | {"issued", "expires", "level", "grant"}
        and type(data["level"]) is int
        and data["level"] in (3, 4)
        and isinstance(data["grant"], str)
        and re.fullmatch("[0-9a-f]{32}", data["grant"]),
        "Invalid PM boost; reset required",
    )
    start, end = (datetime.fromisoformat(data[k]) for k in ("issued", "expires"))
    require(
        start.tzinfo and end.tzinfo and start <= now and start < end,
        "Invalid PM boost times",
    )
    if end <= now:
        return normal
    require(all(data[k] == v for k, v in scope.items()), "Boost scope changed; reset")
    return data


def check(state, required, grant, positive):
    require(state["grant"] == grant, "PM authority changed; reconcile approvals")
    require(1 <= required <= state["level"], "Escalate to human approver")
    if state["level"] == 4:
        require(positive, "L4 needs a verified positive recommendation")
        return "automatic"
    return "discretionary"


def run(args):
    common, local = command(
        "git", "rev-parse", "--path-format=absolute", "--git-common-dir", "--git-dir"
    ).splitlines()
    path = Path(common) / "pm-boost.json"
    if args.action in ("boost", "reset"):
        require(common == local, "Only the primary checkout can change authority")
    if args.action == "reset":
        # Revocation must work even if the policy or the grant became unreadable.
        path.unlink(missing_ok=True)
        return {"reset": True}

    data = project.load()
    cfg = data["config"]
    require(
        cfg["issues"]["backend"] == "backlog"
        and cfg["shipping"]["strategy"] == "direct-merge"
        and cfg["worktrees"]["allowed"]
        and cfg["spec"].get("baseline"),
        "PM delegation requires Backlog, direct merge, isolation and a baseline",
    )
    require(
        cfg["issues"]["board"]["statuses"] == project.STATUSES,
        "Check Backlog workflow columns with $project check",
    )
    problem = project.target_problem(data)
    require(not problem, problem)
    scope = {key: data[key] for key in ("policy", "workflow")}
    now = datetime.now(timezone.utc)
    if args.action == "boost":
        state = dict(
            scope,
            level=args.level,
            grant=uuid4().hex,
            issued=now.isoformat(),
            expires=deadline(now, args.duration, args.until).isoformat(),
        )
        with tempfile.TemporaryDirectory(dir=common) as folder:
            temp = Path(folder) / "grant"
            temp.touch(mode=0o600)
            temp.write_text(json.dumps(state))
            temp.replace(path)
    state = current(path, scope, datetime.now(timezone.utc))
    if args.action == "check":
        state["decision"] = check(state, args.required, args.grant, args.positive)
    return state


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    commands.add_parser("status")
    commands.add_parser("reset")
    boost = commands.add_parser("boost")
    boost.add_argument("level", type=int, choices=(3, 4))
    expiry = boost.add_mutually_exclusive_group(required=True)
    expiry.add_argument("--for", dest="duration")
    expiry.add_argument("--until")
    verify = commands.add_parser("check")
    verify.add_argument("required", type=int, choices=range(1, 5))
    verify.add_argument("--grant", required=True)
    verify.add_argument("--positive", action="store_true")
    try:
        print(json.dumps(run(parser.parse_args()), indent=2))
    except (
        OSError,
        ValueError,
        TypeError,
        OverflowError,
        subprocess.TimeoutExpired,
    ) as exc:
        parser.error(str(exc))

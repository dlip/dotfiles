"""Read the current project's configuration. No writes or worker launches."""

import argparse
import hashlib
import json
import re
import shutil
import subprocess
from pathlib import Path

SKILLS = Path(__file__).resolve().parents[2]


def require(condition, message):
    if not condition:
        raise ValueError(message)


def command(*args, cwd=None, timeout=10):
    result = subprocess.run(
        args, check=False, cwd=cwd, text=True, capture_output=True, timeout=timeout
    )
    require(result.returncode == 0, result.stderr.strip() or f"{args[0]} failed")
    return result.stdout if result.stdout.endswith("\0") else result.stdout.strip()


def mapping(value, key):
    require(isinstance(value, dict), f"Expected mapping for {key}")
    return value


def read_yaml(path):
    return mapping(json.loads(command("yq", "-c", ".", path)), path)


def text(value, key):
    require(isinstance(value, str) and value.strip(), f"Missing or invalid {key}")
    return value


def fingerprint(root, files):
    digest = hashlib.sha256()
    for path in sorted(files):
        digest.update(str(path.relative_to(root)).encode() + b"\0")
        digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()


def routing(settings, specialist=False):
    fields = {"agent", "model", "effort"}
    if specialist:
        fields.add("complex_effort")
    for key, value in mapping(settings, "routing").items():
        require(key in fields, f"Unknown routing field {key}")
        text(value, key)
    return settings


def load(start=".", *, require_approver=False):
    root = Path(command("git", "rev-parse", "--show-toplevel", cwd=start)).resolve()
    policy = set()

    def resource(name):
        path = root / name
        require(
            not Path(name).is_absolute()
            and ".." not in Path(name).parts
            and path.resolve() == path
            and path.is_file(),
            f"Missing or unsafe {path}",
        )
        policy.add(path)
        return path

    cfg = read_yaml(resource(".agents/project.yaml"))
    require(
        type(cfg.get("version")) is int and cfg["version"] == 1,
        "Unsupported project configuration version (expected 1)",
    )
    text(cfg.get("name"), "name")
    for name in ("AGENTS.md", ".agents/team/guidance.md"):
        if (root / name).exists():
            resource(name)

    def section(key):
        return mapping(cfg.setdefault(key, {}), key)

    limits = section("execution")
    for key, default in (("max_teams", 2), ("max_workers", 3)):
        n = limits.setdefault(key, default)
        require(type(n) is int and n > 0, f"{key} must be a positive integer")

    after_ship = section("retros").setdefault("after_ship", "manual")
    require(
        after_ship in ("manual", "substantial", "all"),
        "retros.after_ship must be manual, substantial or all",
    )

    team = section("team")
    routing(team.setdefault("lead", {}))
    defaults = routing(team.get("defaults", {}), specialist=True)
    roles = mapping(team.setdefault("specialists", {}), "team.specialists")
    for role, overrides in roles.items():
        require(re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", role), f"Invalid role {role}")
        brief = f".agents/team/briefs/{role}.md"
        heading = resource(brief).read_text().partition("\n")[0]
        require(
            heading.startswith("# ") and heading[2:].strip(),
            f"Missing heading in {brief}",
        )
        roles[role] = {
            **defaults,
            **routing(overrides, specialist=True),
            "name": heading[2:].strip(),
            "brief": brief,
        }

    trees = section("worktrees")
    require(
        type(trees.setdefault("allowed", False)) is bool, "Invalid worktrees.allowed"
    )
    cleanup = trees.setdefault("cleanup", "retain")
    require(
        cleanup == "retain"
        or (trees["allowed"] and cleanup == "after-verified-delivery"),
        "Invalid worktree cleanup policy",
    )
    ship = section("shipping")
    strategy = ship.setdefault("strategy", "disabled")
    require(
        strategy in ("disabled", "branch", "pull-request", "direct-merge", "custom"),
        "Unknown shipping strategy",
    )
    authorization = ship.setdefault("authorization", "explicit")
    require(
        authorization in ("explicit", "after-verification", "levels"),
        "shipping.authorization must be explicit, after-verification or levels",
    )
    if strategy == "custom":
        resource(".agents/team/guidance.md")
    for key in ("remote", "trusted_url"):
        if key in ship or strategy in ("branch", "pull-request", "direct-merge"):
            text(ship.get(key), f"shipping.{key}")
    for key in ("remote", "base"):
        if key in ship:
            value = text(ship[key], f"shipping.{key}")
            require(not value.startswith("-"), f"Invalid shipping.{key}")
            command("git", "check-ref-format", f"refs/heads/{value}", cwd=root)
    if strategy in ("pull-request", "direct-merge"):
        text(ship.get("base"), "shipping.base")
    if "lock" in ship:
        require(
            re.fullmatch(r"[a-zA-Z0-9_-]+\.lock", text(ship["lock"], "shipping.lock")),
            "Invalid shipping.lock",
        )

    backend = section("issues").setdefault("backend", "none")
    require(backend in ("backlog", "none"), "Unknown issues.backend")
    design = section("design")
    if "guide" in design:
        resource(text(design["guide"], "design.guide"))
    if "baseline" in design:
        require(
            re.fullmatch(
                r"[0-9a-f]{40}|[0-9a-f]{64}",
                text(design["baseline"], "design.baseline"),
            ),
            "Expected full design.baseline commit ID",
        )
    auto = design.setdefault("create_tasks_on_approval", False)
    require(
        type(auto) is bool and (not auto or backend == "backlog"),
        "Automatic issue creation requires Backlog.md",
    )
    if authorization in ("after-verification", "levels"):
        require(
            strategy == "direct-merge" and backend == "backlog" and trees["allowed"],
            "Auto-ship requires direct-merge, Backlog.md and isolated worktrees",
        )
        text(design.get("baseline"), "design.baseline")
    if auto or require_approver or authorization == "levels" or "approver" in design:
        text(design.get("approver"), "design.approver")
    if backend == "backlog":
        board = read_yaml(resource("backlog/config.yml"))
        cfg["issues"]["board"] = {
            k: board.get(k)
            for k in (
                "statuses",
                "priorities",
                "task_prefix",
                "check_active_branches",
                "remote_operations",
                "auto_commit",
            )
        }

    files = [SKILLS / name / "SKILL.md" for name in ("pm", "project", "team")]
    files.extend((SKILLS / "project/references").rglob("*.md"))
    files.extend((SKILLS / "project/scripts").glob("*.py"))

    # Planning documents inform decisions without granting permissions.
    def planning_file(name):
        path = root / name
        return name if not path.is_symlink() and path.is_file() else None

    return {
        "root": str(root),
        "vision": planning_file("VISION.md"),
        "roadmap": planning_file("ROADMAP.md"),
        "config": cfg,
        "policy": fingerprint(root, policy),
        "inputs": sorted(str(path.relative_to(root)) for path in policy),
        "workflow": fingerprint(SKILLS, files),
    }


def orca_available(root):
    try:
        if not command("orca", "skills", "get", "orchestration", cwd=root):
            return False
        result = command(
            "orca", "worktree", "current", "--environment", "local", "--json", cwd=root
        )
        return Path(json.loads(result)["result"]["worktree"]["path"]).resolve() == Path(
            root
        )
    except (OSError, ValueError, KeyError, TypeError, subprocess.TimeoutExpired):
        return False


def remote_matches(root, ship):
    return all(
        command(
            "git", "remote", "get-url", *flags, "--all", "--", ship["remote"], cwd=root
        )
        == ship["trusted_url"]
        for flags in ((), ("--push",))
    )


def verify_policy(project, target):
    root = project["root"]
    # Include optional paths even when a file was removed or a role has no brief.
    paths = sorted(set(project["inputs"]) | {"AGENTS.md", ".agents/team"})
    git = ("git", "--literal-pathspecs")
    command(*git, "ls-files", "--error-unmatch", "--", *project["inputs"], cwd=root)
    untracked = command(
        *git, "ls-files", "--others", "--exclude-standard", "--", *paths, cwd=root
    )
    require(not untracked, "Untracked project policy files")
    for extra in ((), ("--cached",)):
        changes = command(
            *git,
            "diff",
            "--name-only",
            "-z",
            "--no-ext-diff",
            *extra,
            target,
            "--",
            *paths,
            cwd=root,
        )
        require(not changes, f"Project policy differs from {target}")


def target_problem(project):
    """Check locally known policy only. Dispatch still has to fetch and verify."""
    cfg = project["config"]
    ship = cfg["shipping"]
    root = project["root"]
    remote = ship["remote"]
    target = f"refs/remotes/{remote}/{ship['base']}"
    try:
        if not remote_matches(root, ship):
            return "remote differs from trusted destination"
        command(
            "git",
            "merge-base",
            "--is-ancestor",
            cfg["design"]["baseline"],
            target,
            cwd=root,
        )
        verify_policy(project, target)
    except (OSError, ValueError, subprocess.TimeoutExpired):
        return f"policy or approved baseline unverified on local {target}"
    return None


def check(project, nested=False, isolated=False):
    cfg = project["config"]
    orca = orca_available(project["root"])
    issues = cfg["issues"]
    blockers = []
    if issues["backend"] == "none":
        blockers.append("no issue tracker")
    else:
        if not shutil.which("backlog"):
            blockers.append("missing backlog CLI")
        board = issues["board"]
        if any(
            board[k] is not False
            for k in ("check_active_branches", "remote_operations", "auto_commit")
        ):
            blockers.append("require a target-only board with auto-commit off")
        if not all(cfg["shipping"].get(k) for k in ("remote", "base", "trusted_url")):
            blockers.append("missing trusted target")
        elif not cfg["design"].get("baseline"):
            blockers.append("missing approved baseline")
        elif problem := target_problem(project):
            blockers.append(problem)
    if not cfg["worktrees"]["allowed"]:
        blockers.append("project prohibits worktrees")
    elif not isolated:
        blockers.append("unverified worktree isolation")
    if not nested:
        blockers.append("unverified Lead delegation")
    return {"execution": "orca" if orca else "native", "pm_blockers": blockers}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--require-approver",
        action="store_true",
        help="validate specification approval policy",
    )
    parser.add_argument(
        "--check", action="store_true", help="inspect local PM prerequisites"
    )
    parser.add_argument(
        "--nested", action="store_true", help="harness confirms Lead delegation"
    )
    parser.add_argument(
        "--isolated", action="store_true", help="harness confirms task isolation"
    )
    args = parser.parse_args()
    try:
        project = load(require_approver=args.require_approver)
        if args.check:
            project["check"] = check(project, args.nested, args.isolated)
        print(json.dumps(project, indent=2))
    except (OSError, ValueError, subprocess.TimeoutExpired) as exc:
        parser.error(str(exc))

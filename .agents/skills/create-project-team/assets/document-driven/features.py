"""Inspect design branches from a trusted checkout after fetching REMOTE."""

import argparse
import json
import re
import subprocess
import sys
from collections import Counter

SLUG = r"[a-z0-9][a-z0-9-]*"
READY = re.compile(rf"p[0-3]/({SLUG})")
DRAFT = re.compile(rf"wip/({SLUG})")
DOCS = "docs/design/"


def git(*args):
    result = subprocess.run(["git", *args], text=True, capture_output=True, check=False)
    if result.returncode:
        raise ValueError(result.stderr.strip() or f"git {args[0]} failed")
    return result.stdout.strip()


def heads(remote):
    if remote not in git("remote").splitlines():
        raise ValueError("Use a configured remote name")
    branches = {}
    for line in git("ls-remote", "--heads", "--", remote).splitlines():
        oid, ref = line.split("\t")
        branches[ref[len("refs/heads/") :]] = oid
    return branches


def fetched(remote, branches, name):
    if name not in branches:
        raise ValueError(f"Missing remote branch {name}")
    oid = git("rev-parse", "--verify", f"refs/remotes/{remote}/{name}")
    if oid != branches[name]:
        raise ValueError(f"Fetch {remote} again, {name} changed")
    return oid


def inspect_design(branch, tip, target):
    slug = branch.split("/", 1)[1]
    design = git(
        "log",
        "-1",
        "--first-parent",
        "--no-merges",
        "--format=%H",
        f"{target}..{tip}",
        "--",
        DOCS,
    )
    if not design:
        return None

    trailers = {}
    for line in git(
        "show", "-s", "--format=%(trailers:only,unfold)", design
    ).splitlines():
        key, _, value = line.partition(":")
        trailers.setdefault(key.lower(), []).append(value.strip())
    if trailers.get("feature-id", [slug]) != [slug]:
        raise ValueError("Design belongs to another feature")
    bases = trailers.get("design-base", [])
    fork = git("merge-base", target, design)
    if bases:
        if (
            len(bases) != 1
            or len(bases[0]) != len(design)
            or not re.fullmatch(r"[0-9a-f]+", bases[0])
        ):
            raise ValueError("Expected one full Design-Base commit ID")
        base = bases[0]
        if git("merge-base", base, design) != base:
            raise ValueError("Design-Base is not an ancestor")
    else:
        base = fork
    deps = trailers.get("depends-on", [])
    if any(not re.fullmatch(SLUG, dep) or dep == slug for dep in deps):
        raise ValueError("Invalid or self-referencing Depends-On")
    if not git("diff", "--name-only", base, design, "--", DOCS):
        return None
    # A child's declared base can itself be a feature. Check the whole
    # stack against the target so earlier code cannot hide behind a trailer.
    if git("diff", "--name-only", fork, design, "--", ".", f":(exclude){DOCS}**"):
        raise ValueError("Changes outside the design directory before handoff")
    return {
        "branch": branch,
        "tip": tip,
        "design": design,
        "design_base": base,
        "dependencies": deps,
    }


def verify_merge(branches, branch, delivered, integration, target):
    """Verify the remote side of cleanup. Local ownership is checked in Orca."""
    if branch in branches and branches[branch] != delivered:
        raise ValueError("Remote feature moved since delivery")
    for commit in (delivered, integration):
        if len(commit) != len(target) or not re.fullmatch(r"[0-9a-f]+", commit):
            raise ValueError("Expected a full commit ID")
    for commit, descendant in ((delivered, integration), (integration, target)):
        if git("merge-base", commit, descendant) != commit:
            raise ValueError("Delivery is not in the integrated target history")
    return {"target": target, "published_tip": branches.get(branch)}


def run(remote, base, branch, verify_merge_ids):
    if git("rev-parse", "--show-prefix"):
        raise ValueError("Run from the repository root")
    branches = heads(remote)
    target = fetched(remote, branches, base)
    if verify_merge_ids:
        if (
            not branch
            or not READY.fullmatch(branch)
            or branch == base
            or branch.endswith("/baseline")
        ):
            raise ValueError("Expected a feature branch distinct from the target")
        return verify_merge(branches, branch, *verify_merge_ids, target)

    ready = {
        name: m[1]
        for name in branches
        if (m := READY.fullmatch(name)) and name != base and m[1] != "baseline"
    }
    counts = Counter(ready.values())

    def published(name):
        if name not in ready:
            raise ValueError("Expected a published p0-p3 feature branch")
        if counts[ready[name]] > 1:
            raise ValueError("Multiple priority branches for this feature")
        return inspect_design(name, fetched(remote, branches, name), target)

    if branch:
        if DRAFT.fullmatch(branch) and branch != "wip/baseline":
            record = inspect_design(
                branch, git("rev-parse", "--verify", f"refs/heads/{branch}"), target
            )
        else:
            record = published(branch)
        if not record:
            raise ValueError("No unmerged design change")
        return record

    designs = []
    for name in sorted(ready, key=ready.get):
        try:
            record = published(name)
            if record and record["tip"] != record["design"]:
                raise ValueError(
                    "Branch advanced beyond design, reconcile existing work"
                )
            if record:
                designs.append(
                    {key: record[key] for key in ("branch", "tip", "design")}
                )
        except ValueError as error:
            print(f"Skipped {name} — {error}", file=sys.stderr)
    return designs


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("remote")
    parser.add_argument("base", help="Target branch name without the remote prefix")
    parser.add_argument(
        "branch", nargs="?", help="Published feature or local wip/<slug>"
    )
    parser.add_argument(
        "--verify-merge",
        dest="verify_merge_ids",
        nargs=2,
        metavar=("DELIVERED", "INTEGRATION"),
        help="Check full commit IDs and the remote feature tip before cleanup",
    )
    try:
        print(json.dumps(run(**vars(parser.parse_args())), indent=2))
    except ValueError as error:
        sys.exit(str(error))

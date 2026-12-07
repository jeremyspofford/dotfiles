#!/usr/bin/env python3
"""Fail if anything could take the version to 1.0.0 or higher.

Only the owner can declare 1.0.0 (docs/spec/releases.md, R-3). Run from the
repository root. The release-please configuration is always checked. In addition:

  --pr-text   read a pull request title and body on stdin, for early warning
  --dry-run   read the output of `release-please release-pr --dry-run` on stdin

The dry run is the check that matters. It is release-please's own answer, so it
covers every way of asking for a version. Anything unrecognised fails.
"""

import json
import pathlib
import re
import sys

VERSION_KEYS = ("release-as", "initial-version")
RELEASE_AS = re.compile(r"release-as\b.*?(?<![\d.])([1-9]\d*)\.\d+\.\d+", re.IGNORECASE)
WOULD_OPEN = re.compile(r"^Would open (\d+) pull requests?$", re.MULTILINE)
TITLE = re.compile(r"^title: (.*)$", re.MULTILINE)
SAFE_TITLE = re.compile(r"chore\(main\): release 0\.\d+\.\d+")


def major(version):
    match = re.match(r"v?(\d+)\.", str(version))
    return int(match.group(1)) if match else None


def capped(version):
    number = major(version)
    return number == 0


def check_config(root):
    errors = []
    manifest = json.loads((root / ".release-please-manifest.json").read_text())
    for path, version in manifest.items():
        if not capped(version):
            errors.append(f"manifest: {path} is {version}")

    config = json.loads((root / "release-please-config.json").read_text())
    if config.get("initial-version") is None:
        errors.append("config: initial-version is missing; the default is 1.0.0")
    if config.get("bump-minor-pre-major") is not True:
        errors.append("config: bump-minor-pre-major must be true")
    for name, scope in [("top level", config), *config.get("packages", {}).items()]:
        for key in VERSION_KEYS:
            if key in scope and not capped(scope[key]):
                errors.append(f"config: {key} at {name} is {scope[key]}")
        if scope.get("bump-minor-pre-major", True) is not True:
            errors.append(f"config: bump-minor-pre-major is off at {name}")
        if scope.get("versioning", "default") != "default":
            errors.append(f"config: versioning is overridden at {name}")

    version_file = root / "version.txt"
    if version_file.exists() and not capped(version_file.read_text().strip()):
        errors.append(f"version.txt is {version_file.read_text().strip()}")
    return errors


def check_pr_text(text):
    return [
        f"pull request: {match.group(0)!r} asks for 1.0.0 or higher"
        for match in RELEASE_AS.finditer(text)
    ]


def check_dry_run(text):
    counts = WOULD_OPEN.findall(text)
    if len(counts) != 1:
        return ["dry run: output not recognised"]
    count = int(counts[0])
    if count == 0:
        return []
    # The first title line is release-please's; later ones could be changelog text.
    title = TITLE.search(text)
    if count != 1 or not title or not SAFE_TITLE.fullmatch(title.group(1)):
        return [f"dry run: would propose {title.group(1) if title else count!r}"]
    return []


def main():
    checks = {"--pr-text": check_pr_text, "--dry-run": check_dry_run}
    args = sys.argv[1:]
    if len(args) > 1 or any(arg not in checks for arg in args):
        print(f"usage: {sys.argv[0]} [--pr-text | --dry-run]", file=sys.stderr)
        return 2
    errors = check_config(pathlib.Path.cwd())
    for arg in args:
        errors += checks[arg](sys.stdin.read())
    for error in errors:
        print(f"version cap: {error}", file=sys.stderr)
    if errors:
        print("Only the owner can declare 1.0.0. See docs/spec/releases.md.", file=sys.stderr)
        return 1
    print("version cap: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())

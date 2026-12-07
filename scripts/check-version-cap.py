#!/usr/bin/env python3
"""Fail if anything could take the version to 1.0.0 or higher.

Only the owner can declare 1.0.0 (docs/spec/releases.md, R-3). Run from the
repository root. Commit messages are read from Git history since the last tag;
pass extra text to scan, such as a pull request body, on stdin with --stdin.
"""

import json
import pathlib
import re
import subprocess
import sys

VERSION_KEYS = ("release-as", "initial-version")
# Deliberately broad: any Release-As mention of 1.x or higher, in any position.
RELEASE_AS = re.compile(r"release[-_ ]as\s*:?\s*v?([0-9]+)\b", re.IGNORECASE)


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


def check_text(text, source):
    return [
        f"{source}: {match.group(0)!r} asks for 1.0.0 or higher"
        for match in RELEASE_AS.finditer(text)
        if int(match.group(1)) >= 1
    ]


def history(root):
    def git(*args):
        return subprocess.run(
            ["git", "-C", str(root), *args], capture_output=True, text=True
        )

    tag = git("describe", "--tags", "--abbrev=0")
    span = [f"{tag.stdout.strip()}..HEAD"] if tag.returncode == 0 else ["HEAD"]
    log = git("log", "--format=%B", *span)
    log.check_returncode()
    return log.stdout


def main():
    root = pathlib.Path.cwd()
    errors = check_config(root) + check_text(history(root), "commit message")
    if "--stdin" in sys.argv[1:]:
        errors += check_text(sys.stdin.read(), "pull request")
    for error in errors:
        print(f"version cap: {error}", file=sys.stderr)
    if errors:
        print("Only the owner can declare 1.0.0. See docs/spec/releases.md.", file=sys.stderr)
        return 1
    print("version cap: ok, nothing can propose 1.0.0")
    return 0


if __name__ == "__main__":
    sys.exit(main())

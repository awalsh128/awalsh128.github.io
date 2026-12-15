"""Fails when a commit changes the product's code without changing a spec or saying why.

Usage: python3 spec_touch.py [base]   (checks base..HEAD, origin/main by default)
"""

import re
import subprocess
import sys

CODE = "src/"
SPECS = "specs/"
# The reason is required, so "Spec: none" on its own still fails.
NO_SPEC_NEEDED = re.compile(r"^Spec: none \(\S.*\)$", re.MULTILINE)


def git(*args: str) -> str:
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def needs_spec(paths: list[str], message: str) -> bool:
    changes_code = any(path.startswith(CODE) for path in paths)
    changes_spec = any(path.startswith(SPECS) for path in paths)
    return changes_code and not changes_spec and not NO_SPEC_NEEDED.search(message)


def main() -> int:
    base = sys.argv[1] if len(sys.argv) > 1 else "origin/main"
    failed = False
    for sha in git("rev-list", "--reverse", "--no-merges", f"{base}..HEAD").split():
        paths = git("diff-tree", "--root", "--no-commit-id", "--name-only", "-r", sha).splitlines()
        message = git("log", "-1", "--format=%B", sha)
        if needs_spec(paths, message):
            subject = message.splitlines()[0]
            print(f"{sha[:7]} {subject}: change a spec or add 'Spec: none (reason)'", file=sys.stderr)
            failed = True
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())

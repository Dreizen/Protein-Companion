#!/usr/bin/env bash
# Rewrites the commit subjects on this branch and credits VoxDroid as a co-author on
# every commit. This app has no amend, rebase or cherry-pick, so run this on a Mac
# that has the repository, review the dry run, then apply it yourself.
#
#   bash scripts/rewrite-history.sh               # dry run, changes nothing
#   bash scripts/rewrite-history.sh --apply       # rewrite this clone's history
#   bash scripts/rewrite-history.sh --apply --push # rewrite, then force-push
#
# Rewriting history changes every commit hash. Anyone with a clone, fork or open pull
# request has to reset to the new history afterwards. Run it before other people do.
set -euo pipefail
cd "$(dirname "$0")/.."

APPLY=0
PUSH=0
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=1 ;;
        --push) PUSH=1 ;;
        -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
        *) echo "Unknown option: $arg (try --help)" >&2; exit 2 ;;
    esac
done

if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "Run this inside the repository." >&2
    exit 1
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
echo "Branch: $BRANCH"
echo
echo "Subjects that change"
echo "  Implement the plan ...   ->  Add the GLP-1 protein companion app"
echo "  Okay it looks nice ...   ->  Redesign the interface and ship the roadmap features"
echo "  Is it error free ...     ->  Fix audit findings and add repository documentation"
echo "  More, deep testing ...   ->  Add help and data tools, then deep-test the app"
echo
echo "Every commit also gets:"
echo "  Co-authored-by: VoxDroid <izeno.contact@gmail.com>"
echo

FILTER="$(mktemp -t rewrite-msg)"
trap 'rm -f "$FILTER"' EXIT

cat > "$FILTER" <<'PYTHON'
import sys

CO_AUTHOR = "Co-authored-by: VoxDroid <izeno.contact@gmail.com>"

# A distinctive fragment of the old subject, mapped to the subject it becomes.
REWRITES = [
    ("Implement the plan", "Add the GLP-1 protein companion app"),
    ("Okay it looks nice", "Redesign the interface and ship the roadmap features"),
    ("Is it error free", "Fix audit findings and add repository documentation"),
    ("More, deep testing", "Add help and data tools, then deep-test the app"),
]

text = sys.stdin.read()
lines = text.splitlines()
subject = lines[0] if lines else ""
body = lines[1:]

new_subject = subject
for fragment, replacement in REWRITES:
    if fragment in subject:
        new_subject = replacement
        break

# Keep a real body, drop an old trailer, trim blank edges.
body = [line for line in body if not line.startswith("Co-authored-by: VoxDroid")]
while body and not body[0].strip():
    body.pop(0)
while body and not body[-1].strip():
    body.pop()

out = [new_subject]
if body:
    out.extend([""] + body)
out.extend(["", CO_AUTHOR])
sys.stdout.write("\n".join(out) + "\n")
PYTHON

if [ "$APPLY" -eq 0 ]; then
    echo "Dry run, oldest last. Nothing has changed."
    echo
    git log --reverse --format='%h %s' | while IFS= read -r line; do
        sha="${line%% *}"
        subject="${line#* }"
        echo "  $sha  $(printf '%s\n' "$subject" | python3 "$FILTER" | head -n 1)"
    done
    echo
    echo "Run again with --apply to rewrite, and --apply --push to publish it."
    exit 0
fi

if ! git diff-index --quiet HEAD --; then
    echo "Commit or discard your changes first: the tree must be clean." >&2
    exit 1
fi

git filter-branch -f --msg-filter "python3 '$FILTER'" -- --all

echo
echo "Rewritten. The old history is kept under refs/original/ until you delete it:"
echo "  git for-each-ref --format='%(refname)' refs/original | xargs -n1 git update-ref -d"

if [ "$PUSH" -eq 1 ]; then
    echo
    echo "Force-pushing $BRANCH to every remote. Every commit hash changes, so any"
    echo "other clone, fork or open pull request must reset to this history."
    for remote in $(git remote); do
        echo "  $remote"
        git push --force "$remote" "$BRANCH"
    done
else
    echo
    echo "Not pushed. Publish it with:"
    for remote in $(git remote); do
        echo "  git push --force $remote $BRANCH"
    done
fi

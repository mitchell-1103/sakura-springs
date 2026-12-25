#!/usr/bin/env bash
# Puts a new version of the game live: opens a pull request, merges it, waits for the site to publish.
#   tools/publish.sh build <game.zip> <sha256> "What changed"   new game version
#   tools/publish.sh working true|false ["What is being made"]   only the status light
# Needs an authenticated gh. BODY_HEAD and COMMIT_TAIL can name files with text to put above the pull request's
# description and below the commit message.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=mitchell-1103/sakura-springs
branch=${BRANCH:-claude/project-thread-qet1r7}
api=repos/$repo
files=tools/live-files.txt   # the files of the live version
export LC_ALL=C

[ -z "$(git status --porcelain)" ] || { echo "There are uncommitted changes. Nothing was published."; exit 1; }
git fetch -q origin main
ahead=$(git ls-remote origin "refs/heads/$branch" | cut -f1)
if [ -n "$ahead" ]; then
  git fetch -q origin "$branch"
  open=$(gh api "$api/pulls?state=open&head=${repo%/*}:$branch" --jq length)
  [ "$open" = 0 ] || { echo "$branch has an open pull request. Nothing was published."; exit 1; }
fi
git checkout -qB "$branch" origin/main

case "${1:-}" in
  build)
    zip=$2 sum=$3 note=$4
    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    cp "$zip" "$tmp/game.zip"
    echo "$sum  $tmp/game.zip" | sha256sum -c --quiet
    mkdir "$tmp/new"; unzip -q "$tmp/game.zip" -d "$tmp/new"
    for f in index.html status.json; do [ -f "$tmp/new/$f" ] || { echo "The zip has no $f at its top level."; exit 1; }; done
    old=$(jq '.build // 0' game/status.json 2>/dev/null || echo 0) new=$(jq .build "$tmp/new/status.json")
    [ "$new" -gt "$old" ] || { echo "Build $new is not newer than the live build $old, so open tabs would not notice it."; exit 1; }
    # Keep only the live version's own files, then lay the new version over them.
    [ ! -f "$files" ] || (cd game && find . -type f | sort | comm -23 - "../$files" | tr '\n' '\0' | xargs -0r rm --)
    cp -r "$tmp/new/." game/
    (cd "$tmp/new" && find . -type f | sort) > "$files"
    note="Build $new: $note" ;;
  working)
    [ "$2" = true ] || [ "$2" = false ] || { echo "Say true or false."; exit 1; }
    json=$(jq -c --argjson w "$2" --arg n "${3:-}" '.working = $w | .note = $n' game/status.json)
    printf '%s\n' "$json" > game/status.json
    note="Set the status light to working: $2" ;;
  *) sed -n '2,7p' "$0"; exit 1 ;;
esac

git add -A game tools
if git diff --cached --quiet; then echo "Nothing changed."; exit 0; fi
[ -z "${DRY_RUN:-}" ] || { git diff --cached --stat | tail -5; echo "Dry run: $note"; exit 0; }
git commit -qm "$note${COMMIT_TAIL:+

$(cat "$COMMIT_TAIL")}"
git push -q --force-with-lease="$branch:$ahead" -u origin "$branch"
body="${BODY_HEAD:+$(cat "$BODY_HEAD")

}$note${BODY_TAIL:+

$(cat "$BODY_TAIL")}"
pr=$(gh api "$api/pulls" -f title="$note" -f head="$branch" -f base=main -f body="$body" --jq .number)
gh api "$api/issues/$pr/assignees" -f "assignees[]=${repo%/*}" --silent || true
sha=$(gh api -X PUT "$api/pulls/$pr/merge" -f merge_method=squash --jq .sha)
echo "Pull request $pr merged as $sha"
for _ in $(seq 40); do
  sleep 5
  run=$(gh api "$api/actions/runs?head_sha=$sha&per_page=1" --jq '.workflow_runs[0] // empty | "\(.status) \(.conclusion) \(.html_url)"')
  case "$run" in completed*) echo "$run"; [[ "$run" == "completed success"* ]]; exit ;; esac
done
echo "Still publishing: $run"; exit 1

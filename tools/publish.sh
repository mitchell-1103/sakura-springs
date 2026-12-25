#!/usr/bin/env bash
# Puts a new version of the game live: opens a pull request, merges it, waits for the site to publish.
#   tools/publish.sh build <game.zip> <sha256> "What changed"   new game version
#   tools/publish.sh working true|false                         only the status light
# Needs an authenticated gh. BODY_HEAD and COMMIT_TAIL can name files with text to put above the pull request's
# description and below the commit message.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=mitchell-1103/sakura-springs
branch=${BRANCH:-claude/project-thread-qet1r7}
api=repos/$repo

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
    mkdir "$tmp/game"; unzip -q "$tmp/game.zip" -d "$tmp/game"
    [ -f "$tmp/game/index.html" ] || { echo "The zip has no index.html at its top level."; exit 1; }
    extra=$(cd "$tmp/game" && find . -mindepth 1 -maxdepth 1 ! -name index.html ! -name style.css ! -name js ! -name lib ! -name a)
    [ -z "$extra" ] || { echo "Unexpected files in the zip: $extra"; exit 1; }
    rm -rf game; cp -r "$tmp/game" game
    printf '{ "working": false, "at": "%s" }\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > status.json ;;
  working)
    [ "$2" = true ] || [ "$2" = false ] || { echo "Say true or false."; exit 1; }
    sed -i -E "s/\"working\": (true|false)/\"working\": $2/" status.json
    note="Set the status light's working flag to $2" ;;
  *) sed -n '2,7p' "$0"; exit 1 ;;
esac

node tools/build.mjs game site
git add -A game status.json
if git diff --cached --quiet; then echo "Nothing changed."; exit 0; fi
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

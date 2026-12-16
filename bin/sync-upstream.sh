#!/bin/bash
#
# Merge chieftools/flowguard-proxy main into this fork and open a pull request.
# See FORK.md. Run from a clean checkout of the fork.
#
#   bin/sync-upstream.sh          merge on a new branch sync-upstream-<date>
#   bin/sync-upstream.sh --push   after resolving conflicts: push and open the PR

set -euo pipefail

UPSTREAM_URL="https://github.com/chieftools/flowguard-proxy.git"
BRANCH="sync-upstream-$(date +%F)"

push_and_open_pr() {
    local branch behind
    branch="$(git branch --show-current)"
    behind="$(git rev-list --count origin/main..upstream/main)"
    git push -u origin "${branch}"
    gh pr create --base main --head "${branch}" \
        --title "Sync with upstream (${behind} commits)" \
        --body "Merges chieftools/flowguard-proxy main into the fork (bin/sync-upstream.sh). Merge with **Create a merge commit**, never squash or rebase: see FORK.md."
}

if [ -n "$(git status --porcelain --untracked-files=no)" ] && [ "${1:-}" != "--push" ]; then
    echo "The working tree has uncommitted changes; commit or stash them first." >&2
    exit 1
fi

git fetch --quiet origin main
git fetch --quiet "${UPSTREAM_URL}" main:refs/remotes/upstream/main

if [ "${1:-}" = "--push" ]; then
    if git rev-parse -q --verify MERGE_HEAD >/dev/null; then
        echo "The merge is not finished: resolve the conflicts, git add the files and git commit --no-edit." >&2
        exit 1
    fi
    push_and_open_pr
    exit 0
fi

behind="$(git rev-list --count origin/main..upstream/main)"
if [ "${behind}" = 0 ]; then
    echo "The fork already contains upstream main."
    exit 0
fi
echo "Upstream has ${behind} commits the fork does not have:"
git log --oneline origin/main..upstream/main | head -40

git switch -c "${BRANCH}" origin/main
if git merge --no-ff --no-edit -m "Merge upstream main (${behind} commits)" upstream/main; then
    push_and_open_pr
    exit 0
fi

echo
echo "Conflicts in:"
git diff --name-only --diff-filter=U | sed 's/^/  /'
cat <<'EOF'

Resolve them (FORK.md lists the files the fork changes and how), then:
  git add <files> && git commit --no-edit
  bin/sync-upstream.sh --push
EOF
exit 1

#!/usr/bin/env bash
set -euo pipefail

# Sync latest tagged release from the official upstream repository.
#
# Usage:
#   make sync-upstream          # merge latest upstream tag into local main
#   make sync-upstream PUSH=1   # merge and push to origin
#   make sync-upstream TAG=v1.2.3  # merge a specific tag instead of the latest

UPSTREAM_REMOTE="${UPSTREAM_REMOTE:-upstream}"
UPSTREAM_BRANCH="${UPSTREAM_BRANCH:-main}"
ORIGIN_REMOTE="${ORIGIN_REMOTE:-origin}"
LOCAL_BRANCH="${LOCAL_BRANCH:-main}"

# Abort any in-progress merge/rebase to start clean
if [ -f .git/MERGE_HEAD ] || [ -f .git/REBASE_HEAD ]; then
  echo "=== Cleaning up previous merge/rebase ==="
  git merge --abort 2>/dev/null || true
  git rebase --abort 2>/dev/null || true
fi

echo "=== Fetching latest from ${UPSTREAM_REMOTE} ==="
git -c http.sslVerify=false -c http.version=HTTP/1.1 fetch "${UPSTREAM_REMOTE}" "${UPSTREAM_BRANCH}" --tags

if [ -n "${TAG:-}" ]; then
  TARGET_TAG="${TAG}"
  if ! git rev-parse "${TARGET_TAG}" >/dev/null 2>&1; then
    echo "!!! Tag '${TARGET_TAG}' not found. Available tags from ${UPSTREAM_REMOTE}:"
    git tag -l --sort=-version:refname | head -10
    exit 1
  fi
else
  TARGET_TAG=$(git tag -l --sort=-version:refname --merged "${UPSTREAM_REMOTE}/${UPSTREAM_BRANCH}" | head -1)
  if [ -z "${TARGET_TAG}" ]; then
    echo "!!! No tags found on ${UPSTREAM_REMOTE}/${UPSTREAM_BRANCH}."
    echo "    Use TAG=<tag> to specify a tag manually."
    exit 1
  fi
fi

TARGET_COMMIT=$(git rev-parse "${TARGET_TAG}")
echo "=== Latest upstream tag: ${TARGET_TAG} (${TARGET_COMMIT:0:8}) ==="

echo "=== Switching to branch ${LOCAL_BRANCH} ==="
git checkout "${LOCAL_BRANCH}"

# Check if already up to date
CURRENT_MERGE_BASE=$(git merge-base HEAD "${TARGET_TAG}")
if [ "${CURRENT_MERGE_BASE}" = "${TARGET_COMMIT}" ]; then
  echo "Already up to date with ${TARGET_TAG}. Nothing to do."
  exit 0
fi

# Stash local changes to avoid merge abort due to dirty working tree
HAS_STASH=0
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "=== Stashing local changes ==="
  git stash push -m "sync-upstream auto-stash"
  HAS_STASH=1
fi

echo "=== Merging ${TARGET_TAG} into ${LOCAL_BRANCH} ==="
if git merge "${TARGET_TAG}" -m "merge: sync with upstream ${TARGET_TAG}" --no-edit; then
  echo "Merge completed successfully."
  if [ "${HAS_STASH}" = "1" ]; then
    echo "=== Restoring local changes ==="
    git stash pop || echo "!!! Could not auto-restore stash. Run 'git stash pop' manually."
  fi
else
  echo ""
  echo "!!! Merge conflict detected. Please resolve conflicts manually, then run:"
  echo "    git add . && git commit"
  if [ "${HAS_STASH}" = "1" ]; then
    echo "    git stash pop"
  fi
  echo "    git push ${ORIGIN_REMOTE} ${LOCAL_BRANCH}"
  echo ""
  exit 1
fi

if [ "${PUSH:-}" = "1" ]; then
  echo "=== Pushing to ${ORIGIN_REMOTE}/${LOCAL_BRANCH} ==="
  git push "${ORIGIN_REMOTE}" "${LOCAL_BRANCH}"
  echo "Done. Pushed to ${ORIGIN_REMOTE}/${LOCAL_BRANCH}."
else
  echo ""
  echo "Done. Review the changes, then push when ready:"
  echo "    git push ${ORIGIN_REMOTE} ${LOCAL_BRANCH}"
fi

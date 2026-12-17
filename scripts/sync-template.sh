#!/usr/bin/env bash
# Bring upstream template changes into your fork for REVIEW.
#
#   scripts/sync-template.sh <tag> [template-remote-url]
#
# - Adds/updates a `template` remote (URL from the argument, or
#   $OPS_CENTER_TEMPLATE_URL, or the existing remote).
# - Fetches the given tag and shows what changed since the version recorded
#   in TEMPLATE_VERSION.
# - Starts a merge with --no-commit --no-ff so you inspect and resolve
#   everything before committing. It never commits or pushes on its own.
# - Your local layer (runbooks/*.md, ansible inventory and group_vars,
#   docs/playbook/NN-local-*.md, .opscenter/workspace.json) is yours; resolve
#   conflicts there in favour of your fork unless upstream changed the shape.
set -euo pipefail

tag="${1:-}"
url="${2:-${OPS_CENTER_TEMPLATE_URL:-}}"

if [ -z "$tag" ]; then
  echo "usage: $0 <tag> [template-remote-url]" >&2
  exit 2
fi

cd "$(git rev-parse --show-toplevel)"

if [ -n "$(git status --porcelain)" ]; then
  echo "working tree not clean — commit or stash first" >&2
  exit 1
fi

if git remote get-url template >/dev/null 2>&1; then
  if [ -n "$url" ]; then git remote set-url template "$url"; fi
else
  if [ -z "$url" ]; then
    echo "no 'template' remote; pass the template URL or set OPS_CENTER_TEMPLATE_URL" >&2
    exit 2
  fi
  git remote add template "$url"
fi

git fetch --no-tags template "refs/tags/$tag:refs/tags/template-$tag"
target="refs/tags/template-$tag"

current="$(cat TEMPLATE_VERSION 2>/dev/null || echo unknown)"
echo "Fork tracks template ${current}; syncing to ${tag}."
echo
echo "Upstream changes (files):"
if git rev-parse -q --verify "refs/tags/template-v${current}" >/dev/null; then
  git diff --stat "refs/tags/template-v${current}" "$target"
else
  git diff --stat HEAD "$target"
fi
echo

branch="template-sync/${tag}"
git switch -c "$branch"
if git merge --no-ff --no-commit --allow-unrelated-histories "$target"; then
  echo
  echo "Merge staged on branch ${branch} — NOT committed."
else
  echo
  echo "Merge has conflicts on branch ${branch} — resolve them, nothing was committed."
fi
echo "Review with: git diff --cached"
echo "Then update TEMPLATE_VERSION to ${tag#v} and commit yourself, or abort with: git merge --abort"

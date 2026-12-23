#!/usr/bin/env bash
# Resolve the latest stable upstream Linux release (torvalds/linux).
# Prints: "<tag> <commit>"
set -euo pipefail

repo="${LINUX_UPSTREAM_REPO:-https://github.com/torvalds/linux.git}"
refs="$(git ls-remote --tags "$repo" 'v*')"

tag="$(
  printf '%s\n' "$refs" \
    | awk '{print $2}' \
    | sed 's#^refs/tags/##; s#\^{}$##' \
    | grep -E '^v[0-9]+(\.[0-9]+){1,2}$' \
    | sort -Vu \
    | tail -n 1
)"

if [ -z "$tag" ]; then
  echo "no stable Linux tag found in $repo" >&2
  exit 1
fi

# Annotated tags expose a peeled commit as refs/tags/<tag>^{}.
commit="$(
  printf '%s\n' "$refs" \
    | awk -v t="refs/tags/${tag}^{}" '$2 == t { print $1; exit }'
)"
if [ -z "$commit" ]; then
  commit="$(
    printf '%s\n' "$refs" \
      | awk -v t="refs/tags/${tag}" '$2 == t { print $1; exit }'
  )"
fi

if [ -z "$commit" ]; then
  echo "cannot resolve commit for $tag" >&2
  exit 1
fi

printf '%s %s\n' "$tag" "$commit"

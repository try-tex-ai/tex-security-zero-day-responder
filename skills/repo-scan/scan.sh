#!/usr/bin/env bash
# Clone public repositories, then list the lines that pin a product's version.
set -euo pipefail
shopt -s nullglob

dir="${REPO_SCAN_DIR:-$PWD/repos}"
list="$dir/.requested"
export GIT_TERMINAL_PROMPT=0

usage() {
  echo "usage: scan.sh clone owner/name... | scan.sh find product..." >&2
  exit 2
}

# owner/name, each part letters, digits, _ . -, and not starting with a dot.
valid() {
  [[ "$1" =~ ^[A-Za-z0-9_-][A-Za-z0-9_.-]*/[A-Za-z0-9_-][A-Za-z0-9_.-]*$ ]]
}

# The files that pin versions, most telling first: what a find of each
# group prints is searched in this order.
groups=(
  "Dockerfile Dockerfile.* *.Dockerfile Containerfile .tool-versions .ruby-version .python-version .node-version .nvmrc .java-version global.json"
  "go.mod Gemfile package.json pyproject.toml requirements*.txt composer.json Cargo.toml *.csproj packages.config pom.xml build.gradle build.gradle.kts gradle.properties web.config"
  "docker-compose*.yml docker-compose*.yaml compose*.yml compose*.yaml *.tf Chart.yaml values*.yaml"
  "Gemfile.lock package-lock.json yarn.lock pnpm-lock.yaml poetry.lock Pipfile.lock uv.lock composer.lock Cargo.lock"
)

pinning_files() { # repo dir -> NUL-separated files, by group
  local repo=$1 g n
  for g in "${groups[@]}"; do
    local expr=(-false)
    for n in $g; do expr+=(-o -name "$n"); done
    find "$repo" \( -name .git -o -name node_modules -o -name vendor \) -prune -o \
      -type f \( "${expr[@]}" \) -print0 | sort -z
  done
  find "$repo" -path '*/.github/workflows/*' -type f -print0 | sort -z
}

[ $# -ge 1 ] || usage
cmd=$1
shift
[ $# -ge 1 ] || usage

case "$cmd" in
clone)
  mkdir -p "$dir"
  failed=()
  for r in "$@"; do
    if ! valid "$r"; then
      echo "scan.sh: $r is not owner/name" >&2
      failed+=("$r")
      continue
    fi
    grep -qxF -- "$r" "$list" 2>/dev/null || echo "$r" >>"$list"
    dest="$dir/$r"
    if [ -d "$dest/.git" ]; then
      echo "$r: already cloned"
      continue
    fi
    tmp=$(mktemp -d "$dir/.clone.XXXXXX")
    if git clone --quiet --depth 1 "https://github.com/$r.git" "$tmp/repo" 2>"$tmp/err"; then
      mkdir -p "$(dirname "$dest")"
      mv "$tmp/repo" "$dest"
      echo "$r: cloned at $(git -C "$dest" rev-parse --short HEAD)"
    else
      echo "$r: clone failed: $(tail -n 1 "$tmp/err")" >&2
      failed+=("$r")
    fi
    rm -rf "$tmp"
  done
  if [ ${#failed[@]} -gt 0 ]; then
    echo "scan.sh: not cloned: ${failed[*]}" >&2
    exit 1
  fi
  ;;
find)
  [ -s "$list" ] || {
    echo "scan.sh: nothing cloned under $dir: run scan.sh clone first" >&2
    exit 1
  }
  for product in "$@"; do
    echo "== $product"
    while IFS= read -r r; do
      repo="$dir/$r"
      if [ ! -d "$repo/.git" ]; then
        printf '%s  NOT CLONED: unknown\n' "$r"
        continue
      fi
      found=0
      while IFS= read -r -d '' f; do
        hits=$(grep -H -n -i -w -F -- "$product" "$f" 2>/dev/null || true)
        [ -n "$hits" ] || continue
        found=1
        total=$(printf '%s\n' "$hits" | wc -l)
        printf '%s\n' "$hits" | head -n 8 | while IFS= read -r line; do
          path=${line#"$repo/"}
          file=${path%%:*}
          rest=${path#*:}
          num=${rest%%:*}
          text=$(printf '%s' "${rest#*:}" | tr -s ' \t' ' ' | cut -c1-160)
          printf '%s  %s:%s  %s\n' "$r" "$file" "$num" "${text# }"
        done
        if [ "$total" -gt 8 ]; then
          printf '%s  ... %d more lines in %s\n' "$r" "$((total - 8))" "${f#"$repo/"}"
        fi
      done < <(pinning_files "$repo")
      [ "$found" = 1 ] || printf '%s  none\n' "$r"
    done <"$list"
  done
  ;;
*) usage ;;
esac

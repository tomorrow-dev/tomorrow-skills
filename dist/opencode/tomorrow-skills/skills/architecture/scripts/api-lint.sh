#!/usr/bin/env bash
# api-lint.sh [<spec>...] [--ruleset <file>] [--zalando] [--base <ref>]
# Lints OpenAPI documents with Spectral: the files given, or every openapi.*, swagger.* and *.openapi.* file
# outside node_modules, vendor, dist, build and .git. Ruleset: --ruleset, else the project's .spectral.{yaml,yml,json,js},
# else api-ruleset.yaml beside this script (spectral:oas plus Problem JSON errors, documented 4xx, verb-free
# kebab-case paths, no stack-trace fields, 429 headers). --zalando adds the Zalando ruleset (fetched from GitHub).
# --base <ref> also runs `oasdiff breaking --fail-on ERR` on each spec against its version at <ref>, when oasdiff is
# installed. Spectral is found as $SPECTRAL, `spectral` on PATH or node_modules/.bin/spectral; never downloaded.
# Exit: 0 green; 1 Spectral errors or a breaking change; 3 Spectral missing or no spec found; 64 usage error.
set -uo pipefail

usage() { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; }
here=$(cd "$(dirname "$0")" && pwd)
ZALANDO=https://raw.githubusercontent.com/baloise-incubator/spectral-ruleset/main/zalando.yml
ruleset="" zalando=0 base="" specs=()
while [ $# -gt 0 ]; do
  case $1 in
    -h | --help) usage; exit 0 ;;
    --ruleset) [ -f "${2:-}" ] || { usage >&2; exit 64; }; ruleset=$2; shift 2 ;;
    --zalando) zalando=1; shift ;;
    --base) [ -n "${2:-}" ] || { usage >&2; exit 64; }; base=$2; shift 2 ;;
    -*) usage >&2; exit 64 ;;
    *) [ -f "$1" ] || { echo "no such file: $1" >&2; exit 64; }; specs+=("$1"); shift ;;
  esac
done
if [ -n "$base" ]; then
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "--base needs a git repository" >&2; exit 64; }
  git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 64; }
fi

spectral=${SPECTRAL:-}
[ -n "$spectral" ] || spectral=$(command -v spectral || true)
[ -n "$spectral" ] || { [ -x node_modules/.bin/spectral ] && spectral=node_modules/.bin/spectral; }
if [ -z "$spectral" ]; then
  echo "skip: Spectral not installed (npm i -D @stoplight/spectral-cli@6, or set SPECTRAL); the API is unchecked"
  exit 3
fi

if [ ${#specs[@]} -eq 0 ]; then
  mapfile -t specs < <(find . \( -name node_modules -o -name vendor -o -name dist -o -name build -o -name .git \) -prune -o \
    -type f \( -iname 'openapi.y*ml' -o -iname 'openapi.json' -o -iname 'swagger.y*ml' -o -iname 'swagger.json' \
    -o -iname '*.openapi.y*ml' -o -iname '*.openapi.json' \) -print | sort)
fi
[ ${#specs[@]} -gt 0 ] || { echo "skip: no OpenAPI document found (openapi.yaml, swagger.json, *.openapi.yaml)"; exit 3; }

if [ -z "$ruleset" ]; then
  for r in .spectral.yaml .spectral.yml .spectral.json .spectral.js; do [ -f "$r" ] && { ruleset=$r; break; }; done
fi
[ -n "$ruleset" ] || ruleset=$here/api-ruleset.yaml
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ "$zalando" -eq 1 ]; then
  printf 'extends:\n  - %s\n  - %s\n' "$(cd "$(dirname "$ruleset")" && pwd)/$(basename "$ruleset")" "$ZALANDO" >"$tmp/ruleset.yaml"
  ruleset=$tmp/ruleset.yaml
fi

status=0
echo "spectral: ruleset $ruleset"
"$spectral" lint --ruleset "$ruleset" --fail-severity error "${specs[@]}" || status=1

if [ -n "$base" ]; then
  if ! command -v oasdiff >/dev/null; then
    echo "skip: oasdiff not installed (go install github.com/oasdiff/oasdiff@latest); breaking changes unchecked"
  else
    for s in "${specs[@]}"; do
      path=$(git ls-files --full-name -- "$s")
      if [ -z "$path" ] || ! git show "$base:$path" >"$tmp/base.${s##*.}" 2>/dev/null; then
        echo "oasdiff: $s is new since $base, nothing to compare"
        continue
      fi
      echo "oasdiff: $s against $base"
      oasdiff breaking --fail-on ERR "$tmp/base.${s##*.}" "$s" || status=1
    done
  fi
fi
exit "$status"

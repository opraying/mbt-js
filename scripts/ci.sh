#!/usr/bin/env bash
# Main CI gate: generate (cold checkout), tree integrity, package tests,
# 0-warning check, examples smoke, feature-guard lint and (when a baseline
# exists) the public API diff.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

echo "==> 0. generate (stamp-hit when up to date; recreates untracked stubs on a cold checkout)"
if ! compgen -G "metadata/idl/*.json" >/dev/null; then
  echo "    metadata/idl/ missing (fresh clone): ./scripts/fetch-metadata.sh"
  ./scripts/fetch-metadata.sh
fi
./scripts/js-build.sh generate

echo "==> 1. check-tree"
./scripts/check-tree.sh

echo "==> 1b. extern-abi"
node scripts/check-extern-abi.mjs

echo "==> 1c. mbt-idioms"
node scripts/check-mbt-idioms.mjs

echo "==> 1d. moonfmt (tracked MoonBit sources)"
./scripts/check-fmt.sh

echo "==> 2. package tests (JsRuntime, JsTools, generated)"
./scripts/js-build.sh test

echo "==> 3. whole-module 0-warning check (one moon process)"
./scripts/js-build.sh check

echo "==> 4. examples (hello, counter --smoke, showcase, habits, node_bun)"
moon run examples/hello --target js
moon run examples/counter --target js -- --smoke
moon run examples/showcase --target js
moon run examples/habits --target js -- --run
moon run examples/node_bun --target js

if command -v bun >/dev/null 2>&1; then
  echo "==> 4b. bun runtime gate (tests + ESM examples)"
  ./scripts/js-build.sh test --runtime bun
  ./scripts/js-build.sh run --runtime bun examples/hello
  ./scripts/js-build.sh run --runtime bun examples/counter -- --smoke
  ./scripts/js-build.sh run --runtime bun examples/showcase
  ./scripts/js-build.sh run --runtime bun examples/habits -- --run
  ./scripts/js-build.sh run --runtime bun examples/node_bun
fi

echo "==> 5. feature-detection guards (non-baseline packages)"
./scripts/check-feature-guards.sh

resolve_latest_baseline() {
  local root="$1"
  [[ -d "$root" ]] || return 1
  local latest=""
  latest="$(find "$root" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)"
  [[ -n "$latest" ]] || return 1
  printf '%s/%s\n' "$root" "$latest"
}
baseline="${API_BASELINE_DIR:-}"
if [[ -z "$baseline" ]]; then
  base_root="$(cd ../.. && pwd)/mbt-platforms/api-baselines/js"
  if ! baseline="$(resolve_latest_baseline "$base_root")"; then
    common_dir="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"
    primary_root="${common_dir%/.git}"
    if [[ -n "$primary_root" ]]; then
      alt_root="$(cd "$primary_root/../.." && pwd)/mbt-platforms/api-baselines/js"
      baseline="$(resolve_latest_baseline "$alt_root" || printf '%s\n' "$base_root")"
    else
      baseline="$base_root"
    fi
  fi
fi
if [[ -d "$baseline" ]]; then
  echo "==> 6. API diff vs $baseline"
  ./scripts/api-snapshot.sh diff "$baseline"
else
  echo "==> 6. API diff skipped (no baseline at $baseline; set API_BASELINE_DIR)"
fi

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

echo "==> 2. package tests (JsRuntime, JsTools, generated)"
./scripts/js-build.sh test

echo "==> 3. whole-module 0-warning check (one moon process)"
./scripts/js-build.sh check

echo "==> 4. examples (hello, counter --smoke, showcase, habits)"
moon run examples/hello --target js
moon run examples/counter --target js -- --smoke
moon run examples/showcase --target js
moon run examples/habits --target js -- --run

echo "==> 5. feature-detection guards (non-baseline packages)"
./scripts/check-feature-guards.sh

baseline="${API_BASELINE_DIR:-$(cd ../.. && pwd)/mbt-platforms/api-baselines/js/0.1.0}"
if [[ -d "$baseline" ]]; then
  echo "==> 6. API diff vs $baseline"
  ./scripts/api-snapshot.sh diff "$baseline"
else
  echo "==> 6. API diff skipped (no baseline at $baseline; set API_BASELINE_DIR)"
fi

#!/usr/bin/env bash
# Main CI gate: tree integrity, JsTools tests, 0-warning check, JsRuntime
# tests, and examples/hello smoke.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

echo "==> 0. generate (stamp-hit when up to date; recreates untracked stubs on a cold checkout)"
./scripts/js-build.sh generate

echo "==> 1. check-tree"
./scripts/check-tree.sh

echo "==> 2. package tests (JsRuntime, JsTools, generated)"
./scripts/js-build.sh test

echo "==> 3. whole-module 0-warning check (one moon process)"
./scripts/js-build.sh check

echo "==> 4. examples/hello"
moon run examples/hello --target js

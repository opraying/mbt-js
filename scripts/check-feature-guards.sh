#!/usr/bin/env bash
# Feature-detection lint (API_CONSISTENCY.md D9 / S7): every package outside
# the WinterTC baseline (allowlist phase 2) must export is_available() and
# guard every constructor, static and free function with require_available().
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

pkgs="$(moon run JsTools --target js -- --print-allowlist 2>/dev/null | awk '$1 == 2 {print $4}' | sort -u)"
[[ -n "${pkgs}" ]] || { echo "check-feature-guards: no phase-2 packages listed" >&2; exit 1; }

python3 - ${pkgs} <<'PY'
import glob, re, sys
errors, guarded, n_pkgs = [], 0, 0
for pkg in sys.argv[1:]:
    files = sorted(glob.glob(f"generated/{pkg}/*.generated.mbt"))
    if not files:
        errors.append(f"{pkg}: no generated sources (run ./scripts/js-build.sh generate)")
        continue
    n_pkgs += 1
    src = "\n".join(open(f, encoding="utf-8").read() for f in files)
    if "pub fn is_available() -> Bool" not in src:
        errors.append(f"{pkg}: missing is_available()")
    lines = src.split("\n")
    for i, line in enumerate(lines):
        if not re.match(r"pub (async )?fn ", line) or "self : " in line:
            continue
        if "::cast(" in line or "::from_string(" in line or line.startswith("pub fn is_available("):
            continue
        if i + 1 >= len(lines) or lines[i + 1].strip() != "require_available()":
            errors.append(f"{pkg}: unguarded {line.strip()[:90]}")
        else:
            guarded += 1
for e in errors:
    print(f"error: {e}", file=sys.stderr)
if errors:
    sys.exit(1)
print(f"check-feature-guards: ok ({n_pkgs} non-baseline packages, {guarded} guarded entry points)")
PY

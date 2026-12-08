#!/usr/bin/env bash
# Feature-detection lint (API_CONSISTENCY.md D9 / S7): every package outside
# the WinterTC baseline (allowlist phase 2) must export is_available() and
# guard every constructor, static and free function with require_available().
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

pkgs="$(moon run JsTools --target js -- --print-allowlist 2>/dev/null | awk '$1 == 2 {print $4}' | sort -u)"
[[ -n "${pkgs}" ]] || { echo "check-feature-guards: no phase-2 packages listed" >&2; exit 1; }

python3 - ${pkgs} <<'PY'
import glob, os, re, sys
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
        if not re.match(r"pub (async )?fn ", line):
            continue
        # moonfmt may split a signature over several lines: join it up to the
        # line that opens the body, so the lint does not depend on layout.
        j = i
        while (
            not lines[j].rstrip().endswith("{")
            and j + 1 < len(lines)
            and lines[j + 1].startswith((" ", ")"))
        ):
            j += 1
        sig = " ".join(s.strip() for s in lines[i : j + 1])
        if "self : " in sig:
            continue
        if "::cast(" in sig or "::from_string(" in sig or line.startswith("pub fn is_available("):
            continue
        if j + 1 >= len(lines) or lines[j + 1].strip() != "require_available()":
            errors.append(f"{pkg}: unguarded {sig[:90]}")
        else:
            guarded += 1
    typed_path = f"{pkg}/typed.mbt"
    if os.path.isfile(typed_path) and pkg.startswith(("Node", "Bun")):
        tsrc = open(typed_path, encoding="utf-8").read()
        tlines = tsrc.split("\n")
        guarded_names = set(re.findall(r"pub (?:async )?fn(?:\[[^\]]*\])? ([A-Za-z0-9_:]+)\(", src))
        i = 0
        while i < len(tlines):
            line = tlines[i]
            if re.match(r"pub (async )?fn\b", line):
                sig_lines = [line]
                j = i
                while not tlines[j].rstrip().endswith("{") and j + 1 < len(tlines):
                    j += 1
                    sig_lines.append(tlines[j])
                sig = " ".join(s.strip() for s in sig_lines)
                k = j + 1
                body_lines = []
                while k < len(tlines):
                    body_lines.append(tlines[k])
                    if tlines[k].startswith("}"):
                        break
                    k += 1
                body = "\n".join(body_lines)
                is_free_or_static = (
                    "self : " not in sig
                    and "::cast(" not in sig
                    and "::from_string(" not in sig
                    and "::from_any(" not in sig
                    and "::from(" not in sig
                    and "::to_js_any(" not in sig
                )
                if is_free_or_static:
                    if (
                        "require_available()" in body
                        or "is_available()" in body
                        or any(f"{g}(" in body for g in guarded_names if not g.endswith("is_available"))
                    ):
                        guarded += 1
                    else:
                        errors.append(f"{pkg}/typed.mbt: unguarded {sig[:90]}")
                i = k + 1
                continue
            i += 1
for e in errors:
    print(f"error: {e}", file=sys.stderr)
if errors:
    sys.exit(1)
print(f"check-feature-guards: ok ({n_pkgs} non-baseline packages, {guarded} guarded entry points)")
PY

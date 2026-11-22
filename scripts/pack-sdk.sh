#!/usr/bin/env bash
# Build a consumer-facing source SDK tarball.
#
# Consumers do NOT need JsTools or metadata/. They run --target js against
# JsRuntime and (once generated) the PascalCase packages.
#
# Usage:
#   ./scripts/pack-sdk.sh              # pack current tree
#   ./scripts/pack-sdk.sh --generate   # run JsTools generate first, then pack
#   ./scripts/pack-sdk.sh --check      # pack then publish-check inside stage
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

DO_GENERATE=0
DO_CHECK=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --generate) DO_GENERATE=1; shift ;;
    --check) DO_CHECK=1; shift ;;
    -j|--jobs) shift 2 ;;
    -j*|--jobs=*) shift ;;
    -h|--help)
      sed -n '2,12p' "$0"
      exit 0
      ;;
    *)
      echo "unknown arg: $1" >&2
      exit 1
      ;;
  esac
done

VERSION="$(python3 - <<'PY'
import re
text = open("moon.mod").read()
m = re.search(r'version\s*=\s*"([^"]+)"', text)
print(m.group(1) if m else "0.0.0")
PY
)"
NAME="js-${VERSION}"
OUT_ROOT="_release"
TARBALL="${OUT_ROOT}/${NAME}.tar.gz"
mkdir -p "${OUT_ROOT}"
TMP="$(mktemp -d "${OUT_ROOT}/.pack.XXXXXX")"
STAGE="${TMP}/${NAME}"
trap 'rm -rf "${TMP}"' EXIT

if [[ "${DO_GENERATE}" -eq 1 ]]; then
  echo "==> generate"
  ./scripts/js-build.sh generate
fi

if [[ ! -d JsRuntime ]]; then
  echo "error: JsRuntime/ missing" >&2
  exit 1
fi

echo "==> staging ${STAGE}"
mkdir -p "${STAGE}"

rsync -a \
  --exclude '/JsTools/' \
  --exclude '/examples/' \
  --exclude '/metadata/' \
  --exclude '.git/' \
  --exclude '.direnv/' \
  --exclude '_build/' \
  --exclude '_cache/' \
  --exclude '_release/' \
  --exclude '.worktrees/' \
  --exclude 'scratchpad/' \
  --exclude '**/pkg.generated.mbti' \
  --exclude '.DS_Store' \
  ./ "${STAGE}/"

if [[ -e "${STAGE}/JsTools" ]]; then
  echo "error: staged SDK contains JsTools/" >&2
  exit 1
fi

# Normalize any absolute symlinks into generated/ so the tarball is relocatable.
python3 - "${STAGE}" <<'PY'
import glob, os, sys
stage = os.path.abspath(sys.argv[1])
gen_root = os.path.join(stage, "generated")
for link in sorted(glob.glob(os.path.join(stage, "*", "*.generated.mbt"))):
    if not os.path.islink(link):
        continue
    pkg = os.path.basename(os.path.dirname(link))
    base = os.path.basename(link)
    target = os.path.join(gen_root, pkg, base)
    if os.path.isfile(target):
        rel = os.path.relpath(target, os.path.dirname(link))
        if os.readlink(link) != rel:
            os.unlink(link)
            os.symlink(rel, link)
PY

if command -v pigz >/dev/null 2>&1; then
  tar -C "${TMP}" -cf - "${NAME}" | pigz -1 > "${TARBALL}"
else
  GZIP=-1 tar -C "${TMP}" -czf "${TARBALL}" "${NAME}"
fi
echo "wrote ${TARBALL}"

if [[ "${DO_CHECK}" -eq 1 ]]; then
  echo "==> publish-check in stage"
  (
    cd "${STAGE}"
    ./scripts/check-tree.sh
    moon check --deny-warn --target js
  )
fi

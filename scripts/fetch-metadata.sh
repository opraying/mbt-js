#!/usr/bin/env bash
# Vendor generator inputs into metadata/.
#
#   TypeScript lib.es*.d.ts  -> metadata/ecma/   (never lib.dom*)
#   w3c/webref idlparsed JSON -> metadata/idl/   (curated branch)
#
# Idempotent. Does not commit node_modules.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

WEBREF_BASE="${WEBREF_BASE:-https://w3c.github.io/webref/ed/idlparsed}"
TS_BASE="${TS_BASE:-https://cdn.jsdelivr.net/npm/typescript/lib}"

mkdir -p metadata/idl metadata/ecma

# WinterTC / ECMA-429 specs + browser DOM/CSSOM/UI/Canvas/WebGL/WebGPU/Media/WebAudio specs.
SPECS=(
  url
  urlpattern
  fetch
  encoding
  compression
  console
  streams
  FileAPI
  webidl
  hr-time-3
  webcrypto-2
  wasm-js-api-2
  wasm-web-api-2
  dom
  html
  xhr
  geometry-1
  cssom-1
  cssom-view-1
  css-font-loading-3
  css-conditional-3
  css-animations-1
  css-transitions-1
  uievents
  pointerevents4
  touch-events
  input-events-2
  clipboard-apis
  selection-api
  web-animations-1
  web-animations-2
  resize-observer-1
  intersection-observer
  performance-timeline
  SVG2
  svg-animations
  svg-paths
  webgl1
  webgl2
  webgpu
  webaudio-1.1
  mediacapture-streams
  mediastream-recording
  media-source-2
  webrtc
  gamepad
  permissions
  notifications
  screen-wake-lock
  fs
  file-system-access
  geolocation
  fullscreen
  eyedropper-api
  requestidlecallback
  wai-aria-1.3
)

# ECMA-262 TypeScript libs. lib.dom* is forbidden.
ES_LIBS=(
  lib.es5.d.ts
  lib.es2015.core.d.ts
  lib.es2015.collection.d.ts
  lib.es2015.iterable.d.ts
  lib.es2015.generator.d.ts
  lib.es2015.promise.d.ts
  lib.es2015.proxy.d.ts
  lib.es2015.reflect.d.ts
  lib.es2015.symbol.d.ts
  lib.es2015.symbol.wellknown.d.ts
  lib.es2016.array.include.d.ts
  lib.es2017.object.d.ts
  lib.es2017.sharedmemory.d.ts
  lib.es2017.string.d.ts
  lib.es2018.asynciterable.d.ts
  lib.es2020.bigint.d.ts
  lib.es2020.promise.d.ts
  lib.es2021.weakref.d.ts
  lib.es2024.collection.d.ts
  lib.esnext.disposable.d.ts
  lib.esnext.float16.d.ts
  lib.esnext.iterator.d.ts
)

download() {
  local url="$1" dest="$2"
  if curl -fsSL "$url" -o "${dest}.tmp"; then
    mv "${dest}.tmp" "$dest"
    echo "ok  ${dest}"
    return 0
  fi
  rm -f "${dest}.tmp"
  echo "skip ${url}" >&2
  return 1
}

echo "==> webref idlparsed"
n_idl=0
for spec in "${SPECS[@]}"; do
  if download "${WEBREF_BASE}/${spec}.json" "metadata/idl/${spec}.json"; then
    n_idl=$((n_idl + 1))
  fi
done

echo "==> TypeScript lib.es*"
n_es=0
for lib in "${ES_LIBS[@]}"; do
  case "${lib}" in
    *dom*) echo "error: refusing ${lib}" >&2; exit 1 ;;
  esac
  if download "${TS_BASE}/${lib}" "metadata/ecma/${lib}"; then
    n_es=$((n_es + 1))
  fi
done

if ls metadata/ecma/lib.dom* >/dev/null 2>&1; then
  echo "error: lib.dom files present under metadata/ecma/" >&2
  exit 1
fi

{
  echo "webref_base=${WEBREF_BASE}"
  echo "typescript_base=${TS_BASE}"
  echo "fetched_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "idl_files=${n_idl}"
  echo "ecma_files=${n_es}"
} > metadata/REVISION

echo "wrote metadata/REVISION (idl=${n_idl} ecma=${n_es})"
test "${n_idl}" -ge 8
# ECMA libs are best-effort; Json.ir.json is the seed the emitter requires.
if [[ "${n_es}" -eq 0 ]]; then
  echo "warn: no lib.es* downloaded; continuing with metadata/ecma/*.ir.json seeds" >&2
fi

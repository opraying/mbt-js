#!/usr/bin/env bash
# Unpack a packed SDK tarball into a temporary workspace and run a minimal
# consumer app via moon.work (without JsTools or metadata).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

ROOT="$(pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/js-sdk-consumer.XXXXXX")"
trap 'rm -rf "${WORK}"' EXIT

mkdir -p _release
TARBALL="$(ls -1 "${ROOT}"/_release/js-*.tar.gz 2>/dev/null | tail -1 || true)"

if [[ "${JS_SDK_REUSE:-0}" != 1 || -z "${TARBALL}" || ! -f "${TARBALL}" ]]; then
  echo "==> packing SDK"
  ./scripts/pack-sdk.sh
  TARBALL="$(ls -1 "${ROOT}"/_release/js-*.tar.gz | tail -1)"
fi

SDK="$(basename "${TARBALL}" .tar.gz)"
tar -xzf "${TARBALL}" -C "${WORK}"
for d in JsTools examples metadata; do
  if [[ -e "${WORK}/${SDK}/${d}" ]]; then
    echo "error: packed SDK contains ${d}/ (see .moonignore / pack-sdk.sh)" >&2
    exit 1
  fi
done

DEMO="${WORK}/hello-app"
mkdir -p "${DEMO}"

cat > "${WORK}/moon.work" <<EOF
members = [
  "${SDK}",
  "hello-app",
]
EOF

JS_VER="$(sed -nE 's/^version[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' "${ROOT}/moon.mod" | head -1)"
JS_VER="${JS_VER:-0.1.3}"

cat > "${DEMO}/moon.mod" <<EOF
name = "demo/hello-app"
version = "0.1.0"
import {
  "opraying/js@${JS_VER}",
}
preferred_target = "js"
supported_targets = "js"
EOF

cat > "${DEMO}/moon.pkg" <<'EOF'
import {
  "opraying/js/JsRuntime",
  "opraying/js/Event",
  "opraying/js/Fetch",
  "opraying/js/IndexedDB",
}
pkgtype(kind: "executable")
supported_targets = "js"
options(
  link: {
    "js": {
      "format": "esm",
    },
  },
)
EOF

# Habit-shaped consumer: T::new, EventTarget::on -> Subscription, iter2,
# JsError classification, feature detection, and run_async (no direct
# moonbitlang/core/async import needed without `async fn main`).
cat > "${DEMO}/main.mbt" <<'EOF'
fn main {
  let count : Ref[Int] = { val: 0 }
  let target = @Event.EventTarget::new() catch { e => abort("\{e}") }
  let sub = target.on("click", fn(_e) { count.val += 1 })
  for _ in 0..<2 {
    let ev = @Event.Event::new("click") catch { e => abort("\{e}") }
    ignore(target.dispatch_event(ev)) catch { e => abort("\{e}") }
  }
  sub.cancel()
  let h = @Fetch.Headers::new() catch { e => abort("\{e}") }
  h.append("x", "1") catch { e => abort("\{e}") }
  let unavailable = (try { ignore(@IndexedDB.open("x")); false } catch { e => e.is_unavailable() }) ||
    @IndexedDB.is_available()
  @JsRuntime.run_async(async fn() {
    let body = @Fetch.fetch("data:,sdk").text()
    let obj = @JsRuntime.from_entries([
      ("ok", @JsRuntime.any(count.val == 2 && h.iter2().iter().count() == 1 && unavailable && body == "sdk")),
    ])
    println(@JsRuntime.json_stringify(obj))
  })
}
EOF

echo "==> tarball $(ls -lh "${TARBALL}" | awk '{print $5,$9}')"
du -sh "${WORK}/${SDK}"

echo "==> moon run consumer via workspace (Node ESM)"
(
  cd "${DEMO}"
  moon check . --target js --deny-warn
  moon run . --target js
  if command -v bun >/dev/null 2>&1; then
    echo "==> moon run consumer via workspace (Bun ESM)"
    MOON_NODE_OVERRIDE="$(command -v bun)" moon run . --target js
  fi
)
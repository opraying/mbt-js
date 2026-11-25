#!/usr/bin/env bash
# Scaffold the JS counter example app under examples/<name>/.
# Usage: ./scripts/new-app.sh <name>
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ $# -ne 1 ]]; then
  echo "Usage: ./scripts/new-app.sh <name>" >&2
  exit 1
fi

NAME="$1"
if [[ ! "${NAME}" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo "error: app name must match ^[a-zA-Z0-9_-]+$ (got '${NAME}')" >&2
  exit 1
fi

DIR="examples/${NAME}"
if [[ -e "${DIR}" ]]; then
  echo "error: ${DIR} already exists" >&2
  exit 1
fi

mkdir -p "${DIR}"

cat > "${DIR}/moon.pkg" <<'EOF'
import {
  "moonbitlang/async",
  "moonbitlang/core/env",
  "opraying/js/JsRuntime",
  "opraying/js/Event",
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

# The JS counter (API_CONSISTENCY.md D12): an EventTarget receives "click"
# events from a timer (no DOM); --smoke stops after two clicks.
cat > "${DIR}/main.mbt" <<'EOF'
///|
async fn main {
  let smoke = @env.args().contains("--smoke")
  let clicks = if smoke { 2 } else { 5 }
  let button = @Event.EventTarget::new() catch { e => abort("\{e}") }
  let count : Ref[Int] = { val: 0 }
  let sub = button.on("click", fn(_e) {
    count.val += 1
    println("Count: \{count.val}")
  })
  let ticker = @JsRuntime.on_timeout(20, fn() {
    let click = @Event.Event::new("click") catch { e => abort("\{e}") }
    ignore(button.dispatch_event(click)) catch { e => abort("\{e}") }
  })
  while count.val < clicks {
    @JsRuntime.sleep_ms(5)
  }
  ticker.cancel()
  sub.cancel()
  println("count=\{count.val}")
}
EOF

echo "Created ${DIR}/ (run with: moon run ${DIR} --target js -- --smoke)"

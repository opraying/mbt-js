# opraying/js

MoonBit bindings for the **JavaScript host** — ECMAScript built-ins and the [Minimum Common Web API](https://min-common-api.proposal.wintertc.org/) (ECMA-429 / WinterTC). MoonBit compiles to JS and these packages call the APIs already on `globalThis` (V8 in a browser, Node, Deno, Bun). This is not a native embedding of an engine.

Phase 1 is the closed WinterTC + ECMA-262 surface. DOM, canvas, and npm packages are out of scope. Node.js and extra browser APIs (IndexedDB, `Storage`, `WebSocket`, Workers) are phase 2.

## Platform requirements

- MoonBit (`moon`) with the JS backend
- Node.js 18+ (or Deno / Bun / a browser) to **run** the compiled JS
- Python 3 (tree / pack scripts)

## Quick Start

Add `opraying/js` in your `moon.mod` (or resolve a local checkout / unpacked SDK via `moon.work`):

```
// moon.mod
import {
  "opraying/js@0.1.0",
}
```

```
// moon.pkg
import {
  "opraying/js/JsRuntime",
}
pkgtype(kind: "executable")
supported_targets = "js"
```

Run the included example or scaffold a new app:

```bash
moon run examples/hello --target js
./scripts/new-app.sh my-app
```

## API conventions

- **Host JS, not native FFI.** `extern "js"` and `%identity` only. There is no GIL, no `moonbit_make_external_object`, and no linker prebuild.
- **Opaque handles are `#external pub type T`.** A zero-field `struct T {}` is a ZST on the JS backend and returns `undefined`. This is the opposite of the native-platform rule.
- **`null` is not `T?`.** Use `@JsRuntime.Nullable[T]` / `Nullish[T]` on fields and `identity_option` at the boundary.
- **Errors.** Host throws become `raise @JsRuntime.JsError` on every constructor and sync method. Public typed APIs do not return `Result` for that.
- **Promises.** Private FFI may return `@JsRuntime.Promise[T]`; the public function is `async fn` and calls `wait()`.
- **No raw `extern "js"` in app code.** Only `JsRuntime` (hand-written) and `generated/` (from `JsTools`) contain it.
- **`snake_case` public functions**, PascalCase types. Host constructor names stay recognizable (`Request`, `URL`).

## Key packages

- [JsRuntime](JsRuntime) — Hand-written runtime (`Any`, `Nullable` / `Nullish`, `Promise`, `JsError`, JSON, timers)
- [JsTools](JsTools/TRANSLATOR.md) — Web IDL / `lib.es*` translator (emitter not landed; allowlist is executable)
- Generated PascalCase packages (`Json`, `Fetch`, `Url`, `Streams`, …) — phase 1, listed in `JsTools/allowlist.mbt`

## Examples

- [hello](examples/hello) — `JsRuntime` smoke: objects, JSON, `try_sync`, a resolved Promise

## Documentation

- [BUILD.md](BUILD.md) — check, test, generate, and SDK packaging guide
- [JsTools/TRANSLATOR.md](JsTools/TRANSLATOR.md) — translator contract, allowlist, ABI rules
- [AGENTS.md](AGENTS.md) — repository layout, FFI invariants, and contributor rules

## License

[Apache-2.0](LICENSE)

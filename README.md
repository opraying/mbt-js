# opraying/js

MoonBit bindings for the **JavaScript host** — ECMAScript built-ins and the [Minimum Common Web API](https://min-common-api.proposal.wintertc.org/) (ECMA-429 / WinterTC). MoonBit compiles to JS and these packages call the APIs already on `globalThis` (V8 in a browser, Node, Deno, Bun). This is not a native embedding of an engine.

Phase 1 is the closed WinterTC + ECMA-262 baseline. Phase 2 adds host-specific APIs: Node.js (`Node*`, including `NodeSqlite`, `NodeUrl`, `NodeModule`, `NodePerfHooks`, `NodeDiagnosticsChannel`, `NodeV8`), Bun (`Bun`, `BunSqlite`, `BunFfi`, `BunJsc`), browser non-DOM (`IndexedDB`, `Storage`, `WebSocket`, Workers, …), and 16 topologically layered browser DOM/Web API packages (`Geometry`, `Dom`, `Css`, `UiEvent`, `Animation`, `Observer`, `Svg`, `Html`, `Canvas`, `Window`, `WebGL`, `WebGPU`, `Media`, `WebAudio`, `Gamepad`, `BrowserSystem`). npm packages and `lib.dom.d.ts` remain out of scope.

## Platform requirements

- MoonBit (`moon`) with the JS backend (ESM-first `options(link: { "js": { "format": "esm" } })`)
- Node.js 22+ (or Bun 1.x / Deno / a browser) to **run** the compiled JS
- Python 3 (tree / pack scripts)

## Quick Start

Add `opraying/js` in your `moon.mod` (or resolve a local checkout / unpacked SDK via `moon.work`):

```
// moon.mod
import {
  "opraying/js@0.2.0",
}
```

```
// moon.pkg
import {
  "opraying/js/JsRuntime",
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
```

Run the included examples, run a standalone `.mbt` / `.mbtx` file directly, or scaffold a new ESM app:

```bash
moon run examples/hello --target js
./scripts/js-build.sh run --runtime bun examples/node_bun
./scripts/js-build.sh run --runtime all path/to/script.mbt
./scripts/js-build.sh test --runtime all
./scripts/new-app.sh my-app
```

Built-in host modules (`node:*`, `bun:*`) load synchronously via `process.getBuiltinModule(...)` (with `require(...)` fallback) so generated packages work in pure ESM without `createRequire`. For dynamic ESM imports (`import("./mod.js")` or `data:` URLs) and pure-ESM module resolution, use `@JsRuntime.import_module(specifier)` and `@JsRuntime.resolve_module(specifier, parent?)`.

`async fn main` runs on the toolchain's `moonbitlang/core/async` (no module dependency). Apps that call `@async.*` directly import `"moonbitlang/core/async"` and acknowledge the experimental package with `options("allow-experimental-packages": [ "moonbitlang/core/async" ])` in their `moon.pkg`. Without `async fn main`, start async work from `fn main` with `@JsRuntime.run_async(async fn() { ... })`.

## Habits

The same tasks are written the same way on every opraying platform binding (API_CONSISTENCY.md §3). The JS shapes, compiled by the whole-module check from [examples/habits](examples/habits/main.mbt):

```moonbit
// Show text / DOM UI (check @Window.is_available() for browser DOM)
async fn main {
  println("Hello from MoonBit")
}

// HTTP GET (bytes)
async fn fetch(url : String) -> Bytes raise @JsRuntime.JsError {
  @Fetch.fetch(url).bytes()
}

// Async with a timeout: the host fetch is aborted on timeout
@JsRuntime.run_async(async fn() {
  match @JsRuntime.with_timeout_ms(5000, async fn() { fetch(url) }) {
    Some(bytes) => println("got \{bytes.length()} bytes")
    None => println("timed out")
  }
})
// raising form: @JsRuntime.with_timeout(5000, f) catch { e => if e.is_timeout() { ... } }

// Handle a "click": an EventTarget stands in for the button
let target = @Event.EventTarget::new()
let sub = target.on("click", fn(_e) { count.val += 1 })   // -> @JsRuntime.Subscription
ignore(target.dispatch_event(@Event.Event::new("click")))
sub.cancel()

// Read a file (Node only: @NodeFsPromises.is_available())
let text = @NodeFsPromises.read_file(path)

// No host classes to subclass: pass a host-shaped object
let source = @JsRuntime.from_entries([("start", @JsRuntime.from_fn1(fn(_ctrl : @JsRuntime.Any) { () }))])
```

Errors: every host failure is `@JsRuntime.JsError` with `name()`/`domain()` (`TypeError`, `AbortError`, …), `message()`, `code()` (`DOMException.code` or 0), `value()` (the thrown JS value), and the classifiers `is_cancelled()` (`AbortError`, incl. a cancelled MoonBit task), `is_timeout()` (`TimeoutError`) and `is_unavailable()` (`NotSupportedError` from a feature guard, or a `ReferenceError` for a missing global).

Feature detection: packages outside the WinterTC baseline (`IndexedDB`, `Storage`, `WebSocket`, `Worker`, `LockManager`, `Geometry`, `Dom`, `Css`, `UiEvent`, `Animation`, `Observer`, `Svg`, `Html`, `Canvas`, `Window`, `WebGL`, `WebGPU`, `Media`, `WebAudio`, `Gamepad`, `BrowserSystem`, …, every `Node*`, every `Bun*`) export `is_available() -> Bool`; on a host without the API their constructors, statics and free functions raise `NotSupportedError` (`is_unavailable()`). `@JsRuntime.has_animation_frame()` guards `request_animation_frame` / `on_animation_frame` / `next_animation_frame`. `@JsRuntime.{is_node, is_bun, is_deno, runtime_name, import_module, builtin_module, resolve_module}` inspect the host and resolve/load ESM and builtin modules cleanly.

Async kit (`@JsRuntime`): `run_async`, `sleep_ms`, `yield_now`, `with_timeout_ms`, `with_timeout`, `all_async`, `any_async`, `on_timeout(ms, f) -> Subscription`. Apps do not import `moonbitlang/core/async` packages for these.

Naming: constructors are `T::new(...)` (later IDL overloads `T::from_<x>`); getters have no `get_`; labels are snake_case; overloads are suffixed by their distinguishing parameter (`FormData::append_blob`), statics that clash with an instance member get `from_` (`Response::from_json`); `T::cast(any) -> T?` checks `instanceof`; `x.as_<base>()` upcasts; iterable host objects have `iter()` / `iter2()`. Every generated item links its MDN / nodejs.org page (`/// Docs:`).

## API conventions

- **Host JS, not native FFI.** `extern "js"` and `%identity` only. There is no GIL, no `moonbit_make_external_object`, and no linker prebuild.
- **Opaque handles are `#external pub type T`.** A zero-field `struct T {}` is a ZST on the JS backend and returns `undefined`. This is the opposite of the native-platform rule.
- **`null` is not `T?`.** Use `@JsRuntime.Nullable[T]` / `Nullish[T]` on fields and `identity_option` at the boundary.
- **Errors.** Host throws become `raise @JsRuntime.JsError` (name, message, the thrown value) on every constructor and sync method. Public typed APIs do not return `Result` for that.
- **Promises.** Private FFI may return `@JsRuntime.Promise[T]`; the public function is `async fn` and calls `wait()`.
- **No raw `extern "js"` in app code.** Only `JsRuntime` (hand-written) and `generated/` (from `JsTools`) contain it.
- **`snake_case` public functions**, PascalCase types. Host constructor names stay recognizable (`Request`, `URL`).

## Key packages

- [JsRuntime](JsRuntime) — Hand-written runtime (`Any`, `Nullable` / `Nullish`, `Promise`, `JsError`, async kit, `Subscription`, JSON, timers)
- [JsTools](JsTools/TRANSLATOR.md) — Web IDL / `lib.es*` translator (not shipped in the registry archive)
- Generated PascalCase packages (`Json`, `Fetch`, `Url`, `Streams`, `NodeFs`, `Dom`, `Canvas`, `Window`, `WebGPU`, …) — phase 1 & phase 2, listed in `JsTools/allowlist.mbt`

## Examples

- [hello](examples/hello) — `JsRuntime` smoke: objects, JSON, `try_sync`, a resolved Promise, a `data:` fetch
- [counter](examples/counter) — the cross-platform counter: an `EventTarget` clicked by a timer (`--smoke`: two clicks, `count=2`)
- [showcase](examples/showcase) — fetch, streams, Web Crypto, timeouts, abort, feature detection
- [habits](examples/habits) — the README "Habits" snippets, compile-checked
- [node_bun](examples/node_bun) — ESM cross-host demo (`import_module`, `NodeUrl`, `NodeSqlite`, `NodeStream` Web bridges, `NodeV8`, `Bun.serve_fetch`, `BunSqlite`, `Bun.zstd`)

## Documentation

- [BUILD.md](BUILD.md) — check, test, generate, and SDK packaging guide
- [JsTools/TRANSLATOR.md](JsTools/TRANSLATOR.md) — translator contract, allowlist, ABI rules
- [AGENTS.md](AGENTS.md) — repository layout, FFI invariants, and contributor rules

## License

[Apache-2.0](LICENSE)
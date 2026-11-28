# Translator contract (`JsTools`)

`JsTools` is the single binding generator for `opraying/js`. Packages never invent private emitters or hand-edit `generated/`. If a host API needs a shape listed under **Not yet**, extend `JsTools` with a whitebox test (`*_wbtest.mbt`) and regenerate.

MoonBit compiles **to JavaScript**. The generator emits MoonBit that calls the host through `extern "js"` (or through `JsRuntime` helpers). It does not embed V8, does not link native Node addons, and does not bind npm packages or `lib.dom.d.ts`.

## Source of truth

| Concern | File / input |
| --- | --- |
| Closed API surface | `JsTools/allowlist.mbt` (this is the allowlist; not `lib.dom.d.ts`) |
| ECMA-262 builtins | TypeScript `lib.es*.d.ts` under `metadata/ecma/` (never `lib.dom.d.ts`) |
| Minimum Common Web API | [ECMA-429 / WinterTC](https://min-common-api.proposal.wintertc.org/) interface table, implemented from WHATWG/W3C Web IDL (`metadata/idl/`, `@webref/idl`) |
| Node.js (phase 2) | Seed IR snapshots under `metadata/ecma/Node*.ir.json` (`node_apis()`) |
| Bun (phase 2) | Seed IR snapshots under `metadata/ecma/Bun*.ir.json` (`bun_apis()`: `globalThis.Bun` + `bun:*`) |
| Browser non-DOM (phase 2) | Seed IR (`metadata/ecma/*.ir.json`) filtered by `browser_non_dom()` |
| Browser DOM & Web APIs (phase 2) | 50 `w3c/webref` `idlparsed` JSON specs under `metadata/idl/` filtered by `browser_dom_apis()` (`Geometry` -> ... -> `BrowserSystem`) |
| Config | `<Pkg>/translation-config.toml` (`[allowlist]`, `[skiplist]` `members`/`interfaces`, `[rename]`, `[overload]`) |
| CLI | `JsTools/main.mbt` — `generate`, `--with-deps`, `--force`, `--readmes`, `--print-allowlist` |

`allowlist.mbt` is executable documentation. `moon test JsTools --target js` must keep the WinterTC, Node, browser non-DOM, browser DOM, and legacy forbidden names in lockstep with this file.

## Input sources

1. **ECMA-262**: `metadata/ecma/lib.es*.d.ts` from the TypeScript `lib` folder. Drop `lib.dom.d.ts`, `lib.webworker.d.ts` (too much HTML), and anything under `lib.dom*`.
2. **Web IDL**: `metadata/idl/*.idl` from [w3c/webref](https://github.com/w3c/webref) (`idl/`). The translator loads every file, then **keeps only** interfaces / globals listed in `wintercg_interfaces()` / `wintercg_globals()` during phase 1.
3. **`@types/node`** (phase 2): a pinned snapshot. Do not crawl `node_modules` at generate time on a developer laptop in an uncontrolled way — vendor the `.d.ts` like `android.jar` / `.winmd` / `.gir`.
4. **`translation-config.toml`**: per generated package. Same role as `JniTools` / `GtkTools` config: skip, rename, overload pins.

Fetch scripts (to be added with the emitter): `scripts/fetch-metadata.sh`.

## Can / Cannot / Not yet

| Bucket | Status | Details |
| --- | --- | --- |
| **Allowlist data** | Can | `ecma_builtins`, `wintercg_interfaces`, `wintercg_globals`, `browser_non_dom`, `browser_dom_apis`, `node_apis`, `bun_apis`, `forbidden` |
| **CLI** | Can | `generate`, `--with-deps`, `--force`, `--readmes`, `--print-allowlist`, `--print-packages` |
| **ECMA-262 builtins** | Can (seed IR) | `metadata/ecma/*.ir.json`; full `lib.es*.d.ts` parse still **Not yet** |
| **WinterTC / ECMA-429** | Can (phase 1 subset) | Parse vendored `metadata/idl/*.json`; emit when metadata + IR map (e.g. `Json`, `Url`); unmapped members skipped with comments |
| **Opaque JS handles** | Can (runtime) | `#external pub type T` in `JsRuntime`; generated types follow the same rule. Zero-field `struct T {}` is **Cannot** (ZST, returns `undefined`) |
| **`extern "js"` in generated code** | Can | Emitter writes `generated/<Pkg>/*.generated.mbt` and symlinks under `<Pkg>/`. User packages never write `extern "js"` |
| **`Nullable[T]` / `Nullish[T]`** | Can (runtime) | Struct fields that are `T \| null` / `T \| null \| undefined`. `T?` only at function params/returns after `identity_option` |
| **Promises** | Can (runtime) | Private FFI returns `Promise[T]`; public API is `async fn` + `wait()` on `moonbitlang/core/async`. `fetch` uses `run_js_promise` so cancel aborts the host `AbortSignal`. |
| **Errors** | Can (runtime) | Host throws → `raise JsError`; MoonBit `raise` exported to JS via `export_sync` |
| **FixedArray in FFI** | Can (runtime) | `extern "js"` takes `FixedArray[T]`; public wrappers may return `Array[T]`. Mutable pixel/GL/audio/GPU buffers stay `FixedArray[Byte]` |
| **Browser DOM / CSSOM / Canvas / WebGL / WebGPU / WebAudio / Media / System** | Can (phase 2) | 16 topologically layered packages (`Geometry` -> ... -> `BrowserSystem`) from `w3c/webref` `idlparsed` JSONs, deduplicated against Phase-1 & ECMA-seeded packages |
| **npm packages** | Cannot | Not `opraying/js`. A later overlay (analogous to `JniUi`) may exist as a different module |
| **`lib.dom.d.ts` input** | Cannot | Strictly banned; browser DOM uses `w3c/webref` `idlparsed` JSONs under `metadata/idl/` |
| **Node / Bun / IndexedDB / Storage / Worker / WebSocket** | Can (phase 2) | Seed IR + skip-on-host tests. Built-in `node:*` / `bun:*` FFI loads via `process.getBuiltinModule("...")` (fallback `require(...)`) so pure ESM works without `createRequire` |
| **Phase 3 & 4 hosts** | Can | WinterTC Tag/Exception/streaming; thickened Node/browser slices; Node `sqlite`/`url`/`module`/`perf_hooks`/`diagnostics_channel`/`v8`; Bun (`globalThis.Bun` + `bun:sqlite`/`bun:ffi`/`bun:jsc`); Intl/Temporal/Error subclasses |
| **`wasm-gc` target** | Not yet | `js_core` in mizchi dual-targets wasm-gc. `opraying/js` is `supported_targets = "js"` until someone measures it |

## Type & ABI rules

| Host | MoonBit | Notes |
| --- | --- | --- |
| `string` | `String` | Zero-cost on the JS backend |
| `boolean` | `Bool` | |
| `number` (i32-shaped) | `Int` | Overloads that are truly IEEE floats use `Double` |
| `number` (float) | `Double` | |
| `bigint` | `BigInt` | |
| `int64` | `Int64` | Normalized at FFI boundary via `i64_to_js` / `num_to_i64_trunc` |
| `undefined` missing value | `T?` | After `identity_option` (especially `@JsRuntime.Any?` host returns) |
| `null` | `Nullable[T]` on fields; `identity_option` at the boundary | Never store JS `null` in `T?` |
| `null \| undefined` | `Nullish[T]` | |
| `T \| U` | later `Union2[T, U]` | Not in the runtime yet; widen to `Any` with a skip reason until then |
| `Array<T>` (FFI) | `FixedArray[T]` | `extern "js"` only. Public params/returns are `Array[T]` via `from_array` / `from_fixed_array` |
| `Uint8Array` | `Bytes` | Identity on the JS backend |
| `ArrayBuffer` (WinterTC return) | `Bytes` | JS coerces with `new Uint8Array(x)` so `Bytes::length` works. WebAssembly `Memory.buffer` / `toFixedLengthBuffer` / `toResizableBuffer` stay `@ArrayBuffer.ArrayBuffer` |
| `Promise<T>` | `@JsRuntime.Promise[T]` internally; public `async fn -> T raise JsError` via `moonbitlang/core/async/js_async` | Rejection and task cancellation map to `JsError` / `AbortSignal` |
| Opaque host object | `#external pub type T` | **Never** `pub(all) struct T {}` |
| Dictionary / init object | labelled optional args (`method(url, method?, headers?)`) | Do not emit an `Options` struct per method unless the dictionary is reused |

## Ownership, naming, errors

- **No GIL.** The JS host is single-threaded from MoonBit's point of view. There is no `linux_gil` / `objc2_gil`. Blocking belongs to `async fn` / Promises, not a mutex.
- **No `moonbit_make_external_object`.** That API is the native Perceus backend. JS handles are `#external` types + `%identity`.
- **No prebuild linker flags.** `moon.pkg` does not grow `-l` / `-framework`. ESM `#module("...")` is how generated Node/npm imports will work later.
- **Naming.** Public MoonBit APIs are `snake_case` (`json_stringify`, `set_timeout`, `object_keys`, `create_element`). Host constructor types stay PascalCase (`Request`, `URL` → type `Url` if `URL` collides, otherwise `URL`). Do **not** copy MDN camelCase onto public functions.
- **Errors.** Every constructor and every sync method / namespace / global operation `raise @JsRuntime.JsError` via `try_sync`. Getters and setters stay non-raising. Vendored IDL has no `[Throws]` strings; this is generator policy. `Option` is only for nullability. `JsError::Thrown(name~, message~, value~)` keeps the host error name and the thrown value; a cancelled MoonBit task surfaces as `AbortError`.
- **Escape hatches.** `Any::get` / `set` / `call` / `invoke` live on `JsRuntime` for the translator and for tests. Generated **typed** APIs must not be the untyped `Any` surface. App code does not write `extern "js"`.
- **Constructors.** The first IDL constructor is `T::new(...)` (API_CONSISTENCY.md D10/S1). Later overloads are `T::from_<distinguishing param>` (typed-array views `from_buffer`, `URLPattern(input?, options?)` `from_init`); an `[overload]` pin keyed `new_<suffix>` wins.
- **snake_case.** `to_snake_case` keeps acronym runs together: an upper-case letter starts a word after a lower-case letter/digit, or before a lower-case letter (`ignoreBOM` → `ignore_bom`, `baseURL` → `base_url`, `toISOString` → `to_iso_string`). Function names and every parameter label go through it; the JS property name stays in `js_prop`. When two flattened dictionaries collide, the later one is prefixed with the first word of its argument (`readable_high_water_mark`).
- **Overloads (S3).** The first overload keeps the bare name; a later one is suffixed by its first distinguishing parameter: an options dictionary → `_with_options`, otherwise its type word (`FormData.append(name, Blob)` → `append_blob`), else `_with_<param>`. Never numeric. A static operation whose name is also an instance member becomes `from_<name>` (`Response.json(data)` → `Response::from_json`). `[overload]` pins (base name → public name) win.
- **Inheritance / casts (S10).** `as_<ancestor>()` for every bound IDL ancestor; across packages too, unless the ancestor's package already (transitively) imports this one (e.g. `MessagePort` → `EventTarget` is skipped: `Event` imports `Message`). `pub(open) trait Is<Type>` for local bases. `T::cast(@JsRuntime.Any) -> T?` tests `instanceof` against the host constructor (`None` on hosts without it; not emitted for lower-case names, `Symbol`, `BigInt`).
- **Iteration (S6).** `iterable<V>`/`setlike<V>` → `iter() -> Iter[V]`, `iterable<K, V>`/`maplike<K, V>` → `iter2() -> Iter2[K, V]` (lazy over the JS iterator via `JsRuntime.iter_of`/`iter2_of`); ECMA `Map`/`Set` too. Async iterables are hand-written (`ReadableStream::next`).
- **Docs (S4).** Every generated `pub` item: `///|`, a summary naming the JS member, an optional `Since:` line, `/// Docs: <url>` last. URLs: MDN `Web/API/<Iface>/<member>` (`<member>_static` for statics and `console`), MDN JavaScript reference for ECMAScript built-ins, MDN WebAssembly JavaScript interface, `nodejs.org/api/<module>.html` for `Node*`.
- **Feature detection (S7, D9).** Packages outside the WinterTC baseline (allowlist phase 2: browser-only hosts, `Node*`, and `Bun*`) get `is_available() -> Bool` (a probe evaluated once at load: `typeof X`, `navigator.X`, `process.versions.node` + `getBuiltinModule`/`require` for `Node*`, `typeof Bun === "object"` + `getBuiltinModule` for `Bun*`) and `require_available()` as the first statement of every constructor, static, constant and free function (which therefore raise `JsError` `NotSupportedError`, `is_unavailable()`), plus `/// Since: outside the WinterTC baseline; check is_available().`. `T::cast` is not guarded. `scripts/check-feature-guards.sh` (in `ci.sh`) lints it.
- **Callbacks (S5).** IDL callback parameters stay `@JsRuntime.Any` (one public shape per member). Typed closures come from the hand-written habit helpers `EventTarget::on(type, (Event) -> Unit) -> Subscription` and `EventEmitter::on_event(name, (Array[Any]) -> Unit) -> Subscription`.

## Caching & determinism

- Output lives in `generated/<Pkg>/` (gitignored) with a symlink `<Pkg>/<stem>.generated.mbt`.
- Emit stamps under `_cache/emit-stamps/`, schema id in the stamp file (`EMIT_SCHEMA`, bump on emitter changes), inputs = metadata + `allowlist.mbt` + `<Pkg>/translation-config.toml` + `<Pkg>/typed.mbt`; `--force` ignores them.
- Sorted declarations, stable package order from `phase1_packages()`.
- `<Pkg>/README.md` is always generated (`--readmes`). Never hand-edit.

## Out of scope (do not "just add")

- React, Hono, Zod, or any npm library (`mizchi/npm_typed` is not a reference for this module).
- `lib.dom.d.ts` as an input.
- Embedding a JS engine in `--target native`.
- Per-runtime modules (`js_browser` / `js_node` as separate moon modules). This is **one** module `opraying/js`; consumers import the packages they need.
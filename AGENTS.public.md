# opraying/js — Consumer Guide

MoonBit bindings for the JavaScript host (`js` target) covering ECMAScript, WinterTC / Web APIs, Browser DOM/Canvas/WebGPU, Node.js, and Bun.

## Architecture

`JsRuntime` sits at the base, providing the `#external` `Any` type, `Nullable`/`Nullish` wrappers, `Promise[T]` suspension over `moonbitlang/core/async`, `JsError`, `Subscription`, `AsyncScope`, and typed-array/bytes conversions. Over 100 PascalCase host packages sit above `JsRuntime`, exposing `#external` JS handles with `snake_case` MoonBit methods and typed overlays where needed.

## Packages

- **Runtime**: `opraying/js/JsRuntime` (`Any`, `Nullable`, `Nullish`, `Promise`, `JsError`, `Subscription`, `JsValue`, `AsyncScope`, `AsyncQueue`).
- **ECMAScript & WinterTC**: `Array`, `ArrayBuffer`, `BigInt`, `Collection`, `Date`, `Error`, `Intl`, `Iterator`, `Json`, `Object`, `RegExp`, `Temporal`, `Abort`, `Blob`, `Console`, `Crypto`, `Encoding`, `Event`, `Fetch`, `Streams`, `Url`, `WebAssembly`, `WebSocket`, `WebTransport`.
- **Browser**: `Animation`, `Canvas`, `Css`, `Dom`, `Geometry`, `Html`, `IndexedDB`, `Media`, `Navigator`, `Observer`, `Storage`, `Svg`, `UiEvent`, `WebAudio`, `WebGL`, `WebGPU`, `Window`, `Worker`.
- **Node.js & Bun**: `NodeFs`, `NodeFsPromises`, `NodeHttp`, `NodeHttp2`, `NodeCrypto`, `NodeChildProcess`, `NodePath`, `NodeProcess`, `NodeStream`, `NodeSqlite`, `Bun`, `BunSqlite` (plus full `Node*` / `Bun*` suite).

## Common Usage Patterns

```moonbit
// Bridging async JS Promises and Fetch into MoonBit async fn
async fn load_greeting(url : String) -> String raise @JsRuntime.JsError {
  let resp = @Fetch.fetch(url)
  resp.text()
}

// Handling Nullable / Nullish JS properties and event subscriptions
fn inspect_prop(obj : @JsRuntime.Any, el : @Dom.Element) -> @JsRuntime.Subscription {
  let maybe : String? = @JsRuntime.identity_option(obj.get("title"))
  ignore(maybe)
  el.on("click", fn(_ev) { println("clicked") })
}
```

## Consumer Invariants & Pitfalls

- **`js` target only**: Every package requires `--target js`. Native JS engine embedding is out of scope, and npm libraries are not bound here.
- **JS `null` / `undefined` vs `T?`**: Never assume a raw JS `null` or `undefined` converts automatically to MoonBit `T?`. Use `Nullable::to_option()`, `Nullish::to_option()`, or `@JsRuntime.identity_option(...)` when reading JS properties.
- **Cancel `Subscription`s**: Helpers like `el.on(...)` return a `@JsRuntime.Subscription`; call `.cancel()` (or `Subscription::combine`) on teardown so DOM or EventEmitter listeners are removed.
- **Check host availability**: Browser-only (`Dom`, `Window`, `WebGPU`) and runtime-specific (`Node*`, `Bun*`) APIs assume the matching JS host; guard cross-runtime code with availability checks such as `@Dom.is_available()`.
- **Experimental async opt-in**: `JsRuntime`'s `Promise::wait()` and `AsyncScope` use `moonbitlang/core/async`; packages that import `moonbitlang/core/async` directly must allow it in `moon.pkg`.

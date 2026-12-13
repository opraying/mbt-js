# opraying/js

JavaScript host bindings for MoonBit (`js` target). MoonBit compiles to JavaScript, and these packages call the APIs already present on `globalThis` across browsers, Node.js, Deno, and Bun (ECMAScript, WinterTC / ECMA-429, Web IDL, Node, and Bun). This module does not embed a JS engine natively and does not bind npm libraries.

## Packages

| Group | Packages |
| --- | --- |
| Runtime | `JsRuntime` (`Any`, `Nullable`, `Nullish`, `Promise`, `JsError`, `Subscription`, `AsyncScope`, `AsyncQueue`, `JsValue`, `from_entries`, `json_stringify`, `try_sync`) |
| ECMAScript Built-ins | `Array`, `ArrayBuffer`, `Atomics`, `BigInt`, `Collection`, `Date`, `Disposable`, `Error`, `Function`, `Intl`, `Iterator`, `Json`, `Math`, `Object`, `Proxy`, `Reflect`, `RegExp`, `Symbol`, `Temporal`, `Weak` |
| WinterTC & Web Baseline | `Abort`, `Blob`, `BroadcastChannel`, `CacheStorage`, `Console`, `Crypto`, `DomException`, `Encoding`, `Event`, `EventSource`, `Fetch`, `LockManager`, `Message`, `Performance`, `PerformanceObserver`, `Streams`, `Url`, `WebAssembly`, `WebSocket`, `WebTransport` |
| Browser DOM, Canvas & Media | `Animation`, `BrowserSystem`, `Canvas`, `CookieStore`, `Css`, `Dom`, `Gamepad`, `Geometry`, `Html`, `IndexedDB`, `Media`, `Navigator`, `Observer`, `Permissions`, `ServiceWorker`, `SharedWorker`, `Storage`, `StorageManager`, `Svg`, `UiEvent`, `WebAudio`, `WebGL`, `WebGPU`, `Window`, `Worker` |
| Node.js & Bun | `NodeAssert`, `NodeAsyncHooks`, `NodeBuffer`, `NodeChildProcess`, `NodeCluster`, `NodeCrypto`, `NodeDgram`, `NodeDiagnosticsChannel`, `NodeDns`, `NodeEvents`, `NodeFs`, `NodeFsPromises`, `NodeHttp`, `NodeHttp2`, `NodeHttps`, `NodeModule`, `NodeNet`, `NodeOs`, `NodePath`, `NodePerfHooks`, `NodeProcess`, `NodeReadline`, `NodeSqlite`, `NodeStream`, `NodeStreamPromises`, `NodeStringDecoder`, `NodeTimers`, `NodeTls`, `NodeTty`, `NodeUrl`, `NodeUtil`, `NodeV8`, `NodeVm`, `NodeWorkerThreads`, `NodeZlib`, `Bun`, `BunFfi`, `BunJsc`, `BunSqlite` |

## Usage

Add `"opraying/js"` to your `moon.mod`, set `supported_targets = "js"` in `moon.pkg`, and import `opraying/js/JsRuntime` plus any host packages you need:

```moonbit
async fn main {
  let obj = @JsRuntime.from_entries([
    ("platform", @JsRuntime.any("js")),
    ("runtime", @JsRuntime.any("host")),
  ])
  let json = @JsRuntime.json_stringify(obj) catch { e => abort("json: \{e}") }
  println("json=\{json}")

  let v : Int32 = @JsRuntime.Promise::resolve(7).wait() catch { _ => panic() }
  let body = @Fetch.fetch("data:text/plain,hello").text() catch {
    _ => abort("fetch")
  }
  println("promise=\{v} fetch=\{body}")
}
```

## Runtime Notes

- **Target `js` only**: Compile and run with `--target js`. Host packages resolve APIs dynamically on `globalThis` (check host availability helpers such as `@Dom.is_available()` when writing portable browser/server code).
- **JS nullability**: MoonBit `T?` does not map directly to JS `null` or `undefined` in raw JS values; bindings distinguish `Nullable[T]` (`null`) and `Nullish[T]` (`null | undefined`) with `.to_option()`.
- **Async & errors**: `Promise::wait()` and `fetch(...)` run inside MoonBit `async fn` and raise `@JsRuntime.JsError` on thrown or rejected JS errors.

## Changelog & License

See [`CHANGELOG.md`](CHANGELOG.md) for release notes. Licensed under Apache-2.0 (see [`LICENSE`](LICENSE)).

///|
/// Closed host-API surface for `JsTools`. The translator may only emit
/// names that appear here (plus ECMA-262 builtins in `ecma_builtins`).
/// Phase 1 is ECMA-262 + ECMA-429 / WinterTC Minimum Common Web API (2025).
/// Phase 2 is host-specific and still non-DOM. DOM, canvas, and npm stay out.

///|
/// One allowlisted host interface or global.
pub(all) struct HostApi {
  spec : String
  name : String
  pkg : String
  phase : Int
}

///|
pub fn spec(api : HostApi) -> String {
  api.spec
}

///|
pub fn name(api : HostApi) -> String {
  api.name
}

///|
pub fn pkg(api : HostApi) -> String {
  api.pkg
}

///|
pub fn phase(api : HostApi) -> Int {
  api.phase
}

///|
fn api(spec : String, name : String, pkg : String, phase : Int) -> HostApi {
  { spec, name, pkg, phase }
}

///|
/// ECMA-262 built-in objects. Metadata: TypeScript `lib.es*.d.ts` (never
/// `lib.dom.d.ts`). One PascalCase package per constructor / namespace.
pub fn ecma_builtins() -> Array[HostApi] {
  [
    api("ecma262", "Object", "Object", 1),
    api("ecma262", "Function", "Function", 1),
    api("ecma262", "Symbol", "Symbol", 1),
    api("ecma262", "Error", "Error", 1),
    api("ecma262", "Array", "Array", 1),
    api("ecma262", "ArrayBuffer", "ArrayBuffer", 1),
    api("ecma262", "DataView", "ArrayBuffer", 1),
    api("ecma262", "SharedArrayBuffer", "ArrayBuffer", 1),
    api("ecma262", "Int32Array", "ArrayBuffer", 1),
    api("ecma262", "Int8Array", "ArrayBuffer", 1),
    api("ecma262", "Uint8ClampedArray", "ArrayBuffer", 1),
    api("ecma262", "Int16Array", "ArrayBuffer", 1),
    api("ecma262", "Uint16Array", "ArrayBuffer", 1),
    api("ecma262", "Uint32Array", "ArrayBuffer", 1),
    api("ecma262", "Float32Array", "ArrayBuffer", 1),
    api("ecma262", "Float64Array", "ArrayBuffer", 1),
    api("ecma262", "BigInt64Array", "ArrayBuffer", 1),
    api("ecma262", "BigUint64Array", "ArrayBuffer", 1),
    api("ecma262", "Atomics", "Atomics", 1),
    api("ecma262", "JSON", "Json", 1),
    api("ecma262", "Math", "Math", 1),
    api("ecma262", "Date", "Date", 1),
    api("ecma262", "RegExp", "RegExp", 1),
    api("ecma262", "Map", "Collection", 1),
    api("ecma262", "Set", "Collection", 1),
    api("ecma262", "WeakMap", "Weak", 1),
    api("ecma262", "WeakSet", "Weak", 1),
    api("ecma262", "WeakRef", "Weak", 1),
    api("ecma262", "FinalizationRegistry", "Weak", 1),
    api("ecma262", "Promise", "JsRuntime", 1),
    api("ecma262", "Proxy", "Proxy", 1),
    api("ecma262", "Reflect", "Reflect", 1),
    api("ecma262", "BigInt", "BigInt", 1),
    api("ecma262", "Iterator", "Iterator", 1),
    api("ecma262", "DisposableStack", "Disposable", 1),
    api("ecma262", "AsyncDisposableStack", "Disposable", 1),
    api("ecma262", "Intl", "Intl", 1),
    api("ecma262", "DateTimeFormat", "Intl", 1),
    api("ecma262", "NumberFormat", "Intl", 1),
    api("ecma262", "Collator", "Intl", 1),
    api("ecma262", "PluralRules", "Intl", 1),
    api("ecma262", "RelativeTimeFormat", "Intl", 1),
    api("ecma262", "ListFormat", "Intl", 1),
    api("ecma262", "DisplayNames", "Intl", 1),
    api("ecma262", "Segmenter", "Intl", 1),
    api("ecma262", "Locale", "Intl", 1),
    api("ecma262", "DurationFormat", "Intl", 1),
    api("ecma262", "Temporal", "Temporal", 1),
    api("ecma262", "Now", "Temporal", 1),
    api("ecma262", "Instant", "Temporal", 1),
    api("ecma262", "PlainDate", "Temporal", 1),
    api("ecma262", "Duration", "Temporal", 1),
    api("ecma262", "PlainDateTime", "Temporal", 1),
    api("ecma262", "PlainTime", "Temporal", 1),
    api("ecma262", "ZonedDateTime", "Temporal", 1),
    api("ecma262", "PlainYearMonth", "Temporal", 1),
    api("ecma262", "PlainMonthDay", "Temporal", 1),
    api("ecma262", "TypeError", "Error", 1),
    api("ecma262", "RangeError", "Error", 1),
    api("ecma262", "SyntaxError", "Error", 1),
    api("ecma262", "URIError", "Error", 1),
    api("ecma262", "AggregateError", "Error", 1),
  ]
}

///|
/// ECMA-429 / WinterTC Minimum Common Web API interfaces (2025 snapshot).
/// Source of truth: https://min-common-api.proposal.wintertc.org/
/// Metadata: WHATWG/W3C Web IDL via `webref/idl`, filtered by this table.
pub fn wintercg_interfaces() -> Array[HostApi] {
  [
    api("dom", "AbortController", "Abort", 1),
    api("dom", "AbortSignal", "Abort", 1),
    api("dom", "Event", "Event", 1),
    api("dom", "EventTarget", "Event", 1),
    api("html", "CustomEvent", "Event", 1),
    api("html", "ErrorEvent", "Event", 1),
    api("html", "MessageChannel", "Message", 1),
    api("html", "MessageEvent", "Event", 1),
    api("html", "MessagePort", "Message", 1),
    api("html", "PromiseRejectionEvent", "Event", 1),
    api("webidl", "DOMException", "DomException", 1),
    api("fetch", "Headers", "Fetch", 1),
    api("fetch", "Request", "Fetch", 1),
    api("fetch", "Response", "Fetch", 1),
    api("xhr", "FormData", "Fetch", 1),
    api("fileapi", "Blob", "Blob", 1),
    api("fileapi", "File", "Blob", 1),
    api("compression", "CompressionStream", "Streams", 1),
    api("compression", "DecompressionStream", "Streams", 1),
    api("streams", "ByteLengthQueuingStrategy", "Streams", 1),
    api("streams", "CountQueuingStrategy", "Streams", 1),
    api("streams", "ReadableByteStreamController", "Streams", 1),
    api("streams", "ReadableStream", "Streams", 1),
    api("streams", "ReadableStreamBYOBReader", "Streams", 1),
    api("streams", "ReadableStreamBYOBRequest", "Streams", 1),
    api("streams", "ReadableStreamDefaultController", "Streams", 1),
    api("streams", "ReadableStreamDefaultReader", "Streams", 1),
    api("streams", "TransformStream", "Streams", 1),
    api("streams", "TransformStreamDefaultController", "Streams", 1),
    api("streams", "WritableStream", "Streams", 1),
    api("streams", "WritableStreamDefaultController", "Streams", 1),
    api("streams", "WritableStreamDefaultWriter", "Streams", 1),
    api("encoding", "TextDecoder", "Encoding", 1),
    api("encoding", "TextDecoderStream", "Encoding", 1),
    api("encoding", "TextEncoder", "Encoding", 1),
    api("encoding", "TextEncoderStream", "Encoding", 1),
    api("url", "URL", "Url", 1),
    api("url", "URLSearchParams", "Url", 1),
    api("urlpattern", "URLPattern", "Url", 1),
    api("wasm", "Module", "WebAssembly", 1),
    api("wasm", "Instance", "WebAssembly", 1),
    api("wasm", "Memory", "WebAssembly", 1),
    api("wasm", "Table", "WebAssembly", 1),
    api("wasm", "Global", "WebAssembly", 1),
    api("wasm", "Tag", "WebAssembly", 1),
    api("wasm", "Exception", "WebAssembly", 1),
    api("wasm", "CompileError", "WebAssembly", 1),
    api("wasm", "LinkError", "WebAssembly", 1),
    api("wasm", "RuntimeError", "WebAssembly", 1),
    api("webcrypto", "Crypto", "Crypto", 1),
    api("webcrypto", "CryptoKey", "Crypto", 1),
    api("webcrypto", "SubtleCrypto", "Crypto", 1),
    api("hr-time", "Performance", "Performance", 1),
  ]
}

///|
/// ECMA-429 globals. Timers / atob / structuredClone live on `JsRuntime`
/// today; a generated `Global` package will re-export them.
pub fn wintercg_globals() -> Array[HostApi] {
  [
    api("ecmascript", "globalThis", "JsRuntime", 1),
    api("html", "atob", "JsRuntime", 1),
    api("html", "btoa", "JsRuntime", 1),
    api("html", "clearTimeout", "JsRuntime", 1),
    api("html", "clearInterval", "JsRuntime", 1),
    api("html", "queueMicrotask", "JsRuntime", 1),
    api("html", "reportError", "JsRuntime", 1),
    api("html", "setTimeout", "JsRuntime", 1),
    api("html", "setInterval", "JsRuntime", 1),
    api("html", "structuredClone", "JsRuntime", 1),
    api("fetch", "fetch", "Fetch", 1),
    api("console", "console", "Console", 1),
    api("webcrypto", "crypto", "Crypto", 1),
    api("hr-time", "performance", "Performance", 1),
    api("wasm", "WebAssembly", "WebAssembly", 1),
  ]
}

///|
/// Phase 2: browser-only, still not the document tree.
pub fn browser_non_dom() -> Array[HostApi] {
  [
    api("indexeddb", "indexedDB", "IndexedDB", 2),
    api("webstorage", "localStorage", "Storage", 2),
    api("websockets", "WebSocket", "WebSocket", 2),
    api("html", "Worker", "Worker", 2),
    api("html", "ServiceWorker", "ServiceWorker", 2),
    api("html", "navigator", "Navigator", 2),
    api("html", "BroadcastChannel", "BroadcastChannel", 2),
    api("html", "EventSource", "EventSource", 2),
    api("cachestorage", "caches", "CacheStorage", 2),
    api("hr-time", "PerformanceObserver", "PerformanceObserver", 2),
    api("fs", "StorageManager", "StorageManager", 2),
    api("web-locks", "LockManager", "LockManager", 2),
    api("webstorage", "sessionStorage", "Storage", 2),
    api("indexeddb", "IDBDatabase", "IndexedDB", 2),
    api("indexeddb", "IDBTransaction", "IndexedDB", 2),
    api("indexeddb", "IDBObjectStore", "IndexedDB", 2),
    api("indexeddb", "IDBRequest", "IndexedDB", 2),
    api("cachestorage", "Cache", "CacheStorage", 2),
    api("fs", "FileSystemDirectoryHandle", "StorageManager", 2),
    api("fs", "FileSystemFileHandle", "StorageManager", 2),
    api("fs", "FileSystemWritableFileStream", "StorageManager", 2),
    api("web-locks", "Lock", "LockManager", 2),
    api("html", "ServiceWorkerContainer", "ServiceWorker", 2),
    api("html", "ServiceWorkerRegistration", "ServiceWorker", 2),
    api("indexeddb", "IDBIndex", "IndexedDB", 2),
    api("indexeddb", "IDBCursor", "IndexedDB", 2),
    api("indexeddb", "IDBKeyRange", "IndexedDB", 2),
    api("indexeddb", "IDBOpenDBRequest", "IndexedDB", 2),
    api("fs", "FileSystemSyncAccessHandle", "StorageManager", 2),
    api("html", "SharedWorker", "SharedWorker", 2),
    api("cookie-store", "cookieStore", "CookieStore", 2),
    api("permissions", "Permissions", "Permissions", 2),
    api("permissions", "PermissionStatus", "Permissions", 2),
    api("webtransport", "WebTransport", "WebTransport", 2),
  ]
}

///|
/// Phase 2: Node.js host. Metadata: `@types/node`.
pub fn node_apis() -> Array[HostApi] {
  [
    api("node", "fs", "NodeFs", 2),
    api("node", "path", "NodePath", 2),
    api("node", "process", "NodeProcess", 2),
    api("node", "Readable", "NodeStream", 2),
    api("node", "PassThrough", "NodeStream", 2),
    api("node", "Transform", "NodeStream", 2),
    api("node", "Duplex", "NodeStream", 2),
    api("node", "child_process", "NodeChildProcess", 2),
    api("node", "http", "NodeHttp", 2),
    api("node", "https", "NodeHttps", 2),
    api("node", "net", "NodeNet", 2),
    api("node", "os", "NodeOs", 2),
    api("node", "Buffer", "NodeBuffer", 2),
    api("node", "EventEmitter", "NodeEvents", 2),
    api("node", "events", "NodeEvents", 2),
    api("node", "Writable", "NodeStream", 2),
    api("node", "Server", "NodeHttp", 2),
    api("node", "IncomingMessage", "NodeHttp", 2),
    api("node", "ServerResponse", "NodeHttp", 2),
    api("node", "Socket", "NodeNet", 2),
    api("node", "Hash", "NodeCrypto", 2),
    api("node", "Cipheriv", "NodeCrypto", 2),
    api("node", "Decipheriv", "NodeCrypto", 2),
    api("node", "nodeCrypto", "NodeCrypto", 2),
    api("node", "zlib", "NodeZlib", 2),
    api("node", "dns", "NodeDns", 2),
    api("node", "tls", "NodeTls", 2),
    api("node", "ThreadWorker", "NodeWorkerThreads", 2),
    api("node", "worker_threads", "NodeWorkerThreads", 2),
    api("node", "readline", "NodeReadline", 2),
    api("node", "timers", "NodeTimers", 2),
    api("node", "util", "NodeUtil", 2),
    api("node", "AsyncLocalStorage", "NodeAsyncHooks", 2),
    api("node", "fsPromises", "NodeFsPromises", 2),
    api("node", "assert", "NodeAssert", 2),
    api("node", "streamPromises", "NodeStreamPromises", 2),
    api("node", "StringDecoder", "NodeStringDecoder", 2),
    api("node", "cluster", "NodeCluster", 2),
    api("node", "ClusterWorker", "NodeCluster", 2),
    api("node", "vm", "NodeVm", 2),
    api("node", "Script", "NodeVm", 2),
    api("node", "http2", "NodeHttp2", 2),
    api("node", "Http2Server", "NodeHttp2", 2),
    api("node", "Http2Session", "NodeHttp2", 2),
    api("node", "Http2Stream", "NodeHttp2", 2),
    api("node", "dgram", "NodeDgram", 2),
    api("node", "DgramSocket", "NodeDgram", 2),
    api("node", "tty", "NodeTty", 2),
    api("node", "WriteStream", "NodeTty", 2),
    api("node", "ReadStream", "NodeTty", 2),
    api("node", "ChildProcess", "NodeChildProcess", 2),
    api("node", "NetServer", "NodeNet", 2),
    api("node", "FSWatcher", "NodeFs", 2),
    api("node", "Stats", "NodeFs", 2),
    api("node", "Dirent", "NodeFs", 2),
    api("node", "ReadlineInterface", "NodeReadline", 2),
  ]
}

///|
/// Names the translator must never emit. Document tree, graphics-on-canvas,
/// and npm packages are out of scope for this module.
pub fn forbidden() -> Array[String] {
  [
    "Document", "Element", "Node", "HTMLElement", "SVGElement", "Window",
    "HTMLCollection", "NodeList", "CSSStyleDeclaration", "DOMTokenList",
    "CanvasRenderingContext2D", "WebGLRenderingContext", "GPUCanvasContext",
    "History", "Location", "MutationObserver", "IntersectionObserver",
    "ResizeObserver", "FileReader", "HTMLFormElement",
  ]
}

///|
pub fn phase1() -> Array[HostApi] {
  let out : Array[HostApi] = []
  fn add(xs : Array[HostApi]) -> Unit {
    for x in xs {
      if phase(x) == 1 {
        out.push(x)
      }
    }
  }
  add(ecma_builtins())
  add(wintercg_interfaces())
  add(wintercg_globals())
  out
}

///|
pub fn is_forbidden(n : String) -> Bool {
  for x in forbidden() {
    if x == n {
      return true
    }
  }
  false
}

///|
pub fn phase1_packages() -> Array[String] {
  let out : Array[String] = []
  for api in phase1() {
    let p = pkg(api)
    if p == "JsRuntime" {
      continue
    }
    let mut seen = false
    for x in out {
      if x == p {
        seen = true
      }
    }
    if !seen {
      out.push(p)
    }
  }
  out
}

///|
pub fn phase2_packages() -> Array[String] {
  let out : Array[String] = []
  fn add(xs : Array[HostApi]) -> Unit {
    for x in xs {
      let p = pkg(x)
      let mut seen = false
      for y in out {
        if y == p {
          seen = true
        }
      }
      if !seen {
        out.push(p)
      }
    }
  }
  add(browser_non_dom())
  add(node_apis())
  out
}

///|
pub fn all_host_apis() -> Array[HostApi] {
  let out : Array[HostApi] = []
  for x in phase1() {
    out.push(x)
  }
  for x in browser_non_dom() {
    out.push(x)
  }
  for x in node_apis() {
    out.push(x)
  }
  out
}

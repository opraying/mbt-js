///|
/// Closed host-API surface for `JsTools`. The translator may only emit
/// names that appear here (plus ECMA-262 builtins in `ecma_builtins`).
/// Phase 1 is ECMA-262 + ECMA-429 / WinterTC Minimum Common Web API (2025).
/// Phase 2 is host-specific: browser non-DOM, Node.js, and 16 browser DOM/Web APIs.
/// npm packages and `lib.dom.d.ts` remain out of scope.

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
    api("hr-time", "PerformanceEntry", "PerformanceObserver", 2),
    api("hr-time", "PerformanceObserverEntryList", "PerformanceObserver", 2),
    api("fs", "FileSystemHandle", "StorageManager", 2),
    api("webstorage", "Storage", "Storage", 2),
    api("html", "Navigator", "Navigator", 2),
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
    api("node", "nodeSqlite", "NodeSqlite", 2),
    api("node", "DatabaseSync", "NodeSqlite", 2),
    api("node", "StatementSync", "NodeSqlite", 2),
    api("node", "nodeUrl", "NodeUrl", 2),
    api("node", "nodeModule", "NodeModule", 2),
    api("node", "SourceMap", "NodeModule", 2),
    api("node", "perf_hooks", "NodePerfHooks", 2),
    api("node", "IntervalHistogram", "NodePerfHooks", 2),
    api("node", "diagnostics_channel", "NodeDiagnosticsChannel", 2),
    api("node", "DiagnosticsChannel", "NodeDiagnosticsChannel", 2),
    api("node", "TracingChannel", "NodeDiagnosticsChannel", 2),
    api("node", "v8", "NodeV8", 2),
  ]
}

///|
/// Phase 2: Bun host globals (`globalThis.Bun`) and `bun:*` built-in modules.
pub fn bun_apis() -> Array[HostApi] {
  [
    api("bun", "Bun", "Bun", 2),
    api("bun", "BunHash", "Bun", 2),
    api("bun", "BunCsrf", "Bun", 2),
    api("bun", "password", "Bun", 2),
    api("bun", "semver", "Bun", 2),
    api("bun", "TOML", "Bun", 2),
    api("bun", "JSON5", "Bun", 2),
    api("bun", "JSONC", "Bun", 2),
    api("bun", "YAML", "Bun", 2),
    api("bun", "bunDns", "Bun", 2),
    api("bun", "BunFile", "Bun", 2),
    api("bun", "FileSink", "Bun", 2),
    api("bun", "BunServer", "Bun", 2),
    api("bun", "ServerWebSocket", "Bun", 2),
    api("bun", "Subprocess", "Bun", 2),
    api("bun", "SyncSubprocess", "Bun", 2),
    api("bun", "Glob", "Bun", 2),
    api("bun", "Transpiler", "Bun", 2),
    api("bun", "CryptoHasher", "Bun", 2),
    api("bun", "ArrayBufferSink", "Bun", 2),
    api("bun", "Cookie", "Bun", 2),
    api("bun", "CookieMap", "Bun", 2),
    api("bun", "FileSystemRouter", "Bun", 2),
    api("bun", "Archive", "Bun", 2),
    api("bun", "Database", "BunSqlite", 2),
    api("bun", "Statement", "BunSqlite", 2),
    api("bun", "bunFfi", "BunFfi", 2),
    api("bun", "FfiRead", "BunFfi", 2),
    api("bun", "CString", "BunFfi", 2),
    api("bun", "bunJsc", "BunJsc", 2),
  ]
}

///|
/// Ordered browser DOM/Web API package layers (low -> high).
/// Existing Phase-1 and ECMA-seeded Phase-2 packages have rank 0 (strictly
/// below `Geometry`, rank 1) so they never import browser DOM packages.
pub fn browser_dom_packages() -> Array[String] {
  [
    "Geometry",
    "Dom",
    "Css",
    "UiEvent",
    "Animation",
    "Observer",
    "Svg",
    "Html",
    "Canvas",
    "Window",
    "WebGL",
    "WebGPU",
    "Media",
    "WebAudio",
    "Gamepad",
    "BrowserSystem",
  ]
}

///|
pub fn pkg_rank(pkg : String) -> Int {
  let pkgs = browser_dom_packages()
  for i, p in pkgs {
    if p == pkg {
      return i + 1
    }
  }
  0
}

///|
/// All w3c/webref idlparsed spec names used by the 16 browser DOM packages.
pub fn all_browser_idl_specs() -> Array[String] {
  [
    "geometry-1",
    "dom",
    "html",
    "cssom-1",
    "cssom-view-1",
    "css-font-loading-3",
    "css-conditional-3",
    "css-animations-1",
    "css-transitions-1",
    "uievents",
    "pointerevents4",
    "touch-events",
    "input-events-2",
    "clipboard-apis",
    "selection-api",
    "web-animations-1",
    "web-animations-2",
    "resize-observer-1",
    "intersection-observer",
    "performance-timeline",
    "hr-time-3",
    "SVG2",
    "svg-animations",
    "svg-paths",
    "webgl1",
    "webgl2",
    "webgpu",
    "webaudio-1.1",
    "mediacapture-streams",
    "mediastream-recording",
    "media-source-2",
    "webrtc",
    "gamepad",
    "permissions",
    "notifications",
    "screen-wake-lock",
    "fs",
    "file-system-access",
    "geolocation",
    "FileAPI",
    "fullscreen",
    "eyedropper-api",
    "fetch",
    "url",
    "streams",
    "webidl",
    "xhr",
    "encoding",
    "requestidlecallback",
    "wai-aria-1.3",
  ]
}

///|
/// Phase 2: 16 topologically layered browser DOM/CSSOM/UI/Canvas/GPU/Media/System
/// packages, deduplicated against existing `opraying/js` packages.
pub fn browser_dom_apis() -> Array[HostApi] {
  [
    // 1. Geometry
    api("geometry-1", "DOMPointReadOnly", "Geometry", 2),
    api("geometry-1", "DOMPoint", "Geometry", 2),
    api("geometry-1", "DOMRectReadOnly", "Geometry", 2),
    api("geometry-1", "DOMRect", "Geometry", 2),
    api("geometry-1", "DOMMatrixReadOnly", "Geometry", 2),
    api("geometry-1", "DOMMatrix", "Geometry", 2),
    api("geometry-1", "DOMQuad", "Geometry", 2),
    api("geometry-1", "DOMRectList", "Geometry", 2),

    // 2. Dom (EventTarget/Event/CustomEvent stay in Event; Abort* in Abort; Blob/File in Blob)
    api("dom", "Node", "Dom", 2),
    api("dom", "CharacterData", "Dom", 2),
    api("dom", "Text", "Dom", 2),
    api("dom", "Comment", "Dom", 2),
    api("dom", "ProcessingInstruction", "Dom", 2),
    api("dom", "DocumentType", "Dom", 2),
    api("dom", "DocumentFragment", "Dom", 2),
    api("dom", "ShadowRoot", "Dom", 2),
    api("dom", "Element", "Dom", 2),
    api("dom", "Attr", "Dom", 2),
    api("dom", "NamedNodeMap", "Dom", 2),
    api("dom", "DOMTokenList", "Dom", 2),
    api("dom", "HTMLCollection", "Dom", 2),
    api("dom", "NodeList", "Dom", 2),
    api("dom", "Document", "Dom", 2),
    api("dom", "AbstractRange", "Dom", 2),
    api("dom", "NodeRange", "Dom", 2),
    api("dom", "StaticRange", "Dom", 2),
    api("dom", "Range", "Dom", 2),
    api("selection-api", "Selection", "Dom", 2),
    api("dom", "MutationObserver", "Dom", 2),
    api("dom", "MutationRecord", "Dom", 2),
    api("dom", "TreeWalker", "Dom", 2),
    api("dom", "NodeIterator", "Dom", 2),
    api("dom", "NodeFilter", "Dom", 2),
    api("html", "DOMParser", "Dom", 2),
    api("html", "DOMStringList", "Dom", 2),
    api("FileAPI", "FileList", "Dom", 2),

    // 3. Css
    api("cssom-1", "CSS", "Css", 2),
    api("cssom-1", "CSSStyleDeclaration", "Css", 2),
    api("cssom-1", "StyleSheet", "Css", 2),
    api("cssom-1", "CSSStyleSheet", "Css", 2),
    api("cssom-1", "StyleSheetList", "Css", 2),
    api("cssom-1", "CSSRule", "Css", 2),
    api("cssom-1", "CSSRuleList", "Css", 2),
    api("cssom-1", "CSSStyleRule", "Css", 2),
    api("cssom-1", "MediaList", "Css", 2),
    api("css-conditional-3", "CSSMediaRule", "Css", 2),
    api("css-animations-1", "CSSKeyframesRule", "Css", 2),
    api("css-animations-1", "CSSKeyframeRule", "Css", 2),
    api("cssom-view-1", "MediaQueryList", "Css", 2),
    api("cssom-view-1", "MediaQueryListEvent", "Css", 2),
    api("css-font-loading-3", "FontFace", "Css", 2),
    api("css-font-loading-3", "FontFaceSet", "Css", 2),
    api("css-font-loading-3", "FontFaceSetLoadEvent", "Css", 2),

    // 4. UiEvent
    api("uievents", "UIEvent", "UiEvent", 2),
    api("uievents", "MouseEvent", "UiEvent", 2),
    api("pointerevents4", "PointerEvent", "UiEvent", 2),
    api("uievents", "KeyboardEvent", "UiEvent", 2),
    api("uievents", "WheelEvent", "UiEvent", 2),
    api("uievents", "InputEvent", "UiEvent", 2),
    api("uievents", "FocusEvent", "UiEvent", 2),
    api("uievents", "CompositionEvent", "UiEvent", 2),
    api("touch-events", "TouchEvent", "UiEvent", 2),
    api("touch-events", "Touch", "UiEvent", 2),
    api("touch-events", "TouchList", "UiEvent", 2),
    api("clipboard-apis", "ClipboardEvent", "UiEvent", 2),
    api("html", "DragEvent", "UiEvent", 2),
    api("html", "DataTransfer", "UiEvent", 2),
    api("html", "DataTransferItem", "UiEvent", 2),
    api("html", "DataTransferItemList", "UiEvent", 2),
    api("html", "SubmitEvent", "UiEvent", 2),

    // 5. Animation
    api("web-animations-1", "AnimationTimeline", "Animation", 2),
    api("web-animations-1", "DocumentTimeline", "Animation", 2),
    api("web-animations-1", "AnimationEffect", "Animation", 2),
    api("web-animations-1", "KeyframeEffect", "Animation", 2),
    api("web-animations-1", "Animation", "Animation", 2),
    api("web-animations-2", "AnimationPlaybackEvent", "Animation", 2),

    // 6. Observer (PerformanceObserver/Entry/EntryList stay in PerformanceObserver)
    api("resize-observer-1", "ResizeObserver", "Observer", 2),
    api("resize-observer-1", "ResizeObserverEntry", "Observer", 2),
    api("resize-observer-1", "ResizeObserverSize", "Observer", 2),
    api("intersection-observer", "IntersectionObserver", "Observer", 2),
    api("intersection-observer", "IntersectionObserverEntry", "Observer", 2),

    // 7. Svg
    api("SVG2", "SVGElement", "Svg", 2),
    api("SVG2", "SVGGraphicsElement", "Svg", 2),
    api("SVG2", "SVGGeometryElement", "Svg", 2),
    api("SVG2", "SVGSVGElement", "Svg", 2),
    api("svg-paths", "SVGPathElement", "Svg", 2),
    api("SVG2", "SVGRectElement", "Svg", 2),
    api("SVG2", "SVGCircleElement", "Svg", 2),
    api("SVG2", "SVGGElement", "Svg", 2),
    api("SVG2", "SVGLength", "Svg", 2),
    api("SVG2", "SVGAnimatedLength", "Svg", 2),
    api("SVG2", "SVGAnimatedRect", "Svg", 2),
    api("SVG2", "SVGNumber", "Svg", 2),
    api("SVG2", "SVGAnimatedNumber", "Svg", 2),
    api("SVG2", "SVGAnimatedString", "Svg", 2),
    api("SVG2", "SVGAngle", "Svg", 2),

    // 8. Html (FormData stays in Fetch)
    api("html", "HTMLElement", "Html", 2),
    api("html", "HTMLDivElement", "Html", 2),
    api("html", "HTMLSpanElement", "Html", 2),
    api("html", "HTMLParagraphElement", "Html", 2),
    api("html", "HTMLHeadingElement", "Html", 2),
    api("html", "HTMLLIElement", "Html", 2),
    api("html", "HTMLUListElement", "Html", 2),
    api("html", "HTMLOListElement", "Html", 2),
    api("html", "HTMLPreElement", "Html", 2),
    api("html", "HTMLInputElement", "Html", 2),
    api("html", "HTMLTextAreaElement", "Html", 2),
    api("html", "HTMLSelectElement", "Html", 2),
    api("html", "HTMLOptionElement", "Html", 2),
    api("html", "HTMLOptionsCollection", "Html", 2),
    api("html", "HTMLButtonElement", "Html", 2),
    api("html", "HTMLFormElement", "Html", 2),
    api("html", "HTMLAnchorElement", "Html", 2),
    api("html", "HTMLImageElement", "Html", 2),
    api("html", "HTMLMediaElement", "Html", 2),
    api("html", "HTMLVideoElement", "Html", 2),
    api("html", "HTMLAudioElement", "Html", 2),
    api("html", "HTMLTemplateElement", "Html", 2),
    api("html", "HTMLSlotElement", "Html", 2),
    api("html", "HTMLDialogElement", "Html", 2),
    api("html", "HTMLIFrameElement", "Html", 2),
    api("html", "HTMLLabelElement", "Html", 2),
    api("html", "HTMLTableElement", "Html", 2),
    api("html", "HTMLTableRowElement", "Html", 2),
    api("html", "HTMLTableCellElement", "Html", 2),
    api("html", "HTMLStyleElement", "Html", 2),
    api("html", "HTMLScriptElement", "Html", 2),
    api("html", "ValidityState", "Html", 2),
    api("html", "TimeRanges", "Html", 2),
    api("html", "MediaError", "Html", 2),

    // 9. Canvas
    api("html", "HTMLCanvasElement", "Canvas", 2),
    api("html", "OffscreenCanvas", "Canvas", 2),
    api("html", "CanvasRenderingContext2D", "Canvas", 2),
    api("html", "OffscreenCanvasRenderingContext2D", "Canvas", 2),
    api("html", "Path2D", "Canvas", 2),
    api("html", "ImageData", "Canvas", 2),
    api("html", "ImageBitmap", "Canvas", 2),
    api("html", "CanvasGradient", "Canvas", 2),
    api("html", "CanvasPattern", "Canvas", 2),
    api("html", "TextMetrics", "Canvas", 2),
    api("html", "ImageBitmapRenderingContext", "Canvas", 2),

    // 10. Window (Navigator stays in Navigator; Storage stays in Storage)
    api("html", "Window", "Window", 2),
    api("html", "Location", "Window", 2),
    api("html", "History", "Window", 2),
    api("cssom-view-1", "Screen", "Window", 2),
    api("cssom-view-1", "VisualViewport", "Window", 2),
    api("html", "BarProp", "Window", 2),
    api("html", "CustomElementRegistry", "Window", 2),
    api("html", "PopStateEvent", "Window", 2),
    api("html", "HashChangeEvent", "Window", 2),
    api("html", "StorageEvent", "Window", 2),
    api("requestidlecallback", "IdleDeadline", "Window", 2),

    // 11. WebGL
    api("webgl1", "WebGLRenderingContext", "WebGL", 2),
    api("webgl2", "WebGL2RenderingContext", "WebGL", 2),
    api("webgl1", "WebGLObject", "WebGL", 2),
    api("webgl1", "WebGLBuffer", "WebGL", 2),
    api("webgl1", "WebGLFramebuffer", "WebGL", 2),
    api("webgl1", "WebGLProgram", "WebGL", 2),
    api("webgl1", "WebGLRenderbuffer", "WebGL", 2),
    api("webgl1", "WebGLShader", "WebGL", 2),
    api("webgl1", "WebGLTexture", "WebGL", 2),
    api("webgl1", "WebGLUniformLocation", "WebGL", 2),
    api("webgl2", "WebGLVertexArrayObject", "WebGL", 2),
    api("webgl1", "WebGLActiveInfo", "WebGL", 2),
    api("webgl1", "WebGLShaderPrecisionFormat", "WebGL", 2),
    api("webgl1", "WebGLContextEvent", "WebGL", 2),
    api("webgl2", "WebGLQuery", "WebGL", 2),
    api("webgl2", "WebGLSampler", "WebGL", 2),
    api("webgl2", "WebGLSync", "WebGL", 2),
    api("webgl2", "WebGLTransformFeedback", "WebGL", 2),

    // 12. WebGPU
    api("webgpu", "GPU", "WebGPU", 2),
    api("webgpu", "GPUAdapter", "WebGPU", 2),
    api("webgpu", "GPUAdapterInfo", "WebGPU", 2),
    api("webgpu", "GPUDevice", "WebGPU", 2),
    api("webgpu", "GPUQueue", "WebGPU", 2),
    api("webgpu", "GPUBuffer", "WebGPU", 2),
    api("webgpu", "GPUTexture", "WebGPU", 2),
    api("webgpu", "GPUTextureView", "WebGPU", 2),
    api("webgpu", "GPUSampler", "WebGPU", 2),
    api("webgpu", "GPUBindGroup", "WebGPU", 2),
    api("webgpu", "GPUBindGroupLayout", "WebGPU", 2),
    api("webgpu", "GPUPipelineLayout", "WebGPU", 2),
    api("webgpu", "GPUShaderModule", "WebGPU", 2),
    api("webgpu", "GPURenderPipeline", "WebGPU", 2),
    api("webgpu", "GPUComputePipeline", "WebGPU", 2),
    api("webgpu", "GPUCommandEncoder", "WebGPU", 2),
    api("webgpu", "GPURenderPassEncoder", "WebGPU", 2),
    api("webgpu", "GPUComputePassEncoder", "WebGPU", 2),
    api("webgpu", "GPUCommandBuffer", "WebGPU", 2),
    api("webgpu", "GPUCanvasContext", "WebGPU", 2),
    api("webgpu", "GPUSupportedLimits", "WebGPU", 2),
    api("webgpu", "GPUSupportedFeatures", "WebGPU", 2),
    api("webgpu", "GPUCompilationInfo", "WebGPU", 2),
    api("webgpu", "GPUCompilationMessage", "WebGPU", 2),
    api("webgpu", "GPUError", "WebGPU", 2),
    api("webgpu", "GPUValidationError", "WebGPU", 2),
    api("webgpu", "GPUOutOfMemoryError", "WebGPU", 2),
    api("webgpu", "GPUInternalError", "WebGPU", 2),
    api("webgpu", "GPUUncapturedErrorEvent", "WebGPU", 2),
    api("webgpu", "GPUBufferUsage", "WebGPU", 2),
    api("webgpu", "GPUTextureUsage", "WebGPU", 2),
    api("webgpu", "GPUShaderStage", "WebGPU", 2),
    api("webgpu", "GPUMapMode", "WebGPU", 2),
    api("webgpu", "GPUColorWrite", "WebGPU", 2),
    api("webgpu", "GPUQuerySet", "WebGPU", 2),
    api("webgpu", "GPURenderBundleEncoder", "WebGPU", 2),
    api("webgpu", "GPUExternalTexture", "WebGPU", 2),
    api("webgpu", "GPUDeviceLostInfo", "WebGPU", 2),

    // 13. Media
    api("mediacapture-streams", "MediaDevices", "Media", 2),
    api("mediacapture-streams", "MediaDeviceInfo", "Media", 2),
    api("mediacapture-streams", "MediaStream", "Media", 2),
    api("mediacapture-streams", "MediaStreamTrack", "Media", 2),
    api("mediastream-recording", "MediaRecorder", "Media", 2),
    api("mediastream-recording", "BlobEvent", "Media", 2),
    api("media-source-2", "MediaSource", "Media", 2),
    api("media-source-2", "SourceBuffer", "Media", 2),
    api("media-source-2", "SourceBufferList", "Media", 2),
    api("webrtc", "RTCPeerConnection", "Media", 2),
    api("webrtc", "RTCDataChannel", "Media", 2),
    api("webrtc", "RTCSessionDescription", "Media", 2),
    api("webrtc", "RTCIceCandidate", "Media", 2),
    api("webrtc", "RTCRtpSender", "Media", 2),
    api("webrtc", "RTCRtpReceiver", "Media", 2),
    api("webrtc", "RTCRtpTransceiver", "Media", 2),

    // 14. WebAudio
    api("webaudio-1.1", "BaseAudioContext", "WebAudio", 2),
    api("webaudio-1.1", "AudioContext", "WebAudio", 2),
    api("webaudio-1.1", "OfflineAudioContext", "WebAudio", 2),
    api("webaudio-1.1", "AudioNode", "WebAudio", 2),
    api("webaudio-1.1", "AudioScheduledSourceNode", "WebAudio", 2),
    api("webaudio-1.1", "AudioDestinationNode", "WebAudio", 2),
    api("webaudio-1.1", "AudioParam", "WebAudio", 2),
    api("webaudio-1.1", "AudioBuffer", "WebAudio", 2),
    api("webaudio-1.1", "AudioBufferSourceNode", "WebAudio", 2),
    api("webaudio-1.1", "GainNode", "WebAudio", 2),
    api("webaudio-1.1", "OscillatorNode", "WebAudio", 2),
    api("webaudio-1.1", "BiquadFilterNode", "WebAudio", 2),
    api("webaudio-1.1", "AnalyserNode", "WebAudio", 2),
    api("webaudio-1.1", "DynamicsCompressorNode", "WebAudio", 2),
    api("webaudio-1.1", "DelayNode", "WebAudio", 2),
    api("webaudio-1.1", "StereoPannerNode", "WebAudio", 2),
    api("webaudio-1.1", "ConvolverNode", "WebAudio", 2),
    api("webaudio-1.1", "AudioListener", "WebAudio", 2),
    api("webaudio-1.1", "MediaStreamAudioSourceNode", "WebAudio", 2),
    api("webaudio-1.1", "MediaElementAudioSourceNode", "WebAudio", 2),
    api("webaudio-1.1", "PeriodicWave", "WebAudio", 2),

    // 15. Gamepad
    api("gamepad", "Gamepad", "Gamepad", 2),
    api("gamepad", "GamepadButton", "Gamepad", 2),
    api("gamepad", "GamepadEvent", "Gamepad", 2),

    // 16. BrowserSystem (Permissions/PermissionStatus in Permissions; FileSystem* in StorageManager)
    api("clipboard-apis", "Clipboard", "BrowserSystem", 2),
    api("clipboard-apis", "ClipboardItem", "BrowserSystem", 2),
    api("notifications", "Notification", "BrowserSystem", 2),
    api("screen-wake-lock", "WakeLock", "BrowserSystem", 2),
    api("screen-wake-lock", "WakeLockSentinel", "BrowserSystem", 2),
    api("geolocation", "Geolocation", "BrowserSystem", 2),
    api("geolocation", "GeolocationPosition", "BrowserSystem", 2),
    api("geolocation", "GeolocationCoordinates", "BrowserSystem", 2),
    api("geolocation", "GeolocationPositionError", "BrowserSystem", 2),
    api("eyedropper-api", "EyeDropper", "BrowserSystem", 2),
    api("FileAPI", "FileReader", "BrowserSystem", 2),
  ]
}

///|
/// Legacy non-standard globals that the translator must never emit.
pub fn forbidden() -> Array[String] {
  ["ActiveXObject", "DocumentAll"]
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
  add(browser_dom_apis())
  add(node_apis())
  add(bun_apis())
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
  for x in browser_dom_apis() {
    out.push(x)
  }
  for x in node_apis() {
    out.push(x)
  }
  for x in bun_apis() {
    out.push(x)
  }
  out
}

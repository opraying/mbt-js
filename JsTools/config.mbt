///|
/// Per-package translation config from `<Pkg>/translation-config.toml`.

///|
pub(all) struct PackageConfig {
  pkg : String
  stem : String
  docs_url : String
  skip : Array[String]
  /// `[skiplist] interfaces = [...]`: interfaces bound by a hand-written
  /// cover in `<Pkg>/typed.mbt` instead (e.g. generic `Weak.WeakRef[T]`).
  skip_ifaces : Array[String]
  rename : Map[String, String]
  overload : Map[String, String]
  js_module : String
}

///|
fn default_js_module(pkg : String) -> String {
  match pkg {
    "NodeFs" => "node:fs"
    "NodePath" => "node:path"
    "NodeProcess" => "node:process"
    "NodeStream" => "node:stream"
    "NodeChildProcess" => "node:child_process"
    "NodeHttp" => "node:http"
    "NodeHttps" => "node:https"
    "NodeNet" => "node:net"
    "NodeOs" => "node:os"
    "NodeBuffer" => "node:buffer"
    "NodeEvents" => "node:events"
    "NodeCrypto" => "node:crypto"
    "NodeZlib" => "node:zlib"
    "NodeDns" => "node:dns/promises"
    "NodeTls" => "node:tls"
    "NodeWorkerThreads" => "node:worker_threads"
    "NodeReadline" => "node:readline"
    "NodeTimers" => "node:timers/promises"
    "NodeUtil" => "node:util"
    "NodeAsyncHooks" => "node:async_hooks"
    "NodeFsPromises" => "node:fs/promises"
    "NodeAssert" => "node:assert"
    "NodeStreamPromises" => "node:stream/promises"
    "NodeStringDecoder" => "node:string_decoder"
    "NodeCluster" => "node:cluster"
    "NodeVm" => "node:vm"
    "NodeHttp2" => "node:http2"
    "NodeDgram" => "node:dgram"
    "NodeTty" => "node:tty"
    "NodeSqlite" => "node:sqlite"
    "NodeUrl" => "node:url"
    "NodeModule" => "node:module"
    "NodePerfHooks" => "node:perf_hooks"
    "NodeDiagnosticsChannel" => "node:diagnostics_channel"
    "NodeV8" => "node:v8"
    "BunSqlite" => "bun:sqlite"
    "BunFfi" => "bun:ffi"
    "BunJsc" => "bun:jsc"
    _ => ""
  }
}

///|
pub fn default_config(pkg : String) -> PackageConfig {
  let stem = pkg.to_lower()
  let docs = default_docs_url(pkg)
  {
    pkg,
    stem,
    docs_url: docs,
    skip: [],
    skip_ifaces: [],
    rename: Map([]),
    overload: Map([]),
    js_module: default_js_module(pkg),
  }
}

///|
fn default_docs_url(pkg : String) -> String {
  match pkg {
    "Json" => "https://tc39.es/ecma262/#sec-json"
    "Url" => "https://url.spec.whatwg.org/"
    "Fetch" => "https://fetch.spec.whatwg.org/"
    "Abort" => "https://dom.spec.whatwg.org/#aborting-ongoing-activities"
    "Streams" => "https://streams.spec.whatwg.org/"
    "Encoding" => "https://encoding.spec.whatwg.org/"
    "Blob" => "https://w3c.github.io/FileAPI/"
    "Console" => "https://console.spec.whatwg.org/"
    "Event" => "https://dom.spec.whatwg.org/#events"
    "DomException" => "https://webidl.spec.whatwg.org/#idl-DOMException"
    "Crypto" => "https://w3c.github.io/webcrypto/"
    "WebAssembly" => "https://webassembly.github.io/spec/js-api/"
    "Date" => "https://tc39.es/ecma262/#sec-date-objects"
    "RegExp" => "https://tc39.es/ecma262/#sec-regexp-regular-expression-objects"
    "Collection" => "https://tc39.es/ecma262/#sec-keyed-collections"
    "ArrayBuffer" => "https://tc39.es/ecma262/#sec-arraybuffer-objects"
    "Math" => "https://tc39.es/ecma262/#sec-math-object"
    "Error" => "https://tc39.es/ecma262/#sec-error-objects"
    "Function" => "https://tc39.es/ecma262/#sec-function-objects"
    "Symbol" => "https://tc39.es/ecma262/#sec-symbol-objects"
    "Atomics" => "https://tc39.es/ecma262/#sec-atomics-object"
    "Weak" => "https://tc39.es/ecma262/#sec-weakmap-objects"
    "Proxy" => "https://tc39.es/ecma262/#sec-proxy-objects"
    "Reflect" => "https://tc39.es/ecma262/#sec-reflect-object"
    "BigInt" => "https://tc39.es/ecma262/#sec-bigint-objects"
    "Iterator" => "https://tc39.es/ecma262/#sec-iterator-objects"
    "Disposable" => "https://tc39.es/ecma262/#sec-disposable-objects"
    "Array" => "https://tc39.es/ecma262/#sec-array-objects"
    "IndexedDB" => "https://www.w3.org/TR/IndexedDB/"
    "Storage" => "https://html.spec.whatwg.org/multipage/webstorage.html"
    "WebSocket" => "https://websockets.spec.whatwg.org/"
    "Worker" => "https://html.spec.whatwg.org/multipage/workers.html"
    "ServiceWorker" => "https://www.w3.org/TR/service-workers/"
    "Navigator" => "https://html.spec.whatwg.org/multipage/system-state.html"
    "NodeFs" => "https://nodejs.org/api/fs.html"
    "NodePath" => "https://nodejs.org/api/path.html"
    "NodeProcess" => "https://nodejs.org/api/process.html"
    "NodeStream" => "https://nodejs.org/api/stream.html"
    "NodeChildProcess" => "https://nodejs.org/api/child_process.html"
    "NodeHttp" => "https://nodejs.org/api/http.html"
    "NodeHttps" => "https://nodejs.org/api/https.html"
    "NodeNet" => "https://nodejs.org/api/net.html"
    "NodeOs" => "https://nodejs.org/api/os.html"
    "NodeBuffer" => "https://nodejs.org/api/buffer.html"
    "NodeEvents" => "https://nodejs.org/api/events.html"
    "NodeCrypto" => "https://nodejs.org/api/crypto.html"
    "NodeZlib" => "https://nodejs.org/api/zlib.html"
    "NodeDns" => "https://nodejs.org/api/dns.html"
    "NodeTls" => "https://nodejs.org/api/tls.html"
    "NodeWorkerThreads" => "https://nodejs.org/api/worker_threads.html"
    "NodeReadline" => "https://nodejs.org/api/readline.html"
    "NodeTimers" => "https://nodejs.org/api/timers.html"
    "NodeUtil" => "https://nodejs.org/api/util.html"
    "NodeAsyncHooks" => "https://nodejs.org/api/async_hooks.html"
    "NodeFsPromises" => "https://nodejs.org/api/fs.html"
    "Intl" => "https://tc39.es/ecma402/"
    "Temporal" => "https://tc39.es/proposal-temporal/"
    "BroadcastChannel" =>
      "https://html.spec.whatwg.org/multipage/web-messaging.html"
    "EventSource" =>
      "https://html.spec.whatwg.org/multipage/server-sent-events.html"
    "CacheStorage" => "https://w3c.github.io/ServiceWorker/#cachestorage"
    "PerformanceObserver" => "https://w3c.github.io/performance-timeline/"
    "StorageManager" => "https://storage.spec.whatwg.org/"
    "LockManager" => "https://w3c.github.io/web-locks/"
    "SharedWorker" => "https://html.spec.whatwg.org/multipage/workers.html"
    "CookieStore" => "https://wicg.github.io/cookie-store/"
    "Permissions" => "https://w3c.github.io/permissions/"
    "WebTransport" => "https://w3c.github.io/webtransport/"
    "NodeAssert" => "https://nodejs.org/api/assert.html"
    "NodeStreamPromises" => "https://nodejs.org/api/stream.html"
    "NodeStringDecoder" => "https://nodejs.org/api/string_decoder.html"
    "NodeCluster" => "https://nodejs.org/api/cluster.html"
    "NodeVm" => "https://nodejs.org/api/vm.html"
    "NodeHttp2" => "https://nodejs.org/api/http2.html"
    "NodeDgram" => "https://nodejs.org/api/dgram.html"
    "NodeTty" => "https://nodejs.org/api/tty.html"
    "NodeSqlite" => "https://nodejs.org/api/sqlite.html"
    "NodeUrl" => "https://nodejs.org/api/url.html"
    "NodeModule" => "https://nodejs.org/api/module.html"
    "NodePerfHooks" => "https://nodejs.org/api/perf_hooks.html"
    "NodeDiagnosticsChannel" =>
      "https://nodejs.org/api/diagnostics_channel.html"
    "NodeV8" => "https://nodejs.org/api/v8.html"
    "Bun" => "https://bun.sh/docs/api/utils"
    "BunSqlite" => "https://bun.sh/docs/api/sqlite"
    "BunFfi" => "https://bun.sh/docs/api/ffi"
    "BunJsc" => "https://bun.sh/docs/api/jsc"
    "Geometry" => "https://drafts.fxtf.org/geometry/"
    "Dom" => "https://dom.spec.whatwg.org/"
    "Css" => "https://drafts.csswg.org/cssom/"
    "UiEvent" => "https://w3c.github.io/uievents/"
    "Animation" => "https://drafts.csswg.org/web-animations-1/"
    "Observer" => "https://w3c.github.io/IntersectionObserver/"
    "Svg" => "https://svgwg.org/svg2-draft/"
    "Html" => "https://html.spec.whatwg.org/"
    "Canvas" => "https://html.spec.whatwg.org/multipage/canvas.html"
    "Window" => "https://html.spec.whatwg.org/multipage/nav-history-apis.html"
    "WebGL" => "https://registry.khronos.org/webgl/specs/latest/2.0/"
    "WebGPU" => "https://gpuweb.github.io/gpuweb/"
    "Media" => "https://w3c.github.io/mediacapture-main/"
    "WebAudio" => "https://webaudio.github.io/web-audio-api/"
    "Gamepad" => "https://w3c.github.io/gamepad/"
    "BrowserSystem" => "https://w3c.github.io/clipboard-apis/"
    _ => ""
  }
}

///|
fn strip_toml_quotes(s : String) -> String {
  let t = s.trim()
  if t.length() >= 2 && t.has_prefix("\"") && t.has_suffix("\"") {
    t[1:t.length() - 1].to_owned()
  } else {
    t.to_owned()
  }
}

///|
fn parse_toml_string_array(raw : String, out : Array[String]) -> Unit {
  let mut s = raw.trim()
  if s.has_prefix("[") {
    s = s[1:].to_owned()
  }
  if s.has_suffix("]") {
    s = s[:s.length() - 1].to_owned()
  }
  for part in s.split(",") {
    let item = strip_toml_quotes(part.to_owned())
    if item != "" {
      out.push(item)
    }
  }
}

///|
fn parse_translation_toml(cfg : PackageConfig, text : String) -> PackageConfig {
  let skip = cfg.skip
  let skip_ifaces = cfg.skip_ifaces
  let rename = cfg.rename
  let overload = cfg.overload
  let mut section = ""
  for raw in text.split("\n") {
    let line = raw.trim()
    if line == "" || line.has_prefix("#") {
      continue
    }
    if line.has_prefix("[") && line.has_suffix("]") {
      section = line[1:line.length() - 1].to_owned()
      continue
    }
    match line.split_once("=") {
      None => ()
      Some((k, v)) => {
        let key = k.trim().to_owned()
        let val = v.trim().to_owned()
        if section == "skiplist" && key == "interfaces" {
          parse_toml_string_array(val, skip_ifaces)
        } else if (section == "skiplist" || section == "allowlist") &&
          key == "members" {
          if section == "skiplist" {
            parse_toml_string_array(val, skip)
          }
        } else if section == "rename" {
          rename.set(key, strip_toml_quotes(val))
        } else if section == "overload" {
          overload.set(key, strip_toml_quotes(val))
        }
      }
    }
  }
  {
    pkg: cfg.pkg,
    stem: cfg.stem,
    docs_url: cfg.docs_url,
    skip,
    skip_ifaces,
    rename,
    overload,
    js_module: cfg.js_module,
  }
}

///|
pub fn read_config(pkg : String) -> PackageConfig {
  let base = default_config(pkg)
  let path = "\{pkg}/translation-config.toml"
  if !file_exists(path) {
    return base
  }
  match read_utf8_file(path) {
    Err(_) => base
    Ok(text) => parse_translation_toml(base, text)
  }
}

///|
pub fn config_skips(cfg : PackageConfig, name : String) -> Bool {
  for s in cfg.skip {
    if s == name {
      return true
    }
  }
  false
}

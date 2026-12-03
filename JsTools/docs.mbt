///|
/// Doc comments (D11/S4), feature detection (D9/S7) and their helpers.
///
/// Every generated `pub` item gets `///|`, a one-line summary naming the
/// JavaScript member it binds, an optional `/// Since:` line (non-baseline
/// packages) and `/// Docs: <url>` as the last line: MDN for web APIs and
/// ECMAScript built-ins, `nodejs.org/api/<module>.html` for `Node*`.

///|
const MDN_WEB : String = "https://developer.mozilla.org/en-US/docs/Web/API/"

///|
const MDN_JS : String = "https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/"

///|
const MDN_WASM : String = "https://developer.mozilla.org/en-US/docs/WebAssembly/Reference/JavaScript_interface/"

///|
pub const SINCE_LINE : String = "Since: outside the WinterTC baseline; check is_available()."

///|
fn is_node_pkg(pkg : String) -> Bool {
  pkg.has_prefix("Node")
}

///|
fn is_bun_pkg(pkg : String) -> Bool {
  pkg == "Bun" || pkg.has_prefix("Bun")
}

///|
fn is_ecma_iface(name : String) -> Bool {
  for api in ecma_builtins() {
    if self_name(api) == name {
      return true
    }
  }
  false
}

///|
fn self_name(api : HostApi) -> String {
  name(api)
}

///|
/// Packages outside the WinterTC Minimum Common API (allowlist phase 2):
/// browser-only hosts and Node built-ins.
pub fn is_guarded_pkg(pkg : String) -> Bool {
  for p in phase2_packages() {
    if p == pkg {
      return true
    }
  }
  false
}

///|
fn typeof_fn(g : String) -> String {
  "typeof \{g} === \"function\""
}

///|
fn nav_has(prop : String) -> String {
  "typeof navigator === \"object\" && navigator !== null && \"\{prop}\" in navigator"
}

///|
/// The JavaScript expression probed once at load by `<Pkg>.is_available()`.
pub fn feature_probe(pkg : String) -> String {
  if pkg == "NodeSqlite" {
    return "typeof process === \"object\" && process !== null && typeof process.getBuiltinModule === \"function\" && !!process.getBuiltinModule(\"node:sqlite\")"
  }
  if is_node_pkg(pkg) {
    return "typeof process === \"object\" && process !== null && !!(process.versions && process.versions.node) && (typeof process.getBuiltinModule === \"function\" || typeof require === \"function\")"
  }
  if pkg == "Bun" {
    return "typeof Bun === \"object\" && Bun !== null && typeof Bun.version === \"string\""
  }
  if is_bun_pkg(pkg) {
    let js_mod = read_config(pkg).js_module
    return "typeof Bun === \"object\" && Bun !== null && typeof Bun.version === \"string\" && ((typeof process === \"object\" && process !== null && typeof process.getBuiltinModule === \"function\" && !!process.getBuiltinModule(\"\{js_mod}\")) || typeof require === \"function\")"
  }
  match pkg {
    "IndexedDB" => "typeof indexedDB === \"object\" && indexedDB !== null"
    "Storage" =>
      "(typeof sessionStorage === \"object\" && sessionStorage !== null) || (typeof localStorage === \"object\" && localStorage !== null)"
    "WebSocket" => typeof_fn("WebSocket")
    "Worker" => typeof_fn("Worker")
    "SharedWorker" => typeof_fn("SharedWorker")
    "BroadcastChannel" => typeof_fn("BroadcastChannel")
    "EventSource" => typeof_fn("EventSource")
    "PerformanceObserver" => typeof_fn("PerformanceObserver")
    "WebTransport" => typeof_fn("WebTransport")
    "CacheStorage" => "typeof caches === \"object\" && caches !== null"
    "CookieStore" => "typeof cookieStore === \"object\" && cookieStore !== null"
    "Navigator" => "typeof navigator === \"object\" && navigator !== null"
    "ServiceWorker" => nav_has("serviceWorker")
    "StorageManager" => nav_has("storage")
    "LockManager" => nav_has("locks")
    "Permissions" => nav_has("permissions")
    "Geometry" =>
      "\{typeof_fn("DOMPoint")} || \{typeof_fn("DOMRect")} || \{typeof_fn("DOMMatrix")}"
    "Dom" =>
      "\{typeof_fn("Document")} && \{typeof_fn("Node")} && \{typeof_fn("Element")}"
    "Css" =>
      "\{typeof_fn("CSSStyleDeclaration")} || \{typeof_fn("CSSStyleSheet")}"
    "UiEvent" =>
      "\{typeof_fn("UIEvent")} || \{typeof_fn("MouseEvent")} || \{typeof_fn("KeyboardEvent")}"
    "Animation" => "\{typeof_fn("Animation")} || \{typeof_fn("KeyframeEffect")}"
    "Observer" =>
      "\{typeof_fn("ResizeObserver")} || \{typeof_fn("IntersectionObserver")}"
    "Svg" => "\{typeof_fn("SVGElement")} || \{typeof_fn("SVGSVGElement")}"
    "Html" => typeof_fn("HTMLElement")
    "Canvas" =>
      "\{typeof_fn("HTMLCanvasElement")} || \{typeof_fn("OffscreenCanvas")}"
    "Window" =>
      "typeof window === \"object\" && window !== null && \{typeof_fn("Window")}"
    "WebGL" =>
      "\{typeof_fn("WebGLRenderingContext")} || \{typeof_fn("WebGL2RenderingContext")}"
    "WebGPU" => "\{nav_has("gpu")} || \{typeof_fn("GPUDevice")}"
    "Media" => "\{nav_has("mediaDevices")} || \{typeof_fn("MediaStream")}"
    "WebAudio" =>
      "\{typeof_fn("AudioContext")} || \{typeof_fn("BaseAudioContext")}"
    "Gamepad" => "\{typeof_fn("Gamepad")} || \{typeof_fn("GamepadEvent")}"
    "BrowserSystem" =>
      "(\{nav_has("clipboard")} || \{nav_has("permissions")} || \{nav_has("geolocation")}) || \{typeof_fn("Notification")} || \{typeof_fn("FileReader")}"
    _ => "true"
  }
}

///|
/// Human-readable JS name of an interface (`Headers`, `Intl.Collator`,
/// `fs.Stats`).
fn js_display(iface : IrIface) -> String {
  let js_mod = read_config(iface.pkg).js_module
  if js_mod != "" {
    let m = if js_mod.has_prefix("node:") {
      js_mod[5:].to_owned()
    } else if js_mod.has_prefix("bun:") {
      js_mod[4:].to_owned()
    } else {
      js_mod
    }
    if iface.kind is Namespace || iface.kind is Global {
      m
    } else {
      "\{m}.\{js_host_name(iface)}"
    }
  } else if iface.kind is Global {
    "globalThis"
  } else {
    js_host_name(iface)
  }
}

///|
/// MDN path of an interface (`Headers`, `Intl/Collator`, `console`).
fn mdn_path(iface : IrIface) -> String {
  match iface.pkg {
    "Intl" | "Temporal" =>
      if iface.name == iface.pkg {
        iface.name
      } else {
        "\{iface.pkg}/\{iface.name}"
      }
    _ =>
      match iface.name {
        "indexedDB" => "IDBFactory"
        "localStorage" | "sessionStorage" => "Storage"
        "caches" => "CacheStorage"
        "cookieStore" => "CookieStore"
        _ => iface.name
      }
  }
}

///|
fn mdn_base(iface : IrIface) -> String {
  if iface.pkg == "WebAssembly" {
    MDN_WASM
  } else if is_ecma_iface(iface.name) ||
    iface.pkg == "Intl" ||
    iface.pkg == "Temporal" {
    MDN_JS
  } else {
    MDN_WEB
  }
}

///|
/// Docs URL of an interface page.
pub fn iface_docs_url(iface : IrIface) -> String {
  if is_node_pkg(iface.pkg) || is_bun_pkg(iface.pkg) {
    return read_config(iface.pkg).docs_url
  }
  if iface.kind is Global {
    return MDN_WEB + "Window"
  }
  if iface.pkg == "WebAssembly" && iface.name == "WebAssembly" {
    return MDN_WASM
  }
  mdn_base(iface) + mdn_path(iface)
}

///|
/// Docs URL of one member. `static_m`: MDN web pages use `<m>_static`.
pub fn member_docs_url(
  iface : IrIface,
  js_member : String,
  static_m : Bool,
) -> String {
  if is_node_pkg(iface.pkg) || is_bun_pkg(iface.pkg) {
    return read_config(iface.pkg).docs_url
  }
  if iface.kind is Global {
    return MDN_WEB + "Window/" + js_member
  }
  if iface.pkg == "WebAssembly" && iface.name == "WebAssembly" {
    return MDN_WASM + js_member + "_static"
  }
  let base = mdn_base(iface)
  let suffix = if base == MDN_WEB &&
    (static_m || (iface.kind is Namespace && iface.name == "console")) {
    "_static"
  } else {
    ""
  }
  "\{base}\{mdn_path(iface)}/\{js_member}\{suffix}"
}

///|
/// `///|` + summary + (Since:) + `Docs:` block placed before a `pub` line.
pub fn doc_block(summary : String, url : String) -> String {
  let buf = StringBuilder()
  buf.write_string("///|\n")
  if summary != "" {
    buf.write_string("/// \{summary}\n")
  }
  if url != "" {
    buf.write_string("/// Docs: \{url}\n")
  }
  buf.to_string()
}

///|
fn ctor_doc(iface : IrIface) -> String {
  let call = match iface.name {
    "Symbol" | "BigInt" => "\{iface.name}(…)"
    _ => "new \{js_display(iface)}(…)"
  }
  doc_block(
    "Creates a `\{js_display(iface)}` (`\{call}`).",
    member_docs_url(iface, iface.name, false),
  )
}

///|
fn method_doc(iface : IrIface, mem : IrMember) -> String {
  let static_m = mem.kind is StaticMethod
  let target = if static_m || iface.kind is Namespace || iface.kind is Global {
    js_display(iface)
  } else {
    "\{js_display(iface)}.prototype"
  }
  let text = if iface.kind is Global {
    "Calls the global `\{mem.name}()`."
  } else {
    "Calls `\{target}.\{mem.name}()`."
  }
  doc_block(text, member_docs_url(iface, mem.name, static_m))
}

///|
fn getter_doc(iface : IrIface, mem : IrMember) -> String {
  let target = if iface.kind is Namespace {
    js_display(iface)
  } else {
    "\{js_display(iface)}.prototype"
  }
  doc_block(
    "Reads `\{target}.\{mem.name}`.",
    member_docs_url(iface, mem.name, false),
  )
}

///|
fn setter_doc(iface : IrIface, mem : IrMember) -> String {
  doc_block(
    "Sets `\{js_display(iface)}.prototype.\{mem.name}`.",
    member_docs_url(iface, mem.name, false),
  )
}

///|
fn constant_doc(iface : IrIface, mem : IrMember) -> String {
  doc_block(
    "The constant `\{js_display(iface)}.\{mem.name}`.",
    iface_docs_url(iface),
  )
}

///|
fn type_doc(iface : IrIface) -> String {
  doc_block(
    "Opaque handle to a JavaScript `\{js_display(iface)}`.",
    iface_docs_url(iface),
  )
}

///|
fn glue_doc(iface : IrIface, text : String) -> String {
  doc_block(text, iface_docs_url(iface))
}

///|
/// Post-process a guarded package: every free function, constructor,
/// static method and constant (a `pub fn` without `self`) gets
/// `require_available()` as its first statement and raises `JsError`; its doc
/// block gets the `Since:` line. Returns the source and the guard count.
pub fn apply_feature_guards(src : String) -> (String, Int32) {
  let out : Array[String] = []
  let mut n = 0
  for raw in src.split("\n") {
    let line = raw.to_owned()
    let is_pub_fn = line.has_prefix("pub fn ") ||
      line.has_prefix("pub fn[") ||
      line.has_prefix("pub async fn ") ||
      line.has_prefix("pub async fn[")
    if is_pub_fn &&
      !line.contains("self : ") &&
      !line.contains("::cast(") &&
      !line.contains("::from_string(") &&
      !line.contains("::from_js(") &&
      !line.contains("::from(") &&
      line.has_suffix(" {") {
      let sig = if line.contains(" raise ") {
        line
      } else {
        line[:line.length() - 2].to_owned() + " raise @JsRuntime.JsError {"
      }
      if out.length() > 0 && out[out.length() - 1].has_prefix("/// Docs: ") {
        out.insert(out.length() - 1, "/// \{SINCE_LINE}")
      }
      out.push(sig)
      out.push("  require_available()")
      n += 1
    } else {
      out.push(line)
    }
  }
  (out.join("\n"), n)
}

///|
/// `is_available()` + the private guard for a non-baseline package.
pub fn emit_feature_detection(
  buf : StringBuilder,
  pkg : String,
  guards : Int32,
) -> Unit {
  let probe = feature_probe(pkg)
  let what = if is_node_pkg(pkg) {
    "Node.js built-ins"
  } else if is_bun_pkg(pkg) {
    "Bun built-ins"
  } else {
    "`\{pkg}`"
  }
  buf.write_string(
    "///|\nextern \"js\" fn feature_probe() -> Bool =\n  #| () => { try { return !!(\{probe}); } catch (_) { return false; } }\n\n",
  )
  if pkg_rank(pkg) > 0 {
    buf.write_string(
      "///|\n/// Whether this host provides \{what} (`\{probe}`).\n/// Every constructor, static and free function of this package raises\n/// `JsError` `NotSupportedError` (`is_unavailable()`) when this is false.\n/// \{SINCE_LINE}\npub fn is_available() -> Bool {\n  feature_probe()\n}\n\n",
    )
    if guards > 0 {
      buf.write_string(
        "///|\nfn require_available() -> Unit raise @JsRuntime.JsError {\n  if !feature_probe() {\n    raise @JsRuntime.JsError::new(\n      \"NotSupportedError\",\n      \"\{pkg} is not available on this JavaScript host\",\n    )\n  }\n}\n\n",
      )
    }
  } else {
    buf.write_string("///|\nlet feature_available : Bool = feature_probe()\n\n")
    buf.write_string(
      "///|\n/// Whether this host provides \{what} (probed once at load: `\{probe}`).\n/// Every constructor, static and free function of this package raises\n/// `JsError` `NotSupportedError` (`is_unavailable()`) when this is false.\n/// \{SINCE_LINE}\npub fn is_available() -> Bool {\n  feature_available\n}\n\n",
    )
    if guards > 0 {
      buf.write_string(
        "///|\nfn require_available() -> Unit raise @JsRuntime.JsError {\n  if !feature_available {\n    raise @JsRuntime.JsError::new(\n      \"NotSupportedError\",\n      \"\{pkg} is not available on this JavaScript host\",\n    )\n  }\n}\n\n",
      )
    }
  }
}

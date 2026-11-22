///|
/// All keys currently stored in `localStorage`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/key
pub fn local_storage_keys() -> Array[String] raise @JsRuntime.JsError {
  let n = local_storage_length()
  let out : Array[String] = []
  for i in 0..<n {
    if local_storage_key(i) is Some(k) {
      out.push(k)
    }
  }
  out
}

///|
/// All keys currently stored in `sessionStorage`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/key
pub fn session_storage_keys() -> Array[String] raise @JsRuntime.JsError {
  let n = session_storage_length()
  let out : Array[String] = []
  for i in 0..<n {
    if session_storage_key(i) is Some(k) {
      out.push(k)
    }
  }
  out
}

///|
let fallback_storage : Map[String, String] = Map([])

///|
fn try_real_local_storage() -> Storage? {
  let raw = @JsRuntime.try_sync(fn() {
    @JsRuntime.global_this()["localStorage"]
  }) catch {
    _ => return None
  }
  if @JsRuntime.is_object(raw) &&
    @JsRuntime.js_typeof(raw["getItem"]) == "function" &&
    @JsRuntime.js_typeof(raw["setItem"]) == "function" &&
    @JsRuntime.js_typeof(raw["removeItem"]) == "function" &&
    @JsRuntime.js_typeof(raw["clear"]) == "function" {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Read `key` from `localStorage`, transparently falling back to an in-memory
/// `Map` when `localStorage` is unavailable or throws `SecurityError` (e.g.
/// inside ADR-5 `about:blank` / sandboxed iframes).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn safe_storage_get(key : String) -> String? {
  match try_real_local_storage() {
    Some(s) =>
      try s.get_item(key) catch {
        _ => fallback_storage.get(key)
      } noraise {
        Some(v) => Some(v)
        None => fallback_storage.get(key)
      }
    None => fallback_storage.get(key)
  }
}

///|
/// Write `key` = `value` to `localStorage`, transparently falling back to an
/// in-memory `Map` when `localStorage` is unavailable or throws
/// `SecurityError` (e.g. inside ADR-5 `about:blank` / sandboxed iframes).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn safe_storage_set(key : String, value : String) -> Unit {
  match try_real_local_storage() {
    Some(s) =>
      try {
        s.set_item(key, value)
        fallback_storage.remove(key)
      } catch {
        _ => fallback_storage[key] = value
      }
    None => fallback_storage[key] = value
  }
}

///|
/// Remove `key` from `localStorage` (and the in-memory fallback `Map`),
/// ignoring `SecurityError` when `localStorage` is restricted.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/removeItem
pub fn safe_storage_remove(key : String) -> Unit {
  fallback_storage.remove(key)
  match try_real_local_storage() {
    Some(s) => s.remove_item(key) catch { _ => () }
    None => ()
  }
}

///|
/// Clear `localStorage` (and the in-memory fallback `Map`), ignoring
/// `SecurityError` when `localStorage` is restricted.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/clear
pub fn safe_storage_clear() -> Unit {
  fallback_storage.clear()
  match try_real_local_storage() {
    Some(s) => s.clear() catch { _ => () }
    None => ()
  }
}

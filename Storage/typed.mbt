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
let local_storage_fallback : Map[String, String] = Map([])

///|
fn real_local_storage() -> @JsRuntime.Any? {
  let ls = @JsRuntime.try_sync(fn() {
    @JsRuntime.global_this().get_prop("localStorage")
  }) catch {
    _ => return None
  }
  if @JsRuntime.is_object(ls) &&
    @JsRuntime.js_typeof(ls.get_prop("getItem")) == "function" &&
    @JsRuntime.js_typeof(ls.get_prop("setItem")) == "function" &&
    @JsRuntime.js_typeof(ls.get_prop("removeItem")) == "function" &&
    @JsRuntime.js_typeof(ls.get_prop("clear")) == "function" {
    Some(ls)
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
  if real_local_storage() is Some(ls) {
    let res = @JsRuntime.try_sync(fn() { ls.call("getItem", [@JsRuntime.any(key)]) }) catch {
      _ => @JsRuntime.undefined()
    }
    if @JsRuntime.identity_option(res) is Some(v) {
      return Some(v)
    }
  }
  local_storage_fallback.get(key)
}

///|
/// Write `key` = `value` to `localStorage`, transparently falling back to an
/// in-memory `Map` when `localStorage` is unavailable or throws
/// `SecurityError` (e.g. inside ADR-5 `about:blank` / sandboxed iframes).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn safe_storage_set(key : String, value : String) -> Unit {
  if real_local_storage() is Some(ls) {
    let ok = try {
      ignore(@JsRuntime.try_sync(fn() {
        ls.call("setItem", [@JsRuntime.any(key), @JsRuntime.any(value)])
      }))
      true
    } catch {
      _ => false
    }
    if ok {
      local_storage_fallback.remove(key)
      return
    }
  }
  local_storage_fallback.set(key, value)
}

///|
/// Remove `key` from `localStorage` (and the in-memory fallback `Map`),
/// ignoring `SecurityError` when `localStorage` is restricted.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/removeItem
pub fn safe_storage_remove(key : String) -> Unit {
  local_storage_fallback.remove(key)
  if real_local_storage() is Some(ls) {
    ignore(
      @JsRuntime.try_sync(fn() { ls.call("removeItem", [@JsRuntime.any(key)]) }) catch {
        _ => @JsRuntime.undefined()
      },
    )
  }
}

///|
/// Clear `localStorage` (and the in-memory fallback `Map`), ignoring
/// `SecurityError` when `localStorage` is restricted.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/clear
pub fn safe_storage_clear() -> Unit {
  local_storage_fallback.clear()
  if real_local_storage() is Some(ls) {
    ignore(
      @JsRuntime.try_sync(fn() { ls.call("clear", []) }) catch {
        _ => @JsRuntime.undefined()
      },
    )
  }
}

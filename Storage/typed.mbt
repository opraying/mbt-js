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
extern "js" fn ffi_real_local_storage() -> @JsRuntime.Any =
  #| () => {
  #|   try {
  #|     const ls = globalThis.localStorage;
  #|     if (ls != null && typeof ls === "object" &&
  #|         typeof ls.getItem === "function" &&
  #|         typeof ls.setItem === "function" &&
  #|         typeof ls.removeItem === "function" &&
  #|         typeof ls.clear === "function") {
  #|       return ls;
  #|     }
  #|   } catch (_) {}
  #|   return null;
  #| }

///|
extern "js" fn ffi_safe_storage_get(ls : @JsRuntime.Any, key : String) -> @JsRuntime.Any =
  #| (ls, key) => {
  #|   if (ls !== null) {
  #|     try {
  #|       const v = ls.getItem(key);
  #|       if (v != null) return v;
  #|     } catch (_) {}
  #|   }
  #|   return globalThis.__mbt_fallback_storage?.get(key);
  #| }

///|
extern "js" fn ffi_safe_storage_set(ls : @JsRuntime.Any, key : String, value : String) -> Unit =
  #| (ls, key, value) => {
  #|   if (ls !== null) {
  #|     try {
  #|       ls.setItem(key, value);
  #|       globalThis.__mbt_fallback_storage?.delete(key);
  #|       return;
  #|     } catch (_) {}
  #|   }
  #|   (globalThis.__mbt_fallback_storage ||= new Map()).set(key, value);
  #| }

///|
extern "js" fn ffi_safe_storage_remove(ls : @JsRuntime.Any, key : String) -> Unit =
  #| (ls, key) => {
  #|   globalThis.__mbt_fallback_storage?.delete(key);
  #|   if (ls !== null) {
  #|     try { ls.removeItem(key); } catch (_) {}
  #|   }
  #| }

///|
extern "js" fn ffi_safe_storage_clear(ls : @JsRuntime.Any) -> Unit =
  #| (ls) => {
  #|   globalThis.__mbt_fallback_storage?.clear();
  #|   if (ls !== null) {
  #|     try { ls.clear(); } catch (_) {}
  #|   }
  #| }

///|
/// Read `key` from `localStorage`, transparently falling back to an in-memory
/// `Map` when `localStorage` is unavailable or throws `SecurityError` (e.g.
/// inside ADR-5 `about:blank` / sandboxed iframes).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn safe_storage_get(key : String) -> String? {
  @JsRuntime.identity_option(ffi_safe_storage_get(ffi_real_local_storage(), key))
}

///|
/// Write `key` = `value` to `localStorage`, transparently falling back to an
/// in-memory `Map` when `localStorage` is unavailable or throws
/// `SecurityError` (e.g. inside ADR-5 `about:blank` / sandboxed iframes).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn safe_storage_set(key : String, value : String) -> Unit {
  ffi_safe_storage_set(ffi_real_local_storage(), key, value)
}

///|
/// Remove `key` from `localStorage` (and the in-memory fallback `Map`),
/// ignoring `SecurityError` when `localStorage` is restricted.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/removeItem
pub fn safe_storage_remove(key : String) -> Unit {
  ffi_safe_storage_remove(ffi_real_local_storage(), key)
}

///|
/// Clear `localStorage` (and the in-memory fallback `Map`), ignoring
/// `SecurityError` when `localStorage` is restricted.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/clear
pub fn safe_storage_clear() -> Unit {
  ffi_safe_storage_clear(ffi_real_local_storage())
}

///|
/// - **Overlay**: builder-values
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
    let res = @JsRuntime.try_sync(fn() {
      ls.call("getItem", [@JsRuntime.any(key)])
    }) catch {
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
      ignore(
        @JsRuntime.try_sync(fn() {
          ls.call("setItem", [@JsRuntime.any(key), @JsRuntime.any(value)])
        }),
      )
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

///|
fn parse_int_strict(s : String) -> Int32? {
  let len = s.length()
  if len == 0 {
    return None
  }
  let mut idx = 0
  let mut neg = false
  let first = s[0].to_int()
  if first == 45 {
    neg = true
    idx = 1
  } else if first == 43 {
    idx = 1
  }
  if idx >= len {
    return None
  }
  let mut acc = 0L
  while idx < len {
    let c = s[idx].to_int()
    if c < 48 || c > 57 {
      return None
    }
    acc = acc * 10L + (c - 48).to_int64()
    let signed = if neg { -acc } else { acc }
    if signed < -2147483648L || signed > 2147483647L {
      return None
    }
    idx += 1
  }
  let res = if neg { -acc } else { acc }
  Some(res.to_int())
}

///|
fn parse_bool_strict(s : String) -> Bool? {
  if s == "true" {
    Some(true)
  } else if s == "false" {
    Some(false)
  } else {
    None
  }
}

///|
/// Read `key` from this `Storage`, returning `default` when absent.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn Storage::get_or(
  self : Storage,
  key : String,
  default : String,
) -> String raise @JsRuntime.JsError {
  match self.get_item(key) {
    Some(v) => v
    None => default
  }
}

///|
/// Return `true` when `key` is present in this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn Storage::has(
  self : Storage,
  key : String,
) -> Bool raise @JsRuntime.JsError {
  self.get_item(key) is Some(_)
}

///|
/// Read `key` from this `Storage` and parse it strictly as a decimal `Int`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn Storage::get_int(
  self : Storage,
  key : String,
) -> Int32? raise @JsRuntime.JsError {
  match self.get_item(key) {
    Some(v) => parse_int_strict(v)
    None => None
  }
}

///|
/// Store `value.to_string()` under `key` in this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn Storage::set_int(
  self : Storage,
  key : String,
  value : Int32,
) -> Unit raise @JsRuntime.JsError {
  self.set_item(key, value.to_string())
}

///|
/// Read `key` from this `Storage` and parse `"true"` / `"false"` as `Bool`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn Storage::get_bool(
  self : Storage,
  key : String,
) -> Bool? raise @JsRuntime.JsError {
  match self.get_item(key) {
    Some(v) => parse_bool_strict(v)
    None => None
  }
}

///|
/// Store `"true"` or `"false"` under `key` in this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn Storage::set_bool(
  self : Storage,
  key : String,
  value : Bool,
) -> Unit raise @JsRuntime.JsError {
  self.set_item(key, if value { "true" } else { "false" })
}

///|
/// All keys currently stored in this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/key
pub fn Storage::keys(self : Storage) -> Array[String] raise @JsRuntime.JsError {
  let n = self.length()
  let out : Array[String] = []
  for i in 0..<n {
    if self.key(i) is Some(k) {
      out.push(k)
    }
  }
  out
}

///|
/// All `(key, value)` pairs currently stored in this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/key
pub fn Storage::entries(
  self : Storage,
) -> Array[(String, String)] raise @JsRuntime.JsError {
  let n = self.length()
  let out : Array[(String, String)] = []
  for i in 0..<n {
    if self.key(i) is Some(k) {
      if self.get_item(k) is Some(v) {
        out.push((k, v))
      }
    }
  }
  out
}

///|
/// Store every `(key, value)` pair from `pairs` in this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn Storage::set_many(
  self : Storage,
  pairs : ArrayView[(String, String)],
) -> Unit raise @JsRuntime.JsError {
  for pair in pairs {
    self.set_item(pair.0, pair.1)
  }
}

///|
/// Remove every key in `keys` from this `Storage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/removeItem
pub fn Storage::remove_many(
  self : Storage,
  keys : ArrayView[String],
) -> Unit raise @JsRuntime.JsError {
  for k in keys {
    self.remove_item(k)
  }
}

///|
/// Read `key` via `safe_storage_get`, returning `default` when absent.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn safe_storage_get_or(key : String, default : String) -> String {
  match safe_storage_get(key) {
    Some(v) => v
    None => default
  }
}

///|
/// Return `true` when `key` is present via `safe_storage_get`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn safe_storage_has(key : String) -> Bool {
  safe_storage_get(key) is Some(_)
}

///|
/// Read `key` via `safe_storage_get` and parse strictly as a decimal `Int`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn safe_storage_get_int(key : String) -> Int32? {
  match safe_storage_get(key) {
    Some(v) => parse_int_strict(v)
    None => None
  }
}

///|
/// Store `value.to_string()` under `key` via `safe_storage_set`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn safe_storage_set_int(key : String, value : Int32) -> Unit {
  safe_storage_set(key, value.to_string())
}

///|
/// Read `key` via `safe_storage_get` and parse `"true"` / `"false"` as `Bool`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/getItem
pub fn safe_storage_get_bool(key : String) -> Bool? {
  match safe_storage_get(key) {
    Some(v) => parse_bool_strict(v)
    None => None
  }
}

///|
/// Store `"true"` or `"false"` under `key` via `safe_storage_set`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn safe_storage_set_bool(key : String, value : Bool) -> Unit {
  safe_storage_set(key, if value { "true" } else { "false" })
}

///|
/// Store every `(key, value)` pair from `pairs` via `safe_storage_set`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/setItem
pub fn safe_storage_set_many(pairs : ArrayView[(String, String)]) -> Unit {
  for pair in pairs {
    safe_storage_set(pair.0, pair.1)
  }
}

///|
/// Remove every key in `keys` via `safe_storage_remove`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Storage/removeItem
pub fn safe_storage_remove_many(keys : ArrayView[String]) -> Unit {
  for k in keys {
    safe_storage_remove(k)
  }
}

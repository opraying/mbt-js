///|
/// ECMA-429 / WinterTC globals that belong next to the runtime rather than
/// a generated package. Generated `Global` (phase 1) will re-export these.

///|
extern "js" fn ffi_atob(data : String) -> String =
  #| (data) => atob(data)

///|
/// Decode base64 ASCII (`atob`). Invalid input raises `JsError`.
pub fn atob(data : String) -> String raise JsError {
  from_any(try_sync(fn() { any(ffi_atob(data)) }))
}

///|
extern "js" fn ffi_btoa(data : String) -> String =
  #| (data) => btoa(data)

///|
/// Encode ASCII string to base64 (`btoa`). Non-Latin1 input raises `JsError`.
pub fn btoa(data : String) -> String raise JsError {
  from_any(try_sync(fn() { any(ffi_btoa(data)) }))
}

///|
pub extern "js" fn queue_microtask(cb : Any) -> Unit =
  #| (cb) => queueMicrotask(cb)

///|
extern "js" fn ffi_structured_clone(value : Any) -> Any =
  #| (value) => structuredClone(value)

///|
/// Deep-clone a JS value (`structuredClone`). Uncloneable values raise `JsError`.
pub fn structured_clone(value : Any) -> Any raise JsError {
  try_sync(fn() { ffi_structured_clone(value) })
}

///|
extern "js" fn ffi_set_timeout(cb : Any, ms : Int32) -> Int32 =
  #| (cb, ms) => {
  #|   const t = setTimeout(cb, ms);
  #|   if (typeof t === "number") {
  #|     if (Number.isInteger(t) && t > 0 && t <= 0x7fffffff) return t | 0;
  #|   } else {
  #|     const n = Number(t);
  #|     if (Number.isInteger(n) && n > 0 && n <= 0x7fffffff) return n | 0;
  #|   }
  #|   clearTimeout(t);
  #|   const g = globalThis;
  #|   const map = g.__mbt_timers || (g.__mbt_timers = new Map());
  #|   let id = ((g.__mbt_next_timer || 0) - 1) | 0;
  #|   if (id >= 0) id = -1;
  #|   g.__mbt_next_timer = id;
  #|   const wrapped = () => {
  #|     map.delete(id);
  #|     cb();
  #|   };
  #|   map.set(id, setTimeout(wrapped, ms));
  #|   return id;
  #| }

///|
pub fn set_timeout(cb : () -> Unit, ms : Int32) -> Int32 {
  ffi_set_timeout(from_fn0(cb), ms)
}

///|
pub extern "js" fn clear_timeout(id : Int32) -> Unit =
  #| (id) => {
  #|   if (id < 0) {
  #|     const map = globalThis.__mbt_timers;
  #|     if (map && map.has(id)) {
  #|       const t = map.get(id);
  #|       map.delete(id);
  #|       clearTimeout(t);
  #|       return;
  #|     }
  #|   }
  #|   clearTimeout(id);
  #| }

///|
extern "js" fn ffi_set_interval(cb : Any, ms : Int32) -> Int32 =
  #| (cb, ms) => {
  #|   const t = setInterval(cb, ms);
  #|   if (typeof t === "number") {
  #|     if (Number.isInteger(t) && t > 0 && t <= 0x7fffffff) return t | 0;
  #|   } else {
  #|     const n = Number(t);
  #|     if (Number.isInteger(n) && n > 0 && n <= 0x7fffffff) return n | 0;
  #|   }
  #|   const g = globalThis;
  #|   const map = g.__mbt_timers || (g.__mbt_timers = new Map());
  #|   let id = ((g.__mbt_next_timer || 0) - 1) | 0;
  #|   if (id >= 0) id = -1;
  #|   g.__mbt_next_timer = id;
  #|   map.set(id, t);
  #|   return id;
  #| }

///|
pub fn set_interval(cb : () -> Unit, ms : Int32) -> Int32 {
  ffi_set_interval(from_fn0(cb), ms)
}

///|
pub extern "js" fn clear_interval(id : Int32) -> Unit =
  #| (id) => {
  #|   if (id < 0) {
  #|     const map = globalThis.__mbt_timers;
  #|     if (map && map.has(id)) {
  #|       const t = map.get(id);
  #|       map.delete(id);
  #|       clearInterval(t);
  #|       return;
  #|     }
  #|   }
  #|   clearInterval(id);
  #| }

///|
pub extern "js" fn report_error(error : Any) -> Unit =
  #| (error) => (typeof reportError === "function" ? reportError(error) : undefined)

///|
pub extern "js" fn user_agent() -> String =
  #| () => (globalThis.navigator && globalThis.navigator.userAgent) || ""

///|
/// WinterTC `self` — the current global object. Named `host_self` because
/// `self` is the MoonBit method receiver.
pub extern "js" fn host_self() -> Any =
  #| () => (typeof self === "undefined" ? globalThis : self)

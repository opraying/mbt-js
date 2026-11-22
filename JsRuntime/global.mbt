///|
/// ECMA-429 / WinterTC globals that belong next to the runtime rather than
/// a generated package. Generated `Global` (phase 1) will re-export these.

///|
pub extern "js" fn atob(data : String) -> String =
  #| (data) => atob(data)

///|
pub extern "js" fn btoa(data : String) -> String =
  #| (data) => btoa(data)

///|
pub extern "js" fn queue_microtask(cb : Any) -> Unit =
  #| (cb) => queueMicrotask(cb)

///|
pub extern "js" fn structured_clone(value : Any) -> Any =
  #| (value) => structuredClone(value)

///|
extern "js" fn ffi_set_timeout(cb : Any, ms : Int) -> Int =
  #| (cb, ms) => setTimeout(cb, ms)

///|
pub fn set_timeout(cb : () -> Unit, ms : Int) -> Int {
  ffi_set_timeout(from_fn0(cb), ms)
}

///|
pub extern "js" fn clear_timeout(id : Int) -> Unit =
  #| (id) => clearTimeout(id)

///|
extern "js" fn ffi_set_interval(cb : Any, ms : Int) -> Int =
  #| (cb, ms) => setInterval(cb, ms)

///|
pub fn set_interval(cb : () -> Unit, ms : Int) -> Int {
  ffi_set_interval(from_fn0(cb), ms)
}

///|
pub extern "js" fn clear_interval(id : Int) -> Unit =
  #| (id) => clearInterval(id)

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

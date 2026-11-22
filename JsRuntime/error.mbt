///|
/// A JavaScript exception caught at the FFI boundary. Typed host APIs
/// raise this instead of leaking a raw throw into MoonBit.
///
/// `name` is the host error name (`TypeError`, `AbortError`,
/// `NotSupportedError`, …), `message` the host message and `value` the
/// thrown JavaScript value itself (an `Error`, a `DOMException`, or
/// whatever was thrown).
#derive(Eq, Debug)
pub(all) suberror JsError {
  Thrown(name~ : String, message~ : String, value~ : Any)
}

///|
pub extend JsError with Eq::{equal, not_equal}

///|
pub extend JsError with @debug.Debug::{to_repr}

///|
/// `"<name>: <message>"`, like `Error.prototype.toString`.
pub impl Show for JsError with output(self, logger) {
  let Thrown(name~, message~, ..) = self
  logger.write_string(name)
  if message != "" {
    logger.write_string(": ")
    logger.write_string(message)
  }
}

///|
pub extend JsError with Show::{output, to_string}

///|
extern "js" fn ffi_make_error(name : String, message : String) -> Any =
  #| (name, message) => {
  #|   if (typeof DOMException === "function" &&
  #|       !/^(Type|Range|Reference|Syntax|Eval|URI|Aggregate)?Error$/.test(name)) {
  #|     return new DOMException(message, name);
  #|   }
  #|   const C = globalThis[name];
  #|   if (typeof C === "function" && (C === Error || C.prototype instanceof Error)) {
  #|     return new C(message);
  #|   }
  #|   const e = new Error(message);
  #|   e.name = name;
  #|   return e;
  #| }

///|
/// A `JsError` raised from MoonBit code (feature guards, timeouts, …). The
/// carried `value` is a host `DOMException` (or an `Error` for the ECMAScript
/// error names), so `code()` matches what the host would report.
pub fn JsError::new(name : String, message : String) -> JsError {
  Thrown(name~, message~, value=ffi_make_error(name, message))
}

///|
extern "js" fn ffi_error_name(e : Any) -> String =
  #| (e) => (e != null && typeof e === "object" && e.name != null) ? String(e.name) : "Error"

///|
extern "js" fn ffi_error_message(e : Any) -> String =
  #| (e) => (e != null && e.message != null) ? String(e.message) : String(e)

///|
/// Classify a thrown / rejected JavaScript value.
pub fn JsError::from_js(value : Any) -> JsError {
  Thrown(name=ffi_error_name(value), message=ffi_error_message(value), value~)
}

///|
/// The host message (`Error.message`, or `String(e)` for non-errors).
pub fn JsError::message(self : JsError) -> String {
  let Thrown(message~, ..) = self
  message
}

///|
/// The host error name (`TypeError`, `AbortError`, `TimeoutError`, …).
pub fn JsError::name(self : JsError) -> String {
  let Thrown(name~, ..) = self
  name
}

///|
/// Cross-platform alias of `name()` (API_CONSISTENCY.md D4).
pub fn JsError::domain(self : JsError) -> String {
  self.name()
}

///|
extern "js" fn ffi_error_code(e : Any) -> Int =
  #| (e) => (e != null && typeof e.code === "number") ? (e.code | 0) : 0

///|
/// The legacy `DOMException.code` (e.g. 20 for `AbortError`), or 0 when the
/// thrown value carries no numeric code (Node's string `code` stays on
/// `value()`).
pub fn JsError::code(self : JsError) -> Int {
  let Thrown(value~, ..) = self
  ffi_error_code(value)
}

///|
/// The thrown JavaScript value.
pub fn JsError::value(self : JsError) -> Any {
  let Thrown(value~, ..) = self
  value
}

///|
extern "js" fn ffi_error_stack(e : Any) -> Any =
  #| (e) => (e != null && typeof e === "object" && typeof e.stack === "string") ? e.stack : undefined

///|
/// The `Error.stack` string if present on the thrown value.
pub fn JsError::stack(self : JsError) -> String? {
  let Thrown(value~, ..) = self
  identity_option(ffi_error_stack(value))
}

///|
extern "js" fn ffi_error_cause(e : Any) -> Any =
  #| (e) => (e != null && typeof e === "object" && "cause" in e) ? e.cause : undefined

///|
/// The `Error.cause` value if present on the thrown value (`None` when missing
/// or `null`/`undefined`).
pub fn JsError::cause(self : JsError) -> Any? {
  let Thrown(value~, ..) = self
  identity_option(ffi_error_cause(value))
}

///|
/// `TimeoutError` (`AbortSignal.timeout`, `with_timeout`).
pub fn JsError::is_timeout(self : JsError) -> Bool {
  self.name() == "TimeoutError"
}

///|
/// `AbortError`: an aborted signal, or the MoonBit task was cancelled.
pub fn JsError::is_cancelled(self : JsError) -> Bool {
  self.name() == "AbortError"
}

///|
/// `NotSupportedError` (feature guards of non-baseline packages, D9) or a
/// `ReferenceError` from a host global that does not exist.
pub fn JsError::is_unavailable(self : JsError) -> Bool {
  let n = self.name()
  n == "NotSupportedError" || n == "ReferenceError"
}

///|
extern "js" fn ffi_try_sync(op : () -> Any) -> Any =
  #| (op) => {
  #|   try {
  #|     return { ok: true, value: op() };
  #|   } catch (e) {
  #|     return { ok: false, error: e };
  #|   }
  #| }

///|
/// Run a JavaScript-facing thunk. Host throws become `raise JsError`.
pub fn try_sync(op : () -> Any) -> Any raise JsError {
  let boxed = ffi_try_sync(op)
  let ok : Bool = boxed.get("ok").cast()
  if ok {
    boxed.get("value")
  } else {
    raise JsError::from_js(boxed.get("error"))
  }
}

///|
pub extern "js" fn throw_error(msg : String) -> Unit =
  #| (msg) => { throw new Error(msg); }

///|
extern "js" fn ffi_throw_value(value : Any) -> Unit =
  #| (value) => { throw value; }

///|
/// Run a MoonBit thunk that may `raise`, turning the error into a JavaScript
/// `throw`. A `JsError` rethrows its original host value. Used when
/// exporting MoonBit functions to the host.
pub fn export_sync(op : () -> Any raise) -> Any {
  op() catch {
    e => {
      match e {
        Thrown(value~, ..) => ffi_throw_value(value)
        _ => throw_error(e.to_string())
      }
      undefined()
    }
  }
}

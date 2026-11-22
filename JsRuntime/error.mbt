///|
/// A JavaScript exception caught at the FFI boundary. Typed host APIs
/// raise this instead of leaking a raw throw into MoonBit.
#derive(Eq, Debug)
pub(all) suberror JsError {
  Thrown(message~ : String)
}

///|
pub extend JsError with Eq::{equal, not_equal}

///|
pub extend JsError with @debug.Debug::{to_repr}

///|
pub impl Show for JsError with output(self, logger) {
  match self {
    Thrown(message~) => logger.write_string(message)
  }
}

///|
pub extend JsError with Show::{output, to_string}

///|
/// The exception message (`Error.message`, or `String(e)`).
pub fn JsError::message(self : JsError) -> String {
  match self {
    Thrown(message~) => message
  }
}

///|
extern "js" fn ffi_try_sync(op : () -> Any) -> Any =
  #| (op) => {
  #|   try {
  #|     return { ok: true, value: op() };
  #|   } catch (e) {
  #|     var msg = (e && e.message != null) ? String(e.message) : String(e);
  #|     return { ok: false, message: msg };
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
    let msg : String = boxed.get("message").cast()
    raise JsError::Thrown(message=msg)
  }
}

///|
pub extern "js" fn throw_error(msg : String) -> Unit =
  #| (msg) => { throw new Error(msg); }

///|
/// Run a MoonBit thunk that may `raise`, turning the error into a JavaScript
/// `throw`. Used when exporting MoonBit functions to the host.
pub fn[E : Show + Error] export_sync(op : () -> Any raise E) -> Any {
  op() catch {
    e => {
      throw_error(Show::to_string(e))
      undefined()
    }
  }
}

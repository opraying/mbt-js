///|
/// Copy a Node `Buffer` (or `Uint8Array`) into immutable MoonBit `Bytes`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/buffer.html
pub fn to_bytes(buf : @JsRuntime.Any) -> Bytes raise @JsRuntime.JsError {
  ignore(is_encoding("utf8"))
  @JsRuntime.bytes_from_uint8_array(buf)
}

///|
/// Decode a Node `Buffer` using `buf.toString(encoding?)`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/buffer.html
pub fn to_string(
  buf : @JsRuntime.Any,
  encoding? : String,
) -> String raise @JsRuntime.JsError {
  ignore(is_encoding("utf8"))
  @JsRuntime.try_sync(fn() {
    match encoding {
      None => buf.call("toString", [])
      Some(enc) => buf.call("toString", [@JsRuntime.any(enc)])
    }
  }).cast()
}

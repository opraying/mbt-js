///|
/// - **Overlay**: stdlib-traits
/// Copy a Node `Buffer` (or `Uint8Array`) into immutable MoonBit `Bytes`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/buffer.html
pub fn[T : @JsRuntime.JsValue] to_bytes(
  buf : T,
) -> Bytes raise @JsRuntime.JsError {
  ignore(is_encoding("utf8"))
  @JsRuntime.bytes_from_uint8_array(buf.as_any())
}

///|
/// Decode a Node `Buffer` using `buf.toString(encoding?)`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/buffer.html
pub fn[T : @JsRuntime.JsValue] to_string(
  buf : T,
  encoding? : String,
) -> String raise @JsRuntime.JsError {
  ignore(is_encoding("utf8"))
  let raw = buf.as_any()
  @JsRuntime.try_sync(fn() {
    match encoding {
      None => raw.call("toString", [])
      Some(enc) => raw.call("toString", [@JsRuntime.any(enc)])
    }
  }).cast()
}

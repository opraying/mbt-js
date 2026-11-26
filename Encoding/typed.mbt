///|
/// - **Overlay**: builder-values
/// Result of `TextEncoder.prototype.encodeInto()`.
pub(all) struct EncodeIntoResult {
  read : Int32
  written : Int32
}

///|
/// Encode `source` into `destination`, returning `{ read, written }`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/TextEncoder/encodeInto
pub fn TextEncoder::encode_into_stats(
  self : TextEncoder,
  source : String,
  destination : FixedArray[Byte],
) -> EncodeIntoResult raise @JsRuntime.JsError {
  let raw = self.encode_into(source, destination)
  { read: raw.read().to_int(), written: raw.written().to_int(), }
}

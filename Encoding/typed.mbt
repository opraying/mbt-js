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
  let packed = @JsRuntime.text_encoder_encode_into_packed(
    self.as_any(),
    source,
    destination,
  )
  let read = (packed.reinterpret_as_uint64() >> 32).to_int()
  let written = (packed & 0xffff_ffffL).to_int()
  { read, written, }
}

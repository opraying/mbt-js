///|
/// Allocate `len` cryptographically random bytes as an immutable `Bytes`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Crypto/getRandomValues
pub fn Crypto::random_bytes(
  self : Crypto,
  len : Int,
) -> Bytes raise @JsRuntime.JsError {
  let buf = FixedArray::make(len, b'\x00')
  ignore(self.get_random_values(buf))
  @JsRuntime.bytes_from_fixed_array(buf)
}

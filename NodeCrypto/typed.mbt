///|
/// Update this `Hash` / `Hmac` with binary `Bytes`.
/// Docs: https://nodejs.org/api/crypto.html
pub fn Hash::update_bytes(
  self : Hash,
  data : Bytes,
) -> Hash raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      self.as_any().call("update", [@JsRuntime.bytes_to_uint8_array(data)])
    }),
  )
}

///|
/// Encrypt `data` with this `Cipheriv` and return the resulting ciphertext bytes.
/// Docs: https://nodejs.org/api/crypto.html
pub fn Cipheriv::update_bytes(
  self : Cipheriv,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  let out = @JsRuntime.try_sync(fn() {
    self.as_any().call("update", [@JsRuntime.bytes_to_uint8_array(data)])
  })
  @JsRuntime.bytes_from_uint8_array(out)
}

///|
/// Finalize encryption on this `Cipheriv` and return any remaining bytes.
/// Docs: https://nodejs.org/api/crypto.html
pub fn Cipheriv::final_bytes(
  self : Cipheriv,
) -> Bytes raise @JsRuntime.JsError {
  let out = @JsRuntime.try_sync(fn() { self.as_any().call("final", []) })
  @JsRuntime.bytes_from_uint8_array(out)
}

///|
/// Decrypt `data` with this `Decipheriv` and return the resulting plaintext bytes.
/// Docs: https://nodejs.org/api/crypto.html
pub fn Decipheriv::update_bytes(
  self : Decipheriv,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  let out = @JsRuntime.try_sync(fn() {
    self.as_any().call("update", [@JsRuntime.bytes_to_uint8_array(data)])
  })
  @JsRuntime.bytes_from_uint8_array(out)
}

///|
/// Finalize decryption on this `Decipheriv` (verifying any auth tag) and
/// return any remaining plaintext bytes.
/// Docs: https://nodejs.org/api/crypto.html
pub fn Decipheriv::final_bytes(
  self : Decipheriv,
) -> Bytes raise @JsRuntime.JsError {
  let out = @JsRuntime.try_sync(fn() { self.as_any().call("final", []) })
  @JsRuntime.bytes_from_uint8_array(out)
}

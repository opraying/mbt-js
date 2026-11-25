///|
/// - **Overlay**: builder-values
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

///|
/// SPKI + PKCS#8 PEM-encoded asymmetric key pair returned by `generate_ed25519_key_pair_pem`.
/// Docs: https://nodejs.org/api/crypto.html#cryptogeneratekeypairsynctype-options
#derive(Eq)
pub(all) struct PemKeyPair {
  public_key : String
  private_key : String
}

///|
pub extend PemKeyPair with Eq::{equal, not_equal}

///|
pub impl Show for PemKeyPair with fn output(self, logger) {
  logger.write_string(
    "PemKeyPair(public=\{self.public_key.length()}B, private=\{self.private_key.length()}B)",
  )
}

///|
pub extend PemKeyPair with Show::{to_string, output}

///|
/// Generate an Ed25519 key pair encoded as SPKI public PEM and PKCS#8 private PEM.
/// Docs: https://nodejs.org/api/crypto.html#cryptogeneratekeypairsynctype-options
pub fn generate_ed25519_key_pair_pem() -> PemKeyPair raise @JsRuntime.JsError {
  let pub_enc = @JsRuntime.new_object()
  pub_enc.set("type", @JsRuntime.any("spki"))
  pub_enc.set("format", @JsRuntime.any("pem"))
  let priv_enc = @JsRuntime.new_object()
  priv_enc.set("type", @JsRuntime.any("pkcs8"))
  priv_enc.set("format", @JsRuntime.any("pem"))
  let opts = @JsRuntime.new_object()
  opts.set("publicKeyEncoding", pub_enc)
  opts.set("privateKeyEncoding", priv_enc)
  let pair = generate_key_pair_sync("ed25519", options=opts)
  let public_key : String = pair.get("publicKey").cast()
  let private_key : String = pair.get("privateKey").cast()
  { public_key, private_key }
}

///|
/// Generate an EC key pair (default `prime256v1` / P-256) encoded as SPKI public
/// PEM and PKCS#8 private PEM.
/// Docs: https://nodejs.org/api/crypto.html#cryptogeneratekeypairsynctype-options
pub fn generate_ec_key_pair_pem(
  named_curve? : String = "prime256v1",
) -> PemKeyPair raise @JsRuntime.JsError {
  let pub_enc = @JsRuntime.new_object()
  pub_enc.set("type", @JsRuntime.any("spki"))
  pub_enc.set("format", @JsRuntime.any("pem"))
  let priv_enc = @JsRuntime.new_object()
  priv_enc.set("type", @JsRuntime.any("pkcs8"))
  priv_enc.set("format", @JsRuntime.any("pem"))
  let opts = @JsRuntime.new_object()
  opts.set("namedCurve", @JsRuntime.any(named_curve))
  opts.set("publicKeyEncoding", pub_enc)
  opts.set("privateKeyEncoding", priv_enc)
  let pair = generate_key_pair_sync("ec", options=opts)
  let public_key : String = pair.get("publicKey").cast()
  let private_key : String = pair.get("privateKey").cast()
  { public_key, private_key }
}

///|
/// One-shot sign `data` with a PEM-encoded private key (pass `algorithm=None` for Ed25519/Ed448).
/// Docs: https://nodejs.org/api/crypto.html#cryptosignalgorithm-data-key-callback
pub fn sign_pem(
  data : Bytes,
  private_key_pem : String,
  algorithm? : String,
) -> Bytes raise @JsRuntime.JsError {
  sign_one_shot(algorithm?=algorithm, data, @JsRuntime.any(private_key_pem))
}

///|
/// One-shot verify `signature` over `data` with a PEM-encoded public key (pass `algorithm=None` for Ed25519/Ed448).
/// Docs: https://nodejs.org/api/crypto.html#cryptoverifyalgorithm-data-key-signature-callback
pub fn verify_pem(
  data : Bytes,
  public_key_pem : String,
  signature : Bytes,
  algorithm? : String,
) -> Bool raise @JsRuntime.JsError {
  verify_one_shot(
    algorithm?=algorithm,
    data,
    @JsRuntime.any(public_key_pem),
    signature,
  )
}

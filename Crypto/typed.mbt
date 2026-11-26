///|
/// - **Overlay**: raii-async
/// Allocate `len` cryptographically random bytes as an immutable `Bytes`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Crypto/getRandomValues
pub fn Crypto::random_bytes(
  self : Crypto,
  len : Int32,
) -> Bytes raise @JsRuntime.JsError {
  let buf = FixedArray::make(len, b'\x00')
  ignore(self.get_random_values(buf))
  @JsRuntime.bytes_from_fixed_array(buf)
}

///|
async fn subtle_digest(
  algo : String,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  crypto().subtle().digest(algo, data)
}

///|
async fn subtle_hmac(
  hash : String,
  key : Bytes,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  let algo = @JsRuntime.from_entries([
    ("name", @JsRuntime.any("HMAC")),
    ("hash", @JsRuntime.any(hash)),
  ])
  let subtle = crypto().subtle()
  let crypto_key = subtle.import_key(
    "raw",
    @JsRuntime.any(key),
    AlgorithmIdentifier::Raw(algo),
    false,
    ["sign"],
  )
  subtle.sign("HMAC", crypto_key, data)
}

///|
fn aes_gcm_params(iv : Bytes, aad : Bytes, tag_bits : Int32) -> @JsRuntime.Any {
  let params = @JsRuntime.from_entries([
    ("name", @JsRuntime.any("AES-GCM")),
    ("iv", @JsRuntime.any(iv)),
    ("tagLength", @JsRuntime.any(tag_bits)),
  ])
  if aad.length() > 0 {
    params.set("additionalData", @JsRuntime.any(aad))
  }
  params
}

///|
/// Compute the SHA-1 digest of `data` via `crypto.subtle.digest("SHA-1", data)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/digest
pub async fn sha1(data : Bytes) -> Bytes raise @JsRuntime.JsError {
  subtle_digest("SHA-1", data)
}

///|
/// Compute the SHA-256 digest of `data` via `crypto.subtle.digest("SHA-256", data)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/digest
pub async fn sha256(data : Bytes) -> Bytes raise @JsRuntime.JsError {
  subtle_digest("SHA-256", data)
}

///|
/// Compute the SHA-384 digest of `data` via `crypto.subtle.digest("SHA-384", data)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/digest
pub async fn sha384(data : Bytes) -> Bytes raise @JsRuntime.JsError {
  subtle_digest("SHA-384", data)
}

///|
/// Compute the SHA-512 digest of `data` via `crypto.subtle.digest("SHA-512", data)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/digest
pub async fn sha512(data : Bytes) -> Bytes raise @JsRuntime.JsError {
  subtle_digest("SHA-512", data)
}

///|
/// Compute HMAC-SHA-1 of `data` with `key` via `crypto.subtle`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/sign
pub async fn hmac_sha1(
  key : Bytes,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  subtle_hmac("SHA-1", key, data)
}

///|
/// Compute HMAC-SHA-256 of `data` with `key` via `crypto.subtle`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/sign
pub async fn hmac_sha256(
  key : Bytes,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  subtle_hmac("SHA-256", key, data)
}

///|
/// Compute HMAC-SHA-384 of `data` with `key` via `crypto.subtle`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/sign
pub async fn hmac_sha384(
  key : Bytes,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  subtle_hmac("SHA-384", key, data)
}

///|
/// Compute HMAC-SHA-512 of `data` with `key` via `crypto.subtle`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/sign
pub async fn hmac_sha512(
  key : Bytes,
  data : Bytes,
) -> Bytes raise @JsRuntime.JsError {
  subtle_hmac("SHA-512", key, data)
}

///|
/// Derive `key_len` bytes using PBKDF2-HMAC-SHA-256 via `crypto.subtle.deriveBits`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/deriveBits
pub async fn pbkdf2_hmac_sha256(
  password : Bytes,
  salt : Bytes,
  iterations : Int32,
  key_len : Int32,
) -> Bytes raise @JsRuntime.JsError {
  if key_len < 0 {
    raise @JsRuntime.JsError::new("RangeError", "key_len must be non-negative")
  }
  let subtle = crypto().subtle()
  let base_key = subtle.import_key(
    "raw",
    @JsRuntime.any(password),
    AlgorithmIdentifier::Raw(
      @JsRuntime.from_entries([("name", @JsRuntime.any("PBKDF2"))]),
    ),
    false,
    ["deriveBits"],
  )
  let params = @JsRuntime.from_entries([
    ("name", @JsRuntime.any("PBKDF2")),
    ("salt", @JsRuntime.any(salt)),
    ("iterations", @JsRuntime.any(iterations)),
    ("hash", @JsRuntime.any("SHA-256")),
  ])
  subtle.derive_bits(
    AlgorithmIdentifier::Raw(params),
    base_key,
    length=key_len * 8,
  )
}

///|
/// Encrypt `plaintext` with AES-GCM via `crypto.subtle.encrypt` (returning
/// `ciphertext || tag`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/encrypt
pub async fn aes_gcm_encrypt(
  key : Bytes,
  iv : Bytes,
  plaintext : Bytes,
  aad~ : Bytes = b"",
  tag_bits~ : Int32 = 128,
) -> Bytes raise @JsRuntime.JsError {
  let subtle = crypto().subtle()
  let crypto_key = subtle.import_key(
    "raw",
    @JsRuntime.any(key),
    AlgorithmIdentifier::Raw(
      @JsRuntime.from_entries([("name", @JsRuntime.any("AES-GCM"))]),
    ),
    false,
    ["encrypt"],
  )
  subtle.encrypt(
    AlgorithmIdentifier::Raw(aes_gcm_params(iv, aad, tag_bits)),
    crypto_key,
    plaintext,
  )
}

///|
/// Decrypt `ciphertext_and_tag` with AES-GCM via `crypto.subtle.decrypt`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/decrypt
pub async fn aes_gcm_decrypt(
  key : Bytes,
  iv : Bytes,
  ciphertext_and_tag : Bytes,
  aad~ : Bytes = b"",
  tag_bits~ : Int32 = 128,
) -> Bytes raise @JsRuntime.JsError {
  let subtle = crypto().subtle()
  let crypto_key = subtle.import_key(
    "raw",
    @JsRuntime.any(key),
    AlgorithmIdentifier::Raw(
      @JsRuntime.from_entries([("name", @JsRuntime.any("AES-GCM"))]),
    ),
    false,
    ["decrypt"],
  )
  subtle.decrypt(
    AlgorithmIdentifier::Raw(aes_gcm_params(iv, aad, tag_bits)),
    crypto_key,
    ciphertext_and_tag,
  )
}

///|
fn global_crypto() -> @Crypto.Crypto {
  @Crypto.crypto()
}

///|
test "random_uuid length 36 contains hyphen" {
  let uuid = try {
    Some(global_crypto().random_uuid())
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => {
      ignore(message)
      None
    }
  }
  // randomUUID requires a secure context on some hosts
  match uuid {
    Some(s) => {
      assert_eq(s.length(), 36)
      inspect(s.contains("-"), content="true")
    }
    None => ()
  }
}

///|
test "get_random_values fills 16 bytes" {
  let buf = FixedArray::make(16, b'\x00')
  let filled = global_crypto().get_random_values(buf)
  assert_eq(filled.length(), 16)
  let mut nonzero = false
  for i in 0..<filled.length() {
    if filled[i].to_int() != 0 {
      nonzero = true
    }
  }
  inspect(nonzero, content="true")
}

///|
test "random_bytes returns immutable Bytes" {
  let rb = global_crypto().random_bytes(16)
  assert_eq(rb.length(), 16)
}

///|
async test "subtle digest sha-256" {
  let data = b"hi"
  let hash = global_crypto()
    .subtle()
    .digest("SHA-256", data)
  assert_eq(hash.length(), 32)
}

///|
async test "generate_key import_key export_key" {
  let algo = @Crypto.AlgorithmIdentifier::Raw(
    @JsRuntime.json_parse("{\"name\":\"AES-GCM\",\"length\":256}"),
  )
  let gen = global_crypto()
    .subtle()
    .generate_key(algo, true, ["encrypt", "decrypt"])
  let key = gen.as_key().unwrap()
  let raw = global_crypto().subtle().export_key("raw", key)
  ignore(
    global_crypto()
    .subtle()
    .import_key("raw", raw, algo, true, ["encrypt", "decrypt"]),
  )
}

///|
async test "hmac sign verify" {
  let algo = @Crypto.AlgorithmIdentifier::Raw(
    @JsRuntime.json_parse("{\"name\":\"HMAC\",\"hash\":\"SHA-256\"}"),
  )
  let gen = global_crypto()
    .subtle()
    .generate_key(algo, true, ["sign", "verify"])
  let key = gen.as_key().unwrap()
  let data = b"mbt-js"
  let sig = global_crypto().subtle().sign(algo, key, data)
  assert_true(sig.length() > 0)
  assert_eq(global_crypto().subtle().verify(algo, key, sig, data), true)
}

///|
async test "aes-gcm encrypt decrypt" {
  let algo = @Crypto.AlgorithmIdentifier::Raw(
    @JsRuntime.json_parse("{\"name\":\"AES-GCM\",\"length\":256}"),
  )
  let gen = global_crypto()
    .subtle()
    .generate_key(algo, true, ["encrypt", "decrypt"])
  let key = gen.as_key().unwrap()
  let iv = global_crypto().random_bytes(12)
  let raw_params = @JsRuntime.json_parse("{\"name\":\"AES-GCM\"}")
  raw_params.set("iv", @JsRuntime.any(iv))
  let params = @Crypto.AlgorithmIdentifier::Raw(raw_params)
  let data = b"mbt-js"
  let ct = global_crypto().subtle().encrypt(params, key, data)
  assert_true(ct.length() > 0)
  let pt = global_crypto().subtle().decrypt(params, key, ct)
  assert_eq(pt.length(), data.length())
}

///|
fn bytes_to_hex(bs : Bytes) -> String {
  let digits = "0123456789abcdef"
  let buf = StringBuilder()
  for i in 0..<bs.length() {
    let b = bs[i].to_int()
    buf.write_char(digits[(b >> 4) & 0x0f].to_int().unsafe_to_char())
    buf.write_char(digits[b & 0x0f].to_int().unsafe_to_char())
  }
  buf.to_string()
}

///|
async test "sha1, sha256, sha384, sha512 NIST test vectors" {
  assert_eq(
    bytes_to_hex(@Crypto.sha1(b"")),
    "da39a3ee5e6b4b0d3255bfef95601890afd80709",
  )
  assert_eq(
    bytes_to_hex(@Crypto.sha1(b"abc")),
    "a9993e364706816aba3e25717850c26c9cd0d89d",
  )
  assert_eq(
    bytes_to_hex(@Crypto.sha256(b"")),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  )
  assert_eq(
    bytes_to_hex(@Crypto.sha256(b"abc")),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
  assert_eq(
    bytes_to_hex(@Crypto.sha384(b"abc")),
    "cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed8086072ba1e7cc2358baeca134c825a7",
  )
  assert_eq(
    bytes_to_hex(@Crypto.sha512(b"abc")),
    "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f",
  )
}

///|
async test "hmac_sha1, hmac_sha256, hmac_sha384, hmac_sha512 RFC 2202/4231 vectors" {
  let key = b"Jefe"
  let data = b"what do ya want for nothing?"
  assert_eq(
    bytes_to_hex(@Crypto.hmac_sha1(key, data)),
    "effcdf6ae5eb2fa2d27416d5f184df9c259a7c79",
  )
  assert_eq(
    bytes_to_hex(@Crypto.hmac_sha256(key, data)),
    "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843",
  )
  assert_eq(
    bytes_to_hex(@Crypto.hmac_sha384(key, data)),
    "af45d2e376484031617f78d2b58a6b1b9c7ef464f5a01b47e42ec3736322445e8e2240ca5e69e2c78b3239ecfab21649",
  )
  assert_eq(
    bytes_to_hex(@Crypto.hmac_sha512(key, data)),
    "164b7a7bfcf819e2e395fbe73b56e0a387bd64222e831fd610270cd7ea2505549758bf75c05a994a6d034f65f8f0e6fdcaeab1a34d4a6b4b636e070a38bce737",
  )
}

///|
async test "pbkdf2_hmac_sha256 RFC 6070 / NIST vector and aes_gcm_encrypt/decrypt" {
  let dk1 = @Crypto.pbkdf2_hmac_sha256(b"password", b"salt", 1, 32)
  assert_eq(
    bytes_to_hex(dk1),
    "120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b",
  )
  let dk2 = @Crypto.pbkdf2_hmac_sha256(b"password", b"salt", 2, 32)
  assert_eq(
    bytes_to_hex(dk2),
    "ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43",
  )

  // AES-128-GCM zero-key/zero-iv/empty-plaintext known tag vector
  let zero_key = Bytes::make(16, b'\x00')
  let zero_iv = Bytes::make(12, b'\x00')
  let empty_ct = @Crypto.aes_gcm_encrypt(zero_key, zero_iv, b"")
  assert_eq(bytes_to_hex(empty_ct), "58e2fccefa7e3061367f1d57a4e7455a")
  assert_eq(@Crypto.aes_gcm_decrypt(zero_key, zero_iv, empty_ct), b"")

  // AES-256-GCM round-trip with AAD + tampered AAD rejection
  let aes_key = @Crypto.sha256(b"secret-key")
  let iv = b"123456789012"
  let pt = b"hello aes-gcm world"
  let aad = b"header-v1"
  let ct = @Crypto.aes_gcm_encrypt(aes_key, iv, pt, aad~)
  assert_eq(@Crypto.aes_gcm_decrypt(aes_key, iv, ct, aad~), pt)

  let bad_aad = try {
    ignore(@Crypto.aes_gcm_decrypt(aes_key, iv, ct, aad=b"wrong"))
    false
  } catch {
    _ => true
  }
  assert_true(bad_aad)
}


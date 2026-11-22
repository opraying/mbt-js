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
    .digest(@JsRuntime.any("SHA-256"), data)
  assert_eq(hash.length(), 32)
}

///|
async test "generate_key import_key export_key" {
  let algo = @JsRuntime.json_parse("{\"name\":\"AES-GCM\",\"length\":256}")
  let key_any = global_crypto()
    .subtle()
    .generate_key(algo, true, ["encrypt", "decrypt"])
  let key : @Crypto.CryptoKey = @JsRuntime.from_any(key_any)
  let raw = global_crypto().subtle().export_key("raw", key)
  ignore(
    global_crypto()
    .subtle()
    .import_key("raw", raw, algo, true, ["encrypt", "decrypt"]),
  )
}

///|
async test "hmac sign verify" {
  let algo = @JsRuntime.json_parse("{\"name\":\"HMAC\",\"hash\":\"SHA-256\"}")
  let key_any = global_crypto()
    .subtle()
    .generate_key(algo, true, ["sign", "verify"])
  let key : @Crypto.CryptoKey = @JsRuntime.from_any(key_any)
  let data = b"mbt-js"
  let sig = global_crypto().subtle().sign(algo, key, data)
  assert_true(sig.length() > 0)
  assert_eq(global_crypto().subtle().verify(algo, key, sig, data), true)
}

///|
async test "aes-gcm encrypt decrypt" {
  let algo = @JsRuntime.json_parse("{\"name\":\"AES-GCM\",\"length\":256}")
  let key_any = global_crypto()
    .subtle()
    .generate_key(algo, true, ["encrypt", "decrypt"])
  let key : @Crypto.CryptoKey = @JsRuntime.from_any(key_any)
  let iv = global_crypto().random_bytes(12)
  let params = @JsRuntime.json_parse("{\"name\":\"AES-GCM\"}")
  params.set("iv", @JsRuntime.any(iv))
  let data = b"mbt-js"
  let ct = global_crypto().subtle().encrypt(params, key, data)
  assert_true(ct.length() > 0)
  let pt = global_crypto().subtle().decrypt(params, key, ct)
  assert_eq(pt.length(), data.length())
}


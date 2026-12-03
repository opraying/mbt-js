///|
extern "js" fn test_is_plain_tight_uint8array(bytes : Bytes) -> Bool =
  #| (bytes) =>
  #|   bytes instanceof Uint8Array &&
  #|   bytes.constructor === Uint8Array &&
  #|   bytes.buffer.byteLength === bytes.byteLength &&
  #|   bytes.byteOffset === 0

///|
test "random_uuid and random_bytes" {
  let id = @NodeCrypto.random_uuid()
  assert_eq(id.length(), 36)
  let bytes = @NodeCrypto.random_bytes(8)
  assert_eq(bytes.length(), 8)
  assert_true(test_is_plain_tight_uint8array(bytes))
}

///|
test "create_hash and create_hmac digest" {
  let h = @NodeCrypto.create_hash("sha256")
  ignore(h.update("mbt-js"))
  assert_true(h.digest().length() > 0)
  let mac = @NodeCrypto.create_hmac("sha256", "key")
  ignore(mac.update("mbt-js"))
  assert_true(mac.digest().length() > 0)
}

///|
test "pbkdf2_sync derives key bytes" {
  let key = @NodeCrypto.pbkdf2_sync("pass", "salt", 1, 16, "sha256")
  assert_eq(key.length(), 16)
  let a = @NodeCrypto.random_bytes(8)
  assert_eq(@NodeCrypto.timing_safe_equal(a, a), true)
  let sk = @NodeCrypto.scrypt_sync("pass", "salt", 16)
  assert_eq(sk.length(), 16)
  ignore(@NodeCrypto.random_int(10))
  assert_true(@NodeCrypto.get_hashes().length() > 0)
  assert_true(@NodeCrypto.get_ciphers().length() > 0)
  let buf = FixedArray::make(8, b'\x00')
  let filled = @NodeCrypto.random_fill_sync(buf)
  assert_eq(filled.length(), 8)
  let mut any_nz = false
  for i in 0..<8 {
    if buf[i] != b'\x00' {
      any_nz = true
    }
  }
  assert_true(any_nz)
}

///|
test "Hash::update_bytes and create_hmac_bytes" {
  let h = @NodeCrypto.create_hash("sha256")
  ignore(h.update_bytes(b"mbt-js"))
  assert_eq(h.digest().length(), 32)
  let mac = @NodeCrypto.create_hmac_bytes("sha256", b"secret-key")
  ignore(mac.update_bytes(b"mbt-js"))
  assert_eq(mac.digest().length(), 32)
}

///|
test "AES-256-GCM encrypt and decrypt round-trip" {
  let key = @NodeCrypto.random_bytes(32)
  let iv = @NodeCrypto.random_bytes(12)
  let aad = b"header-aad"
  let plain = b"hello aes-256-gcm!"
  let enc = @NodeCrypto.create_cipheriv("aes-256-gcm", key, iv)
  ignore(enc.set_aad(aad))
  let ct1 = enc.update_bytes(plain)
  let ct2 = enc.final_bytes()
  let ct = @JsRuntime.concat_bytes([ct1, ct2])
  let tag = enc.get_auth_tag()
  assert_eq(tag.length(), 16)
  let dec = @NodeCrypto.create_decipheriv("aes-256-gcm", key, iv)
  ignore(dec.set_aad(aad))
  ignore(dec.set_auth_tag(tag))
  let pt1 = dec.update_bytes(ct)
  let pt2 = dec.final_bytes()
  assert_eq(@JsRuntime.concat_bytes([pt1, pt2]), plain)
}

///|
test "Ed25519 generate_key_pair_sync, sign_one_shot, verify_one_shot" {
  let pair = @NodeCrypto.generate_key_pair_sync("ed25519")
  let pub_key = pair["publicKey"]
  let priv_key = pair["privateKey"]
  let msg = b"signed-payload"
  let sig = @NodeCrypto.sign_one_shot(msg, priv_key)
  assert_true(@NodeCrypto.verify_one_shot(msg, pub_key, sig))
  assert_false(@NodeCrypto.verify_one_shot(b"tampered", pub_key, sig))
}

///|
test "Ed25519 PEM helpers generate_ed25519_key_pair_pem, sign_pem, verify_pem" {
  let kp = @NodeCrypto.generate_ed25519_key_pair_pem()
  assert_true(kp.public_key.contains("BEGIN PUBLIC KEY"))
  assert_true(kp.private_key.contains("BEGIN PRIVATE KEY"))
  let msg = b"holt-runtime-release-v3"
  let sig = @NodeCrypto.sign_pem(msg, kp.private_key)
  assert_eq(sig.length(), 64)
  assert_true(@NodeCrypto.verify_pem(msg, kp.public_key, sig))
  assert_false(@NodeCrypto.verify_pem(b"tampered", kp.public_key, sig))
}

///|
test "EC P-256 PEM helper generate_ec_key_pair_pem sign/verify round-trip" {
  let kp = @NodeCrypto.generate_ec_key_pair_pem()
  assert_true(kp.public_key.contains("BEGIN PUBLIC KEY"))
  assert_true(kp.private_key.contains("BEGIN PRIVATE KEY"))
  let msg = b"es256-jwt-payload"
  let sig = @NodeCrypto.sign_pem(msg, kp.private_key, algorithm="sha256")
  assert_true(sig.length() > 0)
  assert_true(
    @NodeCrypto.verify_pem(msg, kp.public_key, sig, algorithm="sha256"),
  )
  assert_false(
    @NodeCrypto.verify_pem(b"tampered", kp.public_key, sig, algorithm="sha256"),
  )
}

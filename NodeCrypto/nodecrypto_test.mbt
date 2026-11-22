///|
test "random_uuid and random_bytes" {
  let id = @NodeCrypto.random_uuid()
  assert_eq(id.length(), 36)
  let bytes = @NodeCrypto.random_bytes(8)
  assert_eq(bytes.length(), 8)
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

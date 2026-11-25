///|
test "BunFfi pointer, memory read, and feature guard" {
  if !@BunFfi.is_available() {
    let unavailable = try {
      ignore(@BunFfi.suffix())
      false
    } catch {
      e => e.is_unavailable()
    }
    assert_true(unavailable)
    return
  }
  let sfx = @BunFfi.suffix()
  assert_true(sfx == "dylib" || sfx == "so" || sfx == "dll")
  let view = @ArrayBuffer.Int32Array::from_array([42, 7])
  let p = @BunFfi.ptr(view)
  assert_true(p != 0.0)
  assert_eq(@BunFfi.read_u8(p), 42)
  assert_eq(@BunFfi.read_i32(p), 42)
  assert_eq(@BunFfi.read_i32(p, byte_offset=4.0), 7)
  assert_eq(@BunFfi.read_i64(p), 30064771114L)
  assert_eq(@BunFfi.read_u64(p), 30064771114L)
  let copied = @BunFfi.to_buffer(p, byte_offset=0.0, byte_length=4.0)
  assert_eq(copied, b"\x2a\x00\x00\x00")
  view[0] = 99
  assert_eq(@BunFfi.read_i32(p), 99)
  // `to_buffer` returns an immutable copy rather than aliasing mutated memory.
  assert_eq(copied, b"\x2a\x00\x00\x00")
}

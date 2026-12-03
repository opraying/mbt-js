///|
test "buffer from string is a buffer" {
  let buf = @NodeBuffer.from("hi")
  assert_eq(@NodeBuffer.is_buffer(buf), true)
  assert_eq(@NodeBuffer.is_buffer(@JsRuntime.any("hi")), false)
}

///|
test "alloc and byte_length" {
  ignore(@NodeBuffer.alloc(4))
  assert_eq(@NodeBuffer.byte_length("hi"), 2)
  ignore(@NodeBuffer.concat(@JsRuntime.json_parse("[]")))
  ignore(@NodeBuffer.alloc_unsafe(4))
  assert_eq(@NodeBuffer.is_encoding("utf8"), true)
}

///|
test "from_bytes, to_bytes, from_string, to_string" {
  let b1 = @NodeBuffer.from_bytes(b"hello")
  assert_eq(@NodeBuffer.is_buffer(b1), true)
  assert_eq(@NodeBuffer.to_bytes(b1), b"hello")
  assert_eq(@NodeBuffer.to_string(b1), "hello")
  let b2 = @NodeBuffer.from_string("6869", encoding="hex")
  assert_eq(@NodeBuffer.to_bytes(b2), b"hi")
  assert_eq(@NodeBuffer.to_string(b2, encoding="hex"), "6869")
}

///|
extern "js" fn test_mutate_buffer_byte(
  buf : @JsRuntime.Any,
  idx : Int32,
  val : Int32,
) -> Unit =
  #| (buf, idx, val) => { buf[idx] = val; }

///|
extern "js" fn test_bytes_is_plain_tight_uint8array(bytes : Bytes) -> Bool =
  #| (bytes) =>
  #|   bytes instanceof Uint8Array &&
  #|   bytes.constructor === Uint8Array &&
  #|   bytes.buffer.byteLength === bytes.byteLength &&
  #|   bytes.byteOffset === 0

///|
test "mutating Node Buffer after to_bytes or bytes_from_uint8_array does not mutate Bytes or pin slab" {
  let src = @NodeBuffer.from("abcdef")
  let copied1 = @NodeBuffer.to_bytes(src)
  let copied2 = @JsRuntime.bytes_from_uint8_array(src.as_any())
  assert_eq(copied1, b"abcdef")
  assert_eq(copied2, b"abcdef")
  assert_true(test_bytes_is_plain_tight_uint8array(copied1))
  assert_true(test_bytes_is_plain_tight_uint8array(copied2))

  // Mutate the source Node Buffer in place; immutable MoonBit Bytes must remain unchanged.
  test_mutate_buffer_byte(src.as_any(), 0, 0x58)
  test_mutate_buffer_byte(src.as_any(), 5, 0x59)
  assert_eq(copied1, b"abcdef")
  assert_eq(copied2, b"abcdef")
}

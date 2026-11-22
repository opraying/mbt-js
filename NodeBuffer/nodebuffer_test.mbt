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

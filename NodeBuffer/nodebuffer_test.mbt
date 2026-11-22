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

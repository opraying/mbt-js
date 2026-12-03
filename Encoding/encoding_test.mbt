///|
test "encode hi yields utf8 bytes" {
  let encoder = @Encoding.TextEncoder::new()
  let bytes = encoder.encode(input="hi")
  assert_eq(bytes.length(), 2)
  assert_eq(bytes[0].to_int(), 104)
  assert_eq(bytes[1].to_int(), 105)
}

///|
test "TextDecoder decode without input returns string" {
  let decoder = @Encoding.TextDecoder::new()
  let text : String = decoder.decode()
  assert_eq(text, "")
}

///|
fn make_encoder() -> @Encoding.TextEncoder raise @JsRuntime.JsError {
  @Encoding.TextEncoder::new()
}

///|
test "handle identity returns encoder" {
  let encoder = make_encoder()
  let bytes = encoder.encode(input="hi")
  assert_eq(bytes.length(), 2)
  assert_eq(bytes[0].to_int(), 104)
  assert_eq(bytes[1].to_int(), 105)
}

///|
test "stream constructors" {
  ignore(@Encoding.TextDecoderStream::new())
  ignore(@Encoding.TextEncoderStream::new())
}

///|
test "encode_into writes into a FixedArray buffer" {
  let encoder = @Encoding.TextEncoder::new()
  let dest = FixedArray::make(8, b'\x00')
  let stats = encoder.encode_into_stats("hi", dest)
  assert_eq(stats.read, 2)
  assert_eq(stats.written, 2)
  assert_eq(dest[0], b'h')
  assert_eq(dest[1], b'i')

  // Multi-byte UTF-8 partial write verifies packed (read, written) unpacking
  let small = FixedArray::make(4, b'\x00')
  let partial = encoder.encode_into_stats("a€b", small)
  assert_eq(partial.read, 2)
  assert_eq(partial.written, 4)
  assert_eq(small[0], b'a')
}

///|
test "TextDecoderOptions and TextDecodeOptions work" {
  let dec = @Encoding.TextDecoder::new(fatal=true, ignore_bom=true)
  assert_eq(dec.fatal(), true)
  assert_eq(dec.ignore_bom(), true)
  let s = dec.decode(input=b"ok", stream=false)
  assert_eq(s, "ok")
}

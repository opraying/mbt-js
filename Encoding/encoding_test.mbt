///|
test "encode hi yields utf8 bytes" {
  let encoder = @Encoding.TextEncoder::TextEncoder()
  let bytes = encoder.encode(input="hi")
  assert_eq(bytes.length(), 2)
  assert_eq(bytes[0].to_int(), 104)
  assert_eq(bytes[1].to_int(), 105)
}

///|
test "TextDecoder decode without input returns string" {
  let decoder = @Encoding.TextDecoder::TextDecoder()
  let text : String = decoder.decode()
  assert_eq(text, "")
}

///|
fn make_encoder() -> @Encoding.TextEncoder raise @JsRuntime.JsError {
  @Encoding.TextEncoder::TextEncoder()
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
  ignore(@Encoding.TextDecoderStream::TextDecoderStream())
  ignore(@Encoding.TextEncoderStream::TextEncoderStream())
}

///|
test "encode_into writes into a buffer" {
  let encoder = @Encoding.TextEncoder::TextEncoder()
  let dest = Bytes::new(8)
  ignore(encoder.encode_into("hi", dest))
}

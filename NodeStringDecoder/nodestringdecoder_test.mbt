///|
test "StringDecoder write utf8" {
  let dec = @NodeStringDecoder.StringDecoder::StringDecoder(encoding="utf8")
  assert_eq(dec.write(b"hi"), "hi")
  ignore(dec.end())
}

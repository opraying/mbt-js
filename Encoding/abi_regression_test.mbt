///|
test "Encoding TextEncoderEncodeIntoResult Double read and written" {
  let enc = @Encoding.TextEncoder::new()
  let buf = FixedArray::make(8, b'\x00')
  let res : @Encoding.TextEncoderEncodeIntoResult = enc.encode_into("hi!", buf)
  assert_eq(res.read(), 3.0)
  assert_eq(res.written(), 3.0)
  assert_eq(buf[0], b'h')
  assert_eq(buf[1], b'i')
  assert_eq(buf[2], b'!')

  let stats : @Encoding.EncodeIntoResult = enc.encode_into_stats("ok", buf)
  assert_eq(stats.read, 2)
  assert_eq(stats.written, 2)
}

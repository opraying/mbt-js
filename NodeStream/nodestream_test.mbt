///|
test "readable and writable types exist" {
  let _r : @NodeStream.Readable? = None
  let _w : @NodeStream.Writable? = None
  ignore(@NodeStream.Readable::pipe)
  ignore(@NodeStream.Readable::on)
  ignore(@NodeStream.Readable::pause)
  ignore(@NodeStream.Readable::resume_)
  ignore(@NodeStream.Readable::destroy)
  ignore(@NodeStream.Writable::write)
  ignore(@NodeStream.Writable::end)
  ignore(@NodeStream.Writable::on)
  ignore(@NodeStream.Writable::cork)
  ignore(@NodeStream.Writable::uncork)
  ignore(@NodeStream.Writable::destroy)
  let _t : @NodeStream.Transform? = None
  let _d : @NodeStream.Duplex? = None
}

///|
async test "PassThrough write_bytes, to_bytes, Readable::from_bytes" {
  let pt = @NodeStream.PassThrough::new()
  ignore(pt.write_bytes(b"hello "))
  ignore(pt.write_bytes(b"stream"))
  pt.end()
  assert_eq(pt.to_bytes(), b"hello stream")
  let r = @NodeStream.Readable::from_bytes(b"from-bytes")
  assert_eq(r.to_bytes(), b"from-bytes")
}

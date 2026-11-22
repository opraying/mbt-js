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
}

///|
test "readable and writable types exist" {
  let _r : @NodeStream.Readable? = None
  let _w : @NodeStream.Writable? = None
  ignore(@NodeStream.Readable::pipe)
  ignore(@NodeStream.Readable::on)
  ignore(@NodeStream.Readable::pause)
  ignore(@NodeStream.Readable::resume_)
  ignore(@NodeStream.Readable::destroy)
  ignore(fn(w : @NodeStream.Writable) raise @JsRuntime.JsError {
    ignore(w.write("hi"))
    ignore(w.write(b"hi"))
  })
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
  let r2 = @NodeStream.Readable::from_bytes(b"web-bridge")
  let web_r = @NodeStream.Readable::to_web(r2)
  let back_r = @NodeStream.Readable::from_web(web_r)
  assert_eq(back_r.to_bytes(), b"web-bridge")
  // String-encoded Readable chunks must also decode via bytes_from_chunk.
  let pt_str = @NodeStream.PassThrough::new()
  ignore(pt_str.as_any().call("setEncoding", [@JsRuntime.any("utf8")]))
  ignore(pt_str.as_any().call("end", [@JsRuntime.any("utf8-chunk-ok")]))
  assert_eq(pt_str.as_readable().to_bytes(), b"utf8-chunk-ok")
  // Typed StreamListener + StreamChunk write/on round-trip.
  let pt_ev = @NodeStream.PassThrough::new()
  let seen : Array[Bytes] = []
  let all_bytes : Ref[Bool] = { val: true, }
  let bag = @JsRuntime.Promise::with_resolvers()
  ignore(
    pt_ev.on(
      "data",
      @NodeStream.StreamListener::Chunk(fn(chunk) {
        if !chunk.is_bytes() {
          all_bytes.val = false
        }
        seen.push(chunk.as_bytes())
      }),
    ),
  )
  ignore(
    pt_ev.on(
      "end",
      @NodeStream.StreamListener::Unit(fn() {
        ignore(bag["resolve"].invoke([@JsRuntime.undefined()]))
      }),
    ),
  )
  ignore(pt_ev.write_text("typed-"))
  ignore(pt_ev.write(b"chunk"))
  pt_ev.end()
  let done : @JsRuntime.Promise[Unit] = bag["promise"].cast()
  done.wait()
  assert_true(all_bytes.val)
  assert_eq(@JsRuntime.concat_bytes(seen), b"typed-chunk")
}

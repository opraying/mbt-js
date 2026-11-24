///|
test "create_socket can close" {
  try {
    let sock = @NodeDgram.create_socket("udp4")
    ignore(sock.unref())
    try {
      ignore(sock.bind(port=0))
      ignore(sock.address())
    } catch {
      _ => ()
    }
    try {
      ignore(sock.send(b"x", 9, "127.0.0.1"))
    } catch {
      _ => ()
    }
    ignore(sock.ref_())
    sock.close()
  } catch {
    _ => ()
  }
}

///|
async test "typed UDP loopback bind_port, on_message, send, and close_async" {
  let rx = @NodeDgram.create_socket("udp4")
  let tx = @NodeDgram.create_socket("udp4")
  let bag = @JsRuntime.Promise::with_resolvers()
  let sub = rx.on_message(fn(data, rinfo) {
    ignore(bag["resolve"].invoke([@JsRuntime.any((data, rinfo))]))
  })
  let port = rx.bind_port(port=0, address="127.0.0.1")
  assert_true(port > 0)
  tx.unref_unit()
  ignore(tx.send(b"HLGO\x01ping", port, "127.0.0.1"))
  let p : @JsRuntime.Promise[(Bytes, @NodeDgram.RemoteInfo)] = bag["promise"].cast()
  let (got, rinfo) = p.wait()
  assert_eq(got, b"HLGO\x01ping")
  assert_eq(rinfo.size, 9)
  assert_true(rinfo.port > 0)
  sub.cancel()
  tx.close_async()
  rx.close_async()
}

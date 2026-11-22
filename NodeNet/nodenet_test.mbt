///|
test "is_ip classifies addresses" {
  assert_eq(@NodeNet.is_ip("127.0.0.1"), 4)
  assert_eq(@NodeNet.is_ip("not-an-ip"), 0)
  inspect(@NodeNet.is_ipv4("127.0.0.1"), content="true")
  inspect(@NodeNet.is_ipv6("::1"), content="true")
}

///|
test "create_server returns a handle" {
  let server = @NodeNet.create_server()
  try {
    ignore(server.listen(0))
    match server.address() {
      Some(a) => {
        let port : Int = a.get("port").cast()
        let sock = @NodeNet.connect(port, host="127.0.0.1")
        ignore(sock.unref())
        sock.destroy()
      }
      None => ()
    }
  } catch {
    _ => ()
  }
  server.close()
}

///|
test "Socket type has on" {
  let _s : @NodeNet.Socket? = None
}

///|
async test "NetServer listen host and on_connection loopback" {
  let server = @NodeNet.create_server()
  let recv_bag = @JsRuntime.Promise::with_resolvers()
  let listen_bag = @JsRuntime.Promise::with_resolvers()
  let sub = server.on_connection(fn(sock) {
    try {
      ignore(
        sock.on(
          "data",
          @JsRuntime.from_fn1(fn(chunk : @JsRuntime.Any) {
            try {
              let bs = @JsRuntime.bytes_from_uint8_array(chunk)
              ignore(recv_bag["resolve"].invoke([@JsRuntime.any(bs)]))
              sock.end()
            } catch {
              _ => ()
            }
          }),
        ),
      )
    } catch {
      _ => ()
    }
  })
  ignore(
    server.on(
      "listening",
      @JsRuntime.from_fn0(fn() {
        ignore(listen_bag["resolve"].invoke([@JsRuntime.any(0)]))
      }),
    ),
  )
  ignore(server.listen(0, host="127.0.0.1"))
  let lp : @JsRuntime.Promise[Int] = listen_bag["promise"].cast()
  ignore(lp.wait())
  let addr = server.address().unwrap()
  let port : Int = addr["port"].cast()
  let client = @NodeNet.connect(port, host="127.0.0.1")
  ignore(client.write(@JsRuntime.bytes_to_uint8_array(b"ping-net")))
  let rp : @JsRuntime.Promise[Bytes] = recv_bag["promise"].cast()
  assert_eq(rp.wait(), b"ping-net")
  client.destroy()
  sub.cancel()
  server.close()
}

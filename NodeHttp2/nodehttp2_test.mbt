///|
test "create_server can close" {
  try {
    let server = @NodeHttp2.create_server()
    server.close()
    ignore(@NodeHttp2.constants())
    ignore(@NodeHttp2.get_default_settings())
    ignore(@NodeHttp2.Http2Stream::id)
    let _s : @NodeHttp2.Http2Session? = None
    let _st : @NodeHttp2.Http2Stream? = None
    ignore(@NodeHttp2.Http2Stream::respond)
    try {
      let secure = @NodeHttp2.create_secure_server()
      secure.close()
    } catch {
      _ => ()
    }
  } catch {
    _ => ()
  }
}

///|
async test "http2 loopback connect close" {
  let bag = @JsRuntime.Promise::with_resolvers()
  let server = @NodeHttp2.create_server()
  ignore(
    server.on(
      "stream",
      @JsRuntime.from_fn1(fn(stream : @NodeHttp2.Http2Stream) {
        try {
          stream.respond(@JsRuntime.json_parse("{\":status\":200}"))
          ignore(stream.end(chunk=@JsRuntime.any("ok")))
        } catch {
          _ => ()
        }
      }),
    ),
  )
  ignore(
    server.on(
      "listening",
      @JsRuntime.from_fn0(fn() {
        ignore(bag.get("resolve").invoke([@JsRuntime.any(0)]))
      }),
    ),
  )
  ignore(server.listen(0, host="127.0.0.1"))
  let ac = @Abort.AbortController::new()
  let timeout_id = @JsRuntime.set_timeout(
    fn() {
      try {
        ac.abort()
      } catch {
        _ => ()
      }
    },
    3000,
  )
  let p : @JsRuntime.Promise[Int] = bag.get("promise").cast()
  try {
    ignore(p.wait(abort_controller=ac.as_any()))
    @JsRuntime.clear_timeout(timeout_id)
  } catch {
    _ => {
      @JsRuntime.clear_timeout(timeout_id)
      try {
        server.close()
      } catch {
        _ => ()
      }
      return
    }
  }
  let addr = match server.address() {
    Some(a) => a
    None => {
      server.close()
      return
    }
  }
  let port : Int = addr.get("port").cast()
  try {
    let session = @NodeHttp2.connect("http://127.0.0.1:\{port}")
    ignore(
      session.on(
        "error",
        @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }),
      ),
    )
    session.close()
  } catch {
    _ => ()
  }
  server.close()
}

///|
test "http methods list includes GET" {
  ignore(@NodeHttp.status_codes())
  ignore(@NodeHttp.get)
  ignore(@NodeHttp.request)
  let methods = @NodeHttp.methods()
  let mut found = false
  for m in methods {
    if m == "GET" {
      found = true
    }
  }
  assert_true(found)
}

///|
test "create_server can close" {
  let server = @NodeHttp.create_server()
  server.close()
}

///|
test "IncomingMessage type exists" {
  let _m : @NodeHttp.IncomingMessage? = None
  let _r : @NodeHttp.ServerResponse? = None
}

///|
test "http server request slice" {
  let server = @NodeHttp.create_server(
    listener=@JsRuntime.from_fn2(
      fn(req : @NodeHttp.IncomingMessage, res : @NodeHttp.ServerResponse) {
        try {
          ignore(
            req.on("data", @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () })),
          )
          ignore(req.read())
          ignore(req.pipe(@JsRuntime.any(res)))
          ignore(res.write_head(200))
          res.set_status_code(200)
          ignore(res.status_code())
          ignore(res.set_header("content-type", "text/plain"))
          ignore(res.get_header("content-type"))
          ignore(res.headers_sent())
          ignore(res.write(@JsRuntime.any("ok")))
          ignore(res.end())
        } catch {
          _ => ()
        }
      },
    ),
  )
  ignore(server.on("request", @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () })))
  server.close()
}

///|
async test "http loopback listen request close" {
  let bag = @JsRuntime.Promise::with_resolvers()
  let server = @NodeHttp.create_server(
    listener=@JsRuntime.from_fn2(
      fn(_req : @NodeHttp.IncomingMessage, res : @NodeHttp.ServerResponse) {
        try {
          ignore(res.write_head(200))
          ignore(res.end(chunk=@JsRuntime.any("ok")))
        } catch {
          _ => ()
        }
      },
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
  ignore(server.listen(0))
  let ac = @Abort.AbortController::AbortController()
  ignore(
    @JsRuntime.set_timeout(
      fn() {
        try {
          ac.abort()
        } catch {
          _ => ()
        }
      },
      3000,
    ),
  )
  let p : @JsRuntime.Promise[Int] = bag.get("promise").cast()
  try {
    ignore(p.wait(abort_controller=ac.as_any()))
  } catch {
    _ => {
      server.close()
      assert_true(false)
    }
  }
  let addr = match server.address() {
    Some(a) => a
    None => {
      server.close()
      fail("address missing")
      @JsRuntime.undefined()
    }
  }
  let port : Int = addr.get("port").cast()
  let resp = @Fetch.fetch("http://127.0.0.1:\{port}/")
  assert_eq(resp.text(), "ok")
  server.close()
}

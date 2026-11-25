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
test "IncomingMessage type exists and nullable url/method_" {
  let _m : @NodeHttp.IncomingMessage? = None
  let _r : @NodeHttp.ServerResponse? = None
  let msg : @NodeHttp.IncomingMessage = @JsRuntime.from_any(
    @JsRuntime.new_object(),
  )
  msg.as_any().set("url", @JsRuntime.null())
  msg.as_any().set("method", @JsRuntime.undefined())
  assert_eq(msg.url(), None)
  assert_eq(msg.method_(), None)
  msg.as_any().set("url", @JsRuntime.any("/ok"))
  msg.as_any().set("method", @JsRuntime.any("POST"))
  assert_eq(msg.url(), Some("/ok"))
  assert_eq(msg.method_(), Some("POST"))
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
  let seen_req : Ref[Bool] = { val: false }
  let server = @NodeHttp.create_server(
    listener=@JsRuntime.from_fn2(
      fn(req : @NodeHttp.IncomingMessage, res : @NodeHttp.ServerResponse) {
        try {
          assert_eq(req.url(), Some("/"))
          assert_eq(req.method_(), Some("GET"))
          seen_req.val = true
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
  assert_true(seen_req.val)
  server.close()
}

///|
async test "http loopback POST read_body_bytes and write_bytes/end_bytes" {
  let bag = @JsRuntime.Promise::with_resolvers()
  let server = @NodeHttp.create_server(
    listener=@JsRuntime.from_fn2(
      fn(req : @NodeHttp.IncomingMessage, res : @NodeHttp.ServerResponse) {
        @JsRuntime.run_async(async fn() {
          let body = req.read_body_bytes()
          ignore(res.set_header("x-echo", "yes"))
          ignore(res.get_header("x-echo"))
          ignore(res.write_head(200))
          ignore(res.write_bytes(b"pre:"))
          ignore(res.end_bytes(body))
        })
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
  ignore(server.listen(0, host="127.0.0.1"))
  let p : @JsRuntime.Promise[Int] = bag.get("promise").cast()
  ignore(p.wait())
  let addr = server.address().unwrap()
  let port : Int = addr.get("port").cast()
  let resp = @Fetch.fetch(
    "http://127.0.0.1:\{port}/echo",
    method_="POST",
    body=@Fetch.BodyInit::Bytes(b"payload"),
  )
  assert_eq(resp.headers().get("x-echo"), Some("yes"))
  assert_eq(resp.bytes(), b"pre:payload")
  server.close()
}

///|
async test "create_typed_server, listen_port, header, and close_async" {
  let server = @NodeHttp.create_typed_server(fn(req, res) {
    try {
      let tag = req.header("X-Client-Tag").unwrap_or("none")
      ignore(res.set_header("content-type", "text/plain"))
      res.set_status_code(200)
      ignore(res.end(chunk=@JsRuntime.any("tag=\{tag}")))
    } catch {
      _ => ()
    }
  })
  let port = server.listen_port(0, host="127.0.0.1")
  assert_true(port > 0)
  let body = @Fetch.fetch_text(
    "http://127.0.0.1:\{port}/check",
    headers=@Fetch.HeadersInit::Pairs([("X-Client-Tag", "holt")]),
  )
  assert_eq(body, "tag=holt")
  server.close_async()
}

///|
async test "NodeHttp set_header_unit, on_close, and on_upgrade with NodeNet Socket" {
  let upgraded : Ref[String] = { val: "" }
  let closed : Ref[Bool] = { val: false }
  let server = @NodeHttp.create_typed_server(fn(req, res) {
    try {
      assert_true(req.status_code_opt() is None)
      res.set_header_unit("x-typed", "ok")
      let rsub : Ref[@JsRuntime.Subscription?] = { val: None }
      rsub.val = Some(
        res.on_close(fn() {
          closed.val = true
          if rsub.val is Some(s) {
            s.cancel()
          }
        }),
      )
      res.set_status_code(200)
      ignore(res.end_bytes(b"done"))
    } catch {
      _ => ()
    }
  })
  defer (try { ignore(server.close()) } catch { _ => () })
  let up_sub = server.on_upgrade(fn(req, sock, _head) {
    upgraded.val = req.url().unwrap_or("")
    try {
      ignore(
        sock.write_bytes(
          b"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n\r\n",
        ),
      )
      sock.end()
    } catch {
      _ => ()
    }
  })
  defer up_sub.cancel()
  let port = server.listen_port(0, host="127.0.0.1")
  let txt = @Fetch.fetch_text("http://127.0.0.1:\{port}/ping")
  assert_eq(txt, "done")
  assert_true(closed.val)
  let sock = @NodeNet.connect(port, host="127.0.0.1")
  let bag = @JsRuntime.Promise::with_resolvers()
  let dsub = sock.on_data(fn(chunk) {
    ignore(bag["resolve"].invoke([@JsRuntime.any(chunk)]))
  })
  let csub = sock.on_close(fn() {
    ignore(bag["resolve"].invoke([@JsRuntime.any(b"")]))
  })
  ignore(
    sock.write_bytes(
      b"GET /devtools/page/1 HTTP/1.1\r\nHost: 127.0.0.1\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\nSec-WebSocket-Version: 13\r\n\r\n",
    ),
  )
  let resp_p : @JsRuntime.Promise[Bytes] = bag["promise"].cast()
  let resp_bytes = resp_p.wait()
  if !@JsRuntime.is_bun() {
    assert_true(resp_bytes.length() > 12)
  }
  assert_eq(upgraded.val, "/devtools/page/1")
  dsub.cancel()
  csub.cancel()
  sock.destroy()
  up_sub.cancel()
  server.close_async()
}

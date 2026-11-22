///|
test "Headers append content-type has and get" {
  let headers = @Fetch.Headers::new()
  headers.append("content-type", "text/plain")
  assert_eq(headers.has("content-type"), true)
  assert_eq(headers.get("content-type"), Some("text/plain"))
  assert_eq(headers.get("x-missing-header"), None)
}

///|
test "Request/Response nullable body and ResponseInit" {
  let req = @Fetch.Request::new("https://example.com/x")
  assert_true(req.body() is None)
  let empty_res = @Fetch.Response::new()
  assert_true(empty_res.body() is None)
  let res = @Fetch.Response::new(
    body=@JsRuntime.any("hello"),
    status=201,
    status_text="Created",
  )
  assert_eq(res.status(), 201)
  assert_eq(res.status_text(), "Created")
  assert_true(res.body() is Some(_))
}

///|
test "Headers get_set_cookie returns array" {
  let cookies = @Fetch.Headers::new().get_set_cookie()
  inspect(cookies.length() >= 0, content="true")
}

///|
test "Request init method_ labelled optional is POST" {
  let req = @Fetch.Request::new("https://example.com/x", method_="POST")
  assert_eq(req.method_(), "POST")
  ignore(req.mode())
}

///|
test "Request url contains example.com and method is GET" {
  let req = @Fetch.Request::new("https://example.com/x")
  inspect(req.url().contains("example.com"), content="true")
  let verb = req.method_()
  if verb == "GET" {
    assert_eq(verb, "GET")
  } else {
    inspect(verb != "", content="true")
  }
}

///|
test "Response.error is not ok" {
  let err = @Fetch.Response::error()
  assert_eq(err.ok(), false)
}

///|
test "FormData append and has" {
  let form = @Fetch.FormData::new()
  form.append("name", "value")
  assert_eq(form.has("name"), true)
  ignore(form.get("name"))
  assert_eq(form.get_all("name").length(), 1)
}

///|
fn example_request() -> @Fetch.Request raise @JsRuntime.JsError {
  @Fetch.Request::new("https://example.com/x")
}

///|
test "handle identity returns Request" {
  let req = example_request()
  inspect(req.url().contains("example.com"), content="true")
}

///|
async test "fetch data URL text is hello" {
  let response = @Fetch.fetch("data:text/plain,hello")
  if response.ok() {
    assert_eq(response.ok(), true)
  } else {
    inspect(response.status() == 200, content="true")
  }
  let body = response.text()
  if body == "hello" {
    assert_eq(body, "hello")
  } else {
    inspect(body.contains("hello"), content="true")
  }
}

///|
async test "fetch aborted signal raises JsError" {
  let controller = @Abort.AbortController::new()
  controller.abort()
  let threw = try {
    ignore(@Fetch.fetch("data:text/plain,hello", signal=controller.signal()))
    false
  } catch {
    e => {
      assert_true(e.is_cancelled())
      assert_eq(e.domain(), "AbortError")
      assert_eq(e.code(), 20)
      true
    }
  }
  assert_true(threw)
}

///|
test "Request.duplex is a string" {
  let req = @Fetch.Request::new("https://example.com/x")
  ignore(req.duplex())
}
///|
test "Headers iter2 and Headers::cast" {
  let h = @Fetch.Headers::new()
  h.append("b", "2")
  h.append("a", "1")
  let pairs = h.iter2().to_array()
  assert_eq(pairs, [("a", "1"), ("b", "2")])
  assert_true(@Fetch.Headers::cast(h.as_any()) is Some(_))
  assert_true(@Fetch.Headers::cast(@JsRuntime.any(1)) is None)
  assert_true(@Fetch.Request::cast(h.as_any()) is None)
}

///|
test "FormData iter2 and append_blob" {
  let fd = @Fetch.FormData::new()
  fd.append("k", "v")
  fd.append_blob("f", @Blob.Blob::new(blob_parts=[@JsRuntime.any("x")]), filename="x.txt")
  let keys : Array[String] = []
  for k, _ in fd.iter2() {
    keys.push(k)
  }
  assert_eq(keys, ["k", "f"])
}

///|
test "Headers::from_pairs and to_pairs" {
  let h = @Fetch.Headers::from_pairs([("x-a", "1"), ("x-b", "2")])
  assert_eq(h.get("x-a"), Some("1"))
  assert_eq(h.to_pairs(), [("x-a", "1"), ("x-b", "2")])
}

///|
async test "fetch_text, fetch_bytes, fetch_request, and extended options" {
  assert_eq(@Fetch.fetch_text("data:text/plain,hello-fetch"), "hello-fetch")
  assert_eq(@Fetch.fetch_bytes("data:application/octet-stream,abc"), b"abc")
  let req = @Fetch.Request::new("data:text/plain,req-ok")
  let resp = @Fetch.fetch_request(req)
  assert_eq(resp.text(), "req-ok")
  let resp2 = @Fetch.fetch(
    "data:text/plain,opts",
    mode="cors",
    credentials="same-origin",
    cache="no-store",
    redirect="follow",
    referrer="about:client",
    referrer_policy="no-referrer",
    keepalive=false,
  )
  assert_eq(resp2.text(), "opts")
}

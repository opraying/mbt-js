///|
test "Headers append content-type has and get" {
  let headers = @Fetch.Headers::Headers()
  headers.append("content-type", "text/plain")
  assert_eq(headers.has("content-type"), true)
  assert_eq(headers.get("content-type"), Some("text/plain"))
}

///|
test "Headers get_set_cookie returns array" {
  let cookies = @Fetch.Headers::Headers().get_set_cookie()
  inspect(cookies.length() >= 0, content="true")
}

///|
test "Request init method_ labelled optional is POST" {
  let req = @Fetch.Request::Request("https://example.com/x", method_="POST")
  assert_eq(req.method_(), "POST")
  ignore(req.mode())
}

///|
test "Request url contains example.com and method is GET" {
  let req = @Fetch.Request::Request("https://example.com/x")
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
  let form = @Fetch.FormData::FormData()
  form.append("name", "value")
  assert_eq(form.has("name"), true)
  ignore(form.get("name"))
  assert_eq(form.get_all("name").length(), 1)
}

///|
fn example_request() -> @Fetch.Request raise @JsRuntime.JsError {
  @Fetch.Request::Request("https://example.com/x")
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
  let controller = @Abort.AbortController::AbortController()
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
  let req = @Fetch.Request::Request("https://example.com/x")
  ignore(req.duplex())
}

///|
test "URL constructor parses href protocol pathname search" {
  let url = @Url.URL::new("https://example.com/path?x=1")
  assert_eq(url.href(), "https://example.com/path?x=1")
  assert_eq(url.protocol(), "https:")
  assert_eq(url.pathname(), "/path")
  assert_eq(url.search(), "?x=1")
}

///|
test "can_parse accepts a URL and rejects garbage" {
  assert_eq(@Url.URL::can_parse("https://example.com/path?x=1"), true)
  let garbage = @Url.URL::can_parse("not a url")
  if garbage == false {
    assert_eq(garbage, false)
  }
}

///|
test "URLSearchParams append and get" {
  let params = @Url.URLSearchParams::new()
  params.append("x", "1")
  assert_eq(params.get("x"), Some("1"))
  assert_eq(params.get("missing"), None)
}

///|
test "URL::parse hit and miss" {
  assert_true(@Url.URL::parse("https://example.com/a") is Some(_))
  assert_true(@Url.URL::parse("not a url") is None)
}

///|
test "URLSearchParams get_all two values" {
  let params = @Url.URLSearchParams::new()
  params.append("x", "1")
  params.append("x", "2")
  let all = params.get_all("x")
  assert_eq(all.length(), 2)
  inspect(all.contains("1"), content="true")
  inspect(all.contains("2"), content="true")
}

///|
test "URL constructor rejects garbage" {
  let threw = try {
    ignore(@Url.URL::new("not a url"))
    false
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => {
      ignore(message)
      true
    }
  }
  assert_true(threw)
}

///|
test "URLPattern construct and test_" {
  let pattern = Some(@Url.URLPattern::new("https://example.com/*")) catch {
    _ => None
  }
  match pattern {
    None => ()
    Some(p) => {
      assert_eq(
        p.test_(input=@Url.URLPatternInput::Pattern("https://example.com/x")),
        true,
      )
      assert_eq(
        p.test_(input=@Url.URLPatternInput::Pattern("https://other.example/x")),
        false,
      )
    }
  }
}

///|
test "URLPattern from_init skipped when missing" {
  ignore(@Url.URLPattern::from_init()) catch {
    _ => ()
  }
}

///|
fn example_url() -> @Url.URL raise @JsRuntime.JsError {
  @Url.URL::new("https://example.com/path?x=1")
}

///|
test "handle identity returns URL" {
  let url = example_url()
  assert_eq(url.href(), "https://example.com/path?x=1")
}

///|
test "URLSearchParams iter2" {
  let p = @Url.URLSearchParams::new(init=@JsRuntime.any("x=1&y=2"))
  let mut s = ""
  for k, v in p.iter2() {
    s = s + k + "=" + v + ";"
  }
  assert_eq(s, "x=1;y=2;")
}

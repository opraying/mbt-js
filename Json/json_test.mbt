///|
test "parse object JSON stringify contains key" {
  let obj = @Json.parse("{\"hello\":\"world\"}")
  let text = @Json.stringify(obj)
  inspect(text.contains("hello"), content="true")
}

///|
test "stringify boxed string and parse back" {
  let text = @Json.stringify(@JsRuntime.any("hello"))
  let back : String = @JsRuntime.Any::cast(@Json.parse(text))
  assert_eq(back, "hello")
}

///|
test "stringify boxed number and parse back" {
  let text = @Json.stringify(@JsRuntime.any(42))
  let back : Int32 = @JsRuntime.Any::cast(@Json.parse(text))
  assert_eq(back, 42)
}

///|
test "invalid JSON throws" {
  let msg = try {
    ignore(@Json.parse("{"))
    "missing"
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => message
  }
  inspect(msg.contains("JSON") || msg.contains("Syntax"), content="true")
}

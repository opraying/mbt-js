///|
test "error message and name" {
  let err = @Error.ErrorObject::new(message="boom")
  assert_eq(err.message(), "boom")
  assert_eq(err.name(), "Error")
}

///|
test "error subclasses construct" {
  let t = @Error.TypeError::new(message="t")
  assert_eq(t.name(), "TypeError")
  let r = @Error.RangeError::new(message="r")
  assert_eq(r.name(), "RangeError")
  let s = @Error.SyntaxError::new(message="s")
  assert_eq(s.name(), "SyntaxError")
  let u = @Error.URIError::new(message="u")
  assert_eq(u.name(), "URIError")
  let a = @Error.AggregateError::new(@JsRuntime.json_parse("[]"), message="a")
  assert_eq(a.name(), "AggregateError")
}

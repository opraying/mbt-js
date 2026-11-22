///|
test "error message and name" {
  let err = @Error.ErrorObject::ErrorObject(message="boom")
  assert_eq(err.message(), "boom")
  assert_eq(err.name(), "Error")
}

///|
test "error subclasses construct" {
  let t = @Error.TypeError::TypeError(message="t")
  assert_eq(t.name(), "TypeError")
  let r = @Error.RangeError::RangeError(message="r")
  assert_eq(r.name(), "RangeError")
  let s = @Error.SyntaxError::SyntaxError(message="s")
  assert_eq(s.name(), "SyntaxError")
  let u = @Error.URIError::URIError(message="u")
  assert_eq(u.name(), "URIError")
  let a = @Error.AggregateError::AggregateError(@JsRuntime.json_parse("[]"), message="a")
  assert_eq(a.name(), "AggregateError")
}

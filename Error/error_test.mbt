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

///|
test "error stack and cause" {
  let root = @Error.ErrorObject::new(message="root")
  let outer = @Error.ErrorObject::new(message="outer", cause=root.as_any())
  assert_true(outer.stack() is Some(_))
  match outer.cause() {
    Some(c) => {
      let c_err = @Error.ErrorObject::cast(c)
      assert_true(c_err is Some(_))
    }
    None => fail("expected cause")
  }
  let te = @Error.TypeError::new(message="bad", cause=@JsRuntime.any(42))
  assert_true(te.stack() is Some(_))
  match te.cause() {
    Some(c) => assert_eq((c.cast() : Int32), 42)
    None => fail("expected TypeError cause")
  }
  let re = @Error.RangeError::new(cause=@JsRuntime.any("rng"))
  assert_true(re.stack() is Some(_))
  assert_true(re.cause() is Some(_))
}

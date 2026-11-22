///|
fn not_found_error() -> @DomException.DOMException raise @JsRuntime.JsError {
  @DomException.DOMException::DOMException(
    message="missing",
    name="NotFoundError",
  )
}

///|
test "DOMException defaults" {
  let err = @DomException.DOMException::DOMException()
  assert_eq(err.name(), "Error")
  assert_eq(err.message(), "")
  assert_eq(err.code(), 0)
}

///|
test "DOMException message and name" {
  let err = @DomException.DOMException::DOMException(
    message="oops",
    name="NotFoundError",
  )
  assert_eq(err.name(), "NotFoundError")
  assert_eq(err.message(), "oops")
  assert_eq(err.code(), 8)
}

///|
test "handle identity returns DOMException" {
  let err = not_found_error()
  assert_eq(err.name(), "NotFoundError")
  assert_eq(err.message(), "missing")
  assert_eq(err.code(), 8)
}

///|
test "DOMException INDEX_SIZE_ERR constant" {
  assert_eq(@DomException.DOMException::index_size_err(), 1)
  assert_eq(@DomException.DOMException::not_found_err(), 8)
}

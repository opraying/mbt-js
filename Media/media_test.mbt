///|
test "Media is_available guard on Node" {
  if !@Media.is_available() {
    let e = try {
      ignore(@Media.MediaStream::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
}

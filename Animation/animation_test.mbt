///|
test "Animation is_available guard on Node" {
  if !@Animation.is_available() {
    let e = try {
      ignore(@Animation.Animation::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
}

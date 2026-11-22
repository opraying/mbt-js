///|
test "Window is_available guard on Node" {
  if !@Window.is_available() {
    let e = try {
      ignore(@Window.window())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
}

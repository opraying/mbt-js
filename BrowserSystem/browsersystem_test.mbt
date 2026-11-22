///|
test "BrowserSystem is_available guard on Node" {
  if !@BrowserSystem.is_available() {
    let e = try {
      ignore(@BrowserSystem.Notification::new("hi"))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
}

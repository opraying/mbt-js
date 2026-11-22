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

///|
async test "clipboard_read_text and clipboard_write_text guard on Node" {
  if !@BrowserSystem.is_available() {
    let e_read = try {
      ignore(@BrowserSystem.clipboard_read_text())
      panic()
    } catch {
      e => e
    }
    assert_true(e_read.is_unavailable())
    assert_eq(e_read.domain(), "NotSupportedError")

    let e_write = try {
      @BrowserSystem.clipboard_write_text("hello")
      panic()
    } catch {
      e => e
    }
    assert_true(e_write.is_unavailable())
    assert_eq(e_write.domain(), "NotSupportedError")
  }
}

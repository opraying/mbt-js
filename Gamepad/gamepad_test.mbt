///|
test "Gamepad is_available guard on Node" {
  if !@Gamepad.is_available() {
    let e = try {
      ignore(@Gamepad.GamepadEvent::new("gamepadconnected"))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
}

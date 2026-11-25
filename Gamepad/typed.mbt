///|
/// - **Overlay**: higher-order
/// Read `navigator.getGamepads()` as `Array[Gamepad?]`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/getGamepads
pub fn navigator_get_gamepads(
  nav : @Navigator.Navigator,
) -> Array[Gamepad?] raise @JsRuntime.JsError {
  require_available()
  nav.get_gamepads().map(fn(raw) { @JsRuntime.identity_option(raw) })
}

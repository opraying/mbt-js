///|
/// - **Overlay**: higher-order
/// Read `navigator.mediaDevices`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/mediaDevices
pub fn navigator_media_devices(
  nav : @Navigator.Navigator,
) -> MediaDevices raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.from_any(nav.as_any()["mediaDevices"])
}

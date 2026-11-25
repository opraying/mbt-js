///|
/// - **Overlay**: raii-async
/// Whether `navigator.share` is available on this host
/// (`typeof this.share === "function"`).
/// Since: outside the WinterTC baseline; check is_available() and can_share().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/share
pub fn Navigator::can_share(self : Navigator) -> Bool {
  let raw = self.as_any()
  @JsRuntime.is_object(raw) &&
  @JsRuntime.js_typeof(raw.get_prop("share")) == "function"
}

///|
/// Share `title`, `text`, and/or `url` using the Web Share API
/// (`navigator.share({ title, text, url })`).
/// Raises `JsError` (`NotSupportedError`) when `navigator.share` is
/// unavailable on this host.
/// Since: outside the WinterTC baseline; check is_available() and can_share().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/share
pub async fn Navigator::share_text(
  self : Navigator,
  title? : String,
  text? : String,
  url? : String,
) -> Unit raise @JsRuntime.JsError {
  if !self.can_share() {
    raise @JsRuntime.JsError::new(
      "NotSupportedError",
      "Navigator.share is not available on this JavaScript host",
    )
  }
  let data = @JsRuntime.new_object()
  if title is Some(t) {
    data.set("title", @JsRuntime.any(t))
  }
  if text is Some(t) {
    data.set("text", @JsRuntime.any(t))
  }
  if url is Some(u) {
    data.set("url", @JsRuntime.any(u))
  }
  let p : @JsRuntime.Promise[Unit] = @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() { self.as_any().call("share", [data]) }),
  )
  p.wait()
}

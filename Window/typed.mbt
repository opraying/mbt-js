///|
/// Current browser `Window` (`globalThis.window`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/window
pub fn window() -> Window raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.from_any(@JsRuntime.global_this()["window"])
}

///|
/// Current browser `Document` (`window.document`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/document
pub fn document() -> @Dom.Document raise @JsRuntime.JsError {
  window().document()
}

///|
/// Current browser `Navigator` (`window.navigator`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/navigator
pub fn navigator() -> @Navigator.Navigator raise @JsRuntime.JsError {
  window().navigator()
}

///|
/// Current browser `Location` (`window.location`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/location
pub fn location() -> Location raise @JsRuntime.JsError {
  window().location()
}

///|
/// Current browser `History` (`window.history`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/history
pub fn history() -> History raise @JsRuntime.JsError {
  window().history()
}

///|
/// Current browser `Screen` (`window.screen`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/screen
pub fn screen() -> Screen raise @JsRuntime.JsError {
  window().screen()
}

///|
/// Browser `window.localStorage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage
pub fn local_storage() -> @Storage.Storage raise @JsRuntime.JsError {
  window().local_storage()
}

///|
/// Browser `window.sessionStorage`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/sessionStorage
pub fn session_storage() -> @Storage.Storage raise @JsRuntime.JsError {
  window().session_storage()
}

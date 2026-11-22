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

///|
/// Extract a Realm `Window` from an `HTMLIFrameElement` without relying on
/// `instanceof globalThis.Window` (which is `false` across Realms).
pub fn Window::from_iframe(iframe : @Html.HTMLIFrameElement) -> Window? {
  match iframe.content_window() {
    Some(raw) =>
      if @JsRuntime.is_window_like(raw) {
        Some(@JsRuntime.from_any(raw))
      } else {
        None
      }
    None => None
  }
}

///|
/// Create a hidden `about:blank` iframe appended to `doc` (defaults to
/// `document()`), extract its Realm `Window`, and return
/// `(realm_window, iframe, subscription)` where `subscription.cancel()`
/// idempotently removes the iframe from the DOM.
pub fn create_hidden_realm(
  doc? : @Dom.Document,
) -> (Window, @Html.HTMLIFrameElement, @JsRuntime.Subscription) raise @JsRuntime.JsError {
  let target_doc = match doc {
    Some(d) => d
    None => document()
  }
  let el = target_doc.create_element("iframe")
  let iframe = match @Html.HTMLIFrameElement::cast(el.as_any()) {
    Some(f) => f
    None =>
      raise @JsRuntime.JsError::new(
        "InvalidStateError",
        "createElement(\"iframe\") did not produce an HTMLIFrameElement",
      )
  }
  iframe.set_src("about:blank")
  let raw_style = iframe.as_any()["style"]
  if @JsRuntime.is_object(raw_style) {
    let style : @Css.CSSStyleDeclaration = @JsRuntime.from_any(raw_style)
    style.set_css_text(
      "display:none !important;width:0;height:0;border:0;position:absolute",
    )
  }
  iframe.as_element().set_attribute("aria-hidden", "true")
  iframe.as_html_element().set_tab_index(-1)
  let parent_node : @Dom.Node = match target_doc.body() {
    Some(b) =>
      if @JsRuntime.is_object(b) {
        @JsRuntime.from_any(b)
      } else {
        match target_doc.document_element() {
          Some(de) => de.as_node()
          None =>
            raise @JsRuntime.JsError::new(
              "InvalidStateError",
              "Document has neither body nor documentElement",
            )
        }
      }
    None =>
      match target_doc.document_element() {
        Some(de) => de.as_node()
        None =>
          raise @JsRuntime.JsError::new(
            "InvalidStateError",
            "Document has neither body nor documentElement",
          )
      }
  }
  ignore(parent_node.append_child(iframe.as_node()))
  let realm_win = match Window::from_iframe(iframe) {
    Some(w) => w
    None => {
      iframe.as_element().remove() catch {
        _ => ()
      }
      raise @JsRuntime.JsError::new(
        "InvalidStateError",
        "Failed to obtain contentWindow from hidden iframe realm",
      )
    }
  }
  let sub = @JsRuntime.Subscription::new(fn() {
    iframe.as_element().remove() catch {
      _ => ()
    }
  })
  (realm_win, iframe, sub)
}

///|
/// Evaluate `code` synchronously inside this `Window`'s Realm via `eval`.
pub fn Window::eval(
  self : Window,
  code : String,
) -> @JsRuntime.Any raise @JsRuntime.JsError {
  @JsRuntime.realm_eval(self.as_any(), code)
}

///|
/// Read a named slot property on this `Window`.
pub fn Window::get_slot(self : Window, name : String) -> @JsRuntime.Any {
  @JsRuntime.realm_get(self.as_any(), name)
}

///|
/// Write a named slot property on this `Window`.
pub fn Window::set_slot(
  self : Window,
  name : String,
  value : @JsRuntime.Any,
) -> Unit {
  @JsRuntime.realm_set(self.as_any(), name, value)
}

///|
/// Install a deterministic virtual clock on this `Window` Realm.
pub fn Window::install_virtual_clock(
  self : Window,
  start_ms? : Double = 0.0,
  frame_ms? : Double = 1000.0 / 60.0,
) -> @JsRuntime.VirtualClock raise @JsRuntime.JsError {
  @JsRuntime.install_virtual_clock_on(self.as_any(), start_ms~, frame_ms~)
}

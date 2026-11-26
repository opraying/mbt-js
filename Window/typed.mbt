///|
/// - **Overlay**: raii-async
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
/// Current device pixel ratio (`globalThis.devicePixelRatio`), defaulting to
/// `1.0` when unavailable, non-numeric, or non-positive.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/devicePixelRatio
pub fn device_pixel_ratio() -> Double {
  let v = @JsRuntime.global_this().get_prop("devicePixelRatio")
  if @JsRuntime.js_typeof(v) == "number" {
    let d : Double = v.cast()
    if d == d && d > 0.0 {
      return d
    }
  }
  1.0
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
fn safe_remove_el(el : @JsRuntime.Any) -> Unit {
  ignore(
    @JsRuntime.try_sync(fn() { el.call("remove", []) }) catch {
      _ => @JsRuntime.undefined()
    },
  )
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
  let iframe = match @Html.HTMLIFrameElement::cast(el) {
    Some(f) => f
    None =>
      raise @JsRuntime.JsError::new(
        "InvalidStateError", "createElement(\"iframe\") did not produce an HTMLIFrameElement",
      )
  }
  let raw_el = el.as_any()
  raw_el.set_prop_safe("src", @JsRuntime.any("about:blank"))
  let style = raw_el.get_prop("style")
  if @JsRuntime.is_object(style) {
    style.set_prop_safe(
      "cssText",
      @JsRuntime.any(
        "display:none !important;width:0;height:0;border:0;position:absolute",
      ),
    )
  }
  el.set_attribute("aria-hidden", "true")
  raw_el.set_prop_safe("tabIndex", @JsRuntime.any(-1))
  let parent = match target_doc.body() {
    Some(b) => b
    None =>
      match target_doc.document_element() {
        Some(de) => de.as_any()
        None =>
          raise @JsRuntime.JsError::new(
            "InvalidStateError", "Document has neither body nor documentElement",
          )
      }
  }
  ignore(@JsRuntime.try_sync(fn() { parent.call("appendChild", [raw_el]) }))
  let cw_opt = raw_el.get_prop("contentWindow")
  if !@JsRuntime.is_window_like(cw_opt) {
    safe_remove_el(raw_el)
    raise @JsRuntime.JsError::new(
      "InvalidStateError", "Failed to obtain contentWindow from hidden iframe realm",
    )
  }
  let realm_win : Window = @JsRuntime.from_any(cw_opt)
  let sub = @JsRuntime.Subscription::new(fn() { safe_remove_el(raw_el) })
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
  start_ms~ : Double = 0.0,
  frame_ms~ : Double = 1000.0 / 60.0,
) -> @JsRuntime.VirtualClock raise @JsRuntime.JsError {
  @JsRuntime.install_virtual_clock_on(self.as_any(), start_ms~, frame_ms~)
}

///|
fn Window::try_match_media(
  self : Window,
  query : String,
) -> @Css.MediaQueryList? {
  if !@JsRuntime.is_object(self.as_any()) ||
    @JsRuntime.js_typeof(self.as_any()["matchMedia"]) != "function" {
    return None
  }
  let mql = self.match_media(query) catch { _ => return None }
  if @JsRuntime.is_object(mql.as_any()) {
    Some(mql)
  } else {
    None
  }
}

///|
fn Window::match_media_matches(self : Window, query : String) -> Bool {
  match self.try_match_media(query) {
    Some(mql) => mql.matches()
    None => false
  }
}

///|
/// Whether `(prefers-color-scheme: dark)` currently matches on this `Window`
/// (`false` when `matchMedia` is unavailable).
pub fn Window::is_dark_mode(self : Window) -> Bool {
  self.match_media_matches("(prefers-color-scheme: dark)")
}

///|
/// Whether `(prefers-reduced-motion: reduce)` currently matches on this `Window`
/// (`false` when `matchMedia` is unavailable).
pub fn Window::is_reduce_motion_enabled(self : Window) -> Bool {
  self.match_media_matches("(prefers-reduced-motion: reduce)")
}

///|
/// Listen for `(prefers-color-scheme: dark)` changes on this `Window`, passing
/// the new dark-mode `Bool` to `handler`.
pub fn Window::on_color_scheme_change(
  self : Window,
  handler : (Bool) -> Unit,
) -> @JsRuntime.Subscription {
  match self.try_match_media("(prefers-color-scheme: dark)") {
    None => @JsRuntime.Subscription::empty()
    Some(mql) =>
      if @JsRuntime.js_typeof(mql.as_any()["addEventListener"]) != "function" {
        @JsRuntime.Subscription::empty()
      } else {
        mql
        .as_event_target()
        .on("change", fn(ev) {
          let m = ev.as_any().get_prop("matches")
          if @JsRuntime.js_typeof(m) == "boolean" {
            handler(m.cast())
          } else {
            handler(mql.matches())
          }
        })
      }
  }
}

///|
/// Return the user's preferred locale (`navigator.language`), falling back to
/// `"en-US"` when unavailable or empty.
pub fn Window::user_locale(self : Window) -> String {
  if !@JsRuntime.is_object(self.as_any()) {
    return "en-US"
  }
  let nav = self.as_any()["navigator"]
  if !@JsRuntime.is_object(nav) {
    return "en-US"
  }
  let lang_val = nav["language"]
  if @JsRuntime.js_typeof(lang_val) == "string" {
    let lang : String = lang_val.cast()
    if lang != "" {
      return lang
    }
  }
  "en-US"
}

///|
fn window_event_target(win : Window) -> @Event.EventTarget? {
  guard @JsRuntime.is_object(win.as_any()) else { return None }
  let et = win.as_event_target()
  guard @JsRuntime.is_object(et.as_any()) &&
    @JsRuntime.js_typeof(et.as_any()["addEventListener"]) == "function" else {
    return None
  }
  Some(et)
}

///|
/// Listen for `resize` events on this `Window`.
pub fn Window::on_resize(
  self : Window,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  match window_event_target(self) {
    None => @JsRuntime.Subscription::empty()
    Some(et) => et.on("resize", handler)
  }
}

///|
fn[E] Window::on_cast_event(
  self : Window,
  type_ : String,
  cast_fn : (@Event.Event) -> E?,
  handler : (E) -> Unit,
) -> @JsRuntime.Subscription {
  match window_event_target(self) {
    None => @JsRuntime.Subscription::empty()
    Some(et) =>
      et.on(type_, fn(ev) {
        if cast_fn(ev) is Some(typed_ev) {
          handler(typed_ev)
        }
      })
  }
}

///|
/// Listen for `popstate` events on this `Window`.
pub fn Window::on_popstate(
  self : Window,
  handler : (PopStateEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.on_cast_event("popstate", fn(ev) { PopStateEvent::cast(ev) }, handler)
}

///|
/// Listen for `hashchange` events on this `Window`.
pub fn Window::on_hashchange(
  self : Window,
  handler : (HashChangeEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.on_cast_event(
    "hashchange",
    fn(ev) { HashChangeEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `keydown` events on this `Window`.
pub fn Window::on_keydown(
  self : Window,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.on_cast_event(
    "keydown",
    fn(ev) { @UiEvent.KeyboardEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `keyup` events on this `Window`.
pub fn Window::on_keyup(
  self : Window,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.on_cast_event(
    "keyup",
    fn(ev) { @UiEvent.KeyboardEvent::cast(ev) },
    handler,
  )
}

///|
/// Schedule `handler(timestamp_ms)` on the next animation frame of the global
/// host window and return a cancellable `Subscription`.
pub fn on_animation_frame(
  handler : (Double) -> Unit,
) -> @JsRuntime.Subscription raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.on_animation_frame(handler)
}

///|
/// Schedule `handler(timestamp_ms)` on the next animation frame of this `Window`
/// (binds `self.requestAnimationFrame` / `self.cancelAnimationFrame` so it
/// works inside hidden `iframe` `VirtualClock` realms too).
pub fn Window::on_animation_frame(
  self : Window,
  handler : (Double) -> Unit,
) -> @JsRuntime.Subscription {
  let raw_win = self.as_any()
  if !@JsRuntime.is_object(raw_win) ||
    @JsRuntime.js_typeof(raw_win.get_prop("requestAnimationFrame")) !=
    "function" {
    return @JsRuntime.Subscription::empty()
  }
  let alive : Ref[Bool] = { val: true, }
  let cb = @JsRuntime.from_fn1(fn(ts : Double) {
    if alive.val {
      alive.val = false
      handler(ts)
    }
  })
  let id = @JsRuntime.try_sync(fn() {
    raw_win.call("requestAnimationFrame", [cb])
  }) catch {
    _ => return @JsRuntime.Subscription::empty()
  }
  @JsRuntime.Subscription::new(
    fn() {
      if alive.val {
        alive.val = false
        if @JsRuntime.js_typeof(raw_win.get_prop("cancelAnimationFrame")) ==
          "function" {
          ignore(
            @JsRuntime.try_sync(fn() {
              raw_win.call("cancelAnimationFrame", [id])
            }) catch {
              _ => @JsRuntime.undefined()
            },
          )
        }
      }
    },
    is_active=fn() { alive.val },
  )
}

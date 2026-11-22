///|
/// Habit helper: listen for `type_` on an `Element` via `@Event.EventTarget::on`
/// and return a cancellable `@JsRuntime.Subscription`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
pub fn Element::on(
  self : Element,
  type_ : String,
  handler : (@Event.Event) -> Unit,
  once? : Bool = false,
  capture? : Bool = false,
  passive? : Bool = false,
) -> @JsRuntime.Subscription {
  self.as_event_target().on(type_, handler, once~, capture~, passive~)
}

///|
/// Habit helper: listen for `type_` on a `Document` via `@Event.EventTarget::on`
/// and return a cancellable `@JsRuntime.Subscription`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
pub fn Document::on(
  self : Document,
  type_ : String,
  handler : (@Event.Event) -> Unit,
  once? : Bool = false,
  capture? : Bool = false,
  passive? : Bool = false,
) -> @JsRuntime.Subscription {
  self.as_event_target().on(type_, handler, once~, capture~, passive~)
}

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

///|
/// Habit helper: listen for `type_` on a `Node` via `@Event.EventTarget::on`
/// and return a cancellable `@JsRuntime.Subscription`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
pub fn Node::on(
  self : Node,
  type_ : String,
  handler : (@Event.Event) -> Unit,
  once? : Bool = false,
  capture? : Bool = false,
  passive? : Bool = false,
) -> @JsRuntime.Subscription {
  self.as_event_target().on(type_, handler, once~, capture~, passive~)
}

///|
/// Append any `IsNode` child (`Element`, `Text`, `Comment`, …) to this `Node`
/// and return `child` with its concrete type preserved.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Node/appendChild
pub fn[T : IsNode] Node::append_node(
  self : Node,
  child : T,
) -> T raise @JsRuntime.JsError {
  ignore(self.append_child(child.as_node()))
  child
}

///|
/// Append any `IsNode` child (`Element`, `Text`, `Comment`, …) to this
/// `Element` and return `child` with its concrete type preserved.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Node/appendChild
pub fn[T : IsNode] Element::append_node(
  self : Element,
  child : T,
) -> T raise @JsRuntime.JsError {
  ignore(self.as_node().append_child(child.as_node()))
  child
}

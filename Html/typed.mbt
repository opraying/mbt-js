///|
/// - **Overlay**: raii-async
/// Modern HTML alias for `@Dom.Document` (`HTMLDocument === Document` in browsers).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLDocument
pub type HTMLDocument = @Dom.Document

///|
fn html_event_target(el : HTMLElement) -> @Event.EventTarget? {
  if !@JsRuntime.is_object(el.as_any()) {
    return None
  }
  let et = el.as_event_target()
  if !@JsRuntime.is_object(et.as_any()) ||
    @JsRuntime.js_typeof(et.as_any()["addEventListener"]) != "function" {
    return None
  }
  Some(et)
}

///|
fn[E] on_ui_event(
  el : HTMLElement,
  type_ : String,
  cast_fn : (@Event.Event) -> E?,
  handler : (E) -> Unit,
) -> @JsRuntime.Subscription {
  match html_event_target(el) {
    None => @JsRuntime.Subscription::empty()
    Some(et) =>
      et.on(type_, fn(ev) {
        match cast_fn(ev) {
          Some(typed_ev) => handler(typed_ev)
          None => ()
        }
      })
  }
}

///|
fn on_raw_event(
  el : HTMLElement,
  type_ : String,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  match html_event_target(el) {
    None => @JsRuntime.Subscription::empty()
    Some(et) => et.on(type_, handler)
  }
}

///|
/// Habit helper: listen for `type_` on an `HTMLElement` via
/// `@Event.EventTarget::on` and return a cancellable `@JsRuntime.Subscription`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
pub fn HTMLElement::on(
  self : HTMLElement,
  type_ : String,
  handler : (@Event.Event) -> Unit,
  once? : Bool = false,
  capture? : Bool = false,
  passive? : Bool = false,
) -> @JsRuntime.Subscription {
  match html_event_target(self) {
    None => @JsRuntime.Subscription::empty()
    Some(et) => et.on(type_, handler, once~, capture~, passive~)
  }
}

///|
/// Append any `@Dom.IsNode` child to this `HTMLElement` and return `child`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Node/appendChild
pub fn[T : @Dom.IsNode] HTMLElement::append_node(
  self : HTMLElement,
  child : T,
) -> T raise @JsRuntime.JsError {
  ignore(self.as_node().append_child(child.as_node()))
  child
}

///|
/// Listen for `click` events on this `HTMLElement`.
pub fn HTMLElement::on_click(
  self : HTMLElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(self, "click", fn(ev) { @UiEvent.MouseEvent::cast(ev) }, handler)
}

///|
/// Listen for `dblclick` events on this `HTMLElement`.
pub fn HTMLElement::on_dblclick(
  self : HTMLElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self,
    "dblclick",
    fn(ev) { @UiEvent.MouseEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `keydown` events on this `HTMLElement`.
pub fn HTMLElement::on_keydown(
  self : HTMLElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self,
    "keydown",
    fn(ev) { @UiEvent.KeyboardEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `keyup` events on this `HTMLElement`.
pub fn HTMLElement::on_keyup(
  self : HTMLElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self,
    "keyup",
    fn(ev) { @UiEvent.KeyboardEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `pointerdown` events on this `HTMLElement`.
pub fn HTMLElement::on_pointerdown(
  self : HTMLElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self,
    "pointerdown",
    fn(ev) { @UiEvent.PointerEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `pointermove` events on this `HTMLElement`.
pub fn HTMLElement::on_pointermove(
  self : HTMLElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self,
    "pointermove",
    fn(ev) { @UiEvent.PointerEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `pointerup` events on this `HTMLElement`.
pub fn HTMLElement::on_pointerup(
  self : HTMLElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self,
    "pointerup",
    fn(ev) { @UiEvent.PointerEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `wheel` events on this `HTMLElement`.
pub fn HTMLElement::on_wheel(
  self : HTMLElement,
  handler : (@UiEvent.WheelEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(self, "wheel", fn(ev) { @UiEvent.WheelEvent::cast(ev) }, handler)
}

///|
/// Listen for `focus` events on this `HTMLElement`.
pub fn HTMLElement::on_focus(
  self : HTMLElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(self, "focus", fn(ev) { @UiEvent.FocusEvent::cast(ev) }, handler)
}

///|
/// Listen for `blur` events on this `HTMLElement`.
pub fn HTMLElement::on_blur(
  self : HTMLElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(self, "blur", fn(ev) { @UiEvent.FocusEvent::cast(ev) }, handler)
}

///|
fn on_composition_event(
  el : HTMLElement,
  type_ : String,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    el,
    type_,
    fn(ev) { @UiEvent.CompositionEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `compositionstart` events on this `HTMLElement`.
pub fn HTMLElement::on_composition_start(
  self : HTMLElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_composition_event(self, "compositionstart", handler)
}

///|
/// Listen for `compositionupdate` events on this `HTMLElement`.
pub fn HTMLElement::on_composition_update(
  self : HTMLElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_composition_event(self, "compositionupdate", handler)
}

///|
/// Listen for `compositionend` events on this `HTMLElement`.
pub fn HTMLElement::on_composition_end(
  self : HTMLElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_composition_event(self, "compositionend", handler)
}

///|
pub fn HTMLButtonElement::on_click(
  self : HTMLButtonElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_click(handler)
}

///|
pub fn HTMLButtonElement::on_dblclick(
  self : HTMLButtonElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_dblclick(handler)
}

///|
pub fn HTMLButtonElement::on_keydown(
  self : HTMLButtonElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keydown(handler)
}

///|
pub fn HTMLButtonElement::on_keyup(
  self : HTMLButtonElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keyup(handler)
}

///|
pub fn HTMLButtonElement::on_pointerdown(
  self : HTMLButtonElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerdown(handler)
}

///|
pub fn HTMLButtonElement::on_pointermove(
  self : HTMLButtonElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointermove(handler)
}

///|
pub fn HTMLButtonElement::on_pointerup(
  self : HTMLButtonElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerup(handler)
}

///|
pub fn HTMLButtonElement::on_wheel(
  self : HTMLButtonElement,
  handler : (@UiEvent.WheelEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_wheel(handler)
}

///|
pub fn HTMLButtonElement::on_focus(
  self : HTMLButtonElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_focus(handler)
}

///|
pub fn HTMLButtonElement::on_blur(
  self : HTMLButtonElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_blur(handler)
}

///|
pub fn HTMLInputElement::on_click(
  self : HTMLInputElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_click(handler)
}

///|
pub fn HTMLInputElement::on_dblclick(
  self : HTMLInputElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_dblclick(handler)
}

///|
pub fn HTMLInputElement::on_keydown(
  self : HTMLInputElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keydown(handler)
}

///|
pub fn HTMLInputElement::on_keyup(
  self : HTMLInputElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keyup(handler)
}

///|
pub fn HTMLInputElement::on_pointerdown(
  self : HTMLInputElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerdown(handler)
}

///|
pub fn HTMLInputElement::on_pointermove(
  self : HTMLInputElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointermove(handler)
}

///|
pub fn HTMLInputElement::on_pointerup(
  self : HTMLInputElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerup(handler)
}

///|
pub fn HTMLInputElement::on_wheel(
  self : HTMLInputElement,
  handler : (@UiEvent.WheelEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_wheel(handler)
}

///|
pub fn HTMLInputElement::on_focus(
  self : HTMLInputElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_focus(handler)
}

///|
pub fn HTMLInputElement::on_blur(
  self : HTMLInputElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_blur(handler)
}

///|
/// Listen for `input` events on this `HTMLInputElement`.
pub fn HTMLInputElement::on_input(
  self : HTMLInputElement,
  handler : (@UiEvent.InputEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self.as_html_element(),
    "input",
    fn(ev) { @UiEvent.InputEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `change` events on this `HTMLInputElement`.
pub fn HTMLInputElement::on_change(
  self : HTMLInputElement,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  on_raw_event(self.as_html_element(), "change", handler)
}

///|
/// Listen for `compositionstart` events on this `HTMLInputElement`.
pub fn HTMLInputElement::on_composition_start(
  self : HTMLInputElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_composition_start(handler)
}

///|
/// Listen for `compositionupdate` events on this `HTMLInputElement`.
pub fn HTMLInputElement::on_composition_update(
  self : HTMLInputElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_composition_update(handler)
}

///|
/// Listen for `compositionend` events on this `HTMLInputElement`.
pub fn HTMLInputElement::on_composition_end(
  self : HTMLInputElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_composition_end(handler)
}

///|
pub fn HTMLTextAreaElement::on_click(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_click(handler)
}

///|
pub fn HTMLTextAreaElement::on_dblclick(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_dblclick(handler)
}

///|
pub fn HTMLTextAreaElement::on_keydown(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keydown(handler)
}

///|
pub fn HTMLTextAreaElement::on_keyup(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keyup(handler)
}

///|
pub fn HTMLTextAreaElement::on_pointerdown(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerdown(handler)
}

///|
pub fn HTMLTextAreaElement::on_pointermove(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointermove(handler)
}

///|
pub fn HTMLTextAreaElement::on_pointerup(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerup(handler)
}

///|
pub fn HTMLTextAreaElement::on_wheel(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.WheelEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_wheel(handler)
}

///|
pub fn HTMLTextAreaElement::on_focus(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_focus(handler)
}

///|
pub fn HTMLTextAreaElement::on_blur(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_blur(handler)
}

///|
/// Listen for `input` events on this `HTMLTextAreaElement`.
pub fn HTMLTextAreaElement::on_input(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.InputEvent) -> Unit,
) -> @JsRuntime.Subscription {
  on_ui_event(
    self.as_html_element(),
    "input",
    fn(ev) { @UiEvent.InputEvent::cast(ev) },
    handler,
  )
}

///|
/// Listen for `change` events on this `HTMLTextAreaElement`.
pub fn HTMLTextAreaElement::on_change(
  self : HTMLTextAreaElement,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  on_raw_event(self.as_html_element(), "change", handler)
}

///|
/// Listen for `compositionstart` events on this `HTMLTextAreaElement`.
pub fn HTMLTextAreaElement::on_composition_start(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_composition_start(handler)
}

///|
/// Listen for `compositionupdate` events on this `HTMLTextAreaElement`.
pub fn HTMLTextAreaElement::on_composition_update(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_composition_update(handler)
}

///|
/// Listen for `compositionend` events on this `HTMLTextAreaElement`.
pub fn HTMLTextAreaElement::on_composition_end(
  self : HTMLTextAreaElement,
  handler : (@UiEvent.CompositionEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_composition_end(handler)
}

///|
pub fn HTMLSelectElement::on_click(
  self : HTMLSelectElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_click(handler)
}

///|
pub fn HTMLSelectElement::on_dblclick(
  self : HTMLSelectElement,
  handler : (@UiEvent.MouseEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_dblclick(handler)
}

///|
pub fn HTMLSelectElement::on_keydown(
  self : HTMLSelectElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keydown(handler)
}

///|
pub fn HTMLSelectElement::on_keyup(
  self : HTMLSelectElement,
  handler : (@UiEvent.KeyboardEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_keyup(handler)
}

///|
pub fn HTMLSelectElement::on_pointerdown(
  self : HTMLSelectElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerdown(handler)
}

///|
pub fn HTMLSelectElement::on_pointermove(
  self : HTMLSelectElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointermove(handler)
}

///|
pub fn HTMLSelectElement::on_pointerup(
  self : HTMLSelectElement,
  handler : (@UiEvent.PointerEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_pointerup(handler)
}

///|
pub fn HTMLSelectElement::on_wheel(
  self : HTMLSelectElement,
  handler : (@UiEvent.WheelEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_wheel(handler)
}

///|
pub fn HTMLSelectElement::on_focus(
  self : HTMLSelectElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_focus(handler)
}

///|
pub fn HTMLSelectElement::on_blur(
  self : HTMLSelectElement,
  handler : (@UiEvent.FocusEvent) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_html_element().on_blur(handler)
}

///|
/// Listen for `change` events on this `HTMLSelectElement`.
pub fn HTMLSelectElement::on_change(
  self : HTMLSelectElement,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  on_raw_event(self.as_html_element(), "change", handler)
}

///|
/// Listen for `submit` events on this `HTMLFormElement`.
pub fn HTMLFormElement::on_submit(
  self : HTMLFormElement,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  on_raw_event(self.as_html_element(), "submit", handler)
}

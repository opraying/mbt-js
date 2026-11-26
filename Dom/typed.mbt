///|
/// - **Overlay**: raii-async
/// Habit helper: listen for `type_` on an `Element` via `@Event.EventTarget::on`
/// and return a cancellable `@JsRuntime.Subscription`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener
pub fn Element::on(
  self : Element,
  type_ : String,
  handler : (@Event.Event) -> Unit,
  once~ : Bool = false,
  capture~ : Bool = false,
  passive~ : Bool = false,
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
  once~ : Bool = false,
  capture~ : Bool = false,
  passive~ : Bool = false,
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
  once~ : Bool = false,
  capture~ : Bool = false,
  passive~ : Bool = false,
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

///|
fn read_number_prop(obj : @JsRuntime.Any, key : String) -> Double? {
  let v = obj.get_prop(key)
  if @JsRuntime.js_typeof(v) == "number" {
    let d : Double = v.cast()
    if d == d {
      Some(d)
    } else {
      None
    }
  } else {
    None
  }
}

///|
fn read_drop_coords(el : Element, raw_ev : @JsRuntime.Any) -> (Double, Double) {
  if read_number_prop(raw_ev, "clientX") is Some(cx) &&
    read_number_prop(raw_ev, "clientY") is Some(cy) {
    let raw_el = el.as_any()
    if @JsRuntime.is_object(raw_el) &&
      @JsRuntime.js_typeof(raw_el.get_prop("getBoundingClientRect")) ==
      "function" {
      let rect = el.get_bounding_client_rect().as_any() catch {
          _ => @JsRuntime.undefined()
        }
      if @JsRuntime.is_object(rect) {
        let left = match read_number_prop(rect, "left") {
          Some(v) => v
          None => read_number_prop(rect, "x").unwrap_or(0.0)
        }
        let top = match read_number_prop(rect, "top") {
          Some(v) => v
          None => read_number_prop(rect, "y").unwrap_or(0.0)
        }
        return (cx - left, cy - top)
      }
    }
    return (cx, cy)
  }
  (
    read_number_prop(raw_ev, "offsetX").unwrap_or(0.0),
    read_number_prop(raw_ev, "offsetY").unwrap_or(0.0),
  )
}

///|
fn set_style_prop(
  el : Element,
  name : String,
  value : String,
  remove_empty : Bool,
) -> Unit {
  let raw_el = el.as_any()
  if !@JsRuntime.is_object(raw_el) {
    return
  }
  let style = raw_el.get_prop("style")
  if !@JsRuntime.is_object(style) {
    return
  }
  if remove_empty &&
    value == "" &&
    @JsRuntime.js_typeof(style.get_prop("removeProperty")) == "function" {
    ignore(
      @JsRuntime.try_sync(fn() {
        style.call("removeProperty", [@JsRuntime.any(name)])
      }) catch {
        _ => @JsRuntime.undefined()
      },
    )
  } else if @JsRuntime.js_typeof(style.get_prop("setProperty")) == "function" {
    ignore(
      @JsRuntime.try_sync(fn() {
        style.call("setProperty", [@JsRuntime.any(name), @JsRuntime.any(value)])
      }) catch {
        _ => @JsRuntime.undefined()
      },
    )
  }
}

///|
/// Set an inline CSS style property on this `Element` (`el.style.setProperty`),
/// or remove it when `value == ""` and `removeProperty` is present. No-op if
/// the element has no `style` object.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CSSStyleDeclaration/setProperty
pub fn Element::set_style_property(
  self : Element,
  name : String,
  value : String,
) -> Unit {
  set_style_prop(self, name, value, true)
}

///|
/// Set the inline CSS `cursor` style property (`style.setProperty("cursor", cursor)`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/CSS/cursor
pub fn Element::set_cursor(self : Element, cursor : String) -> Unit {
  set_style_prop(self, "cursor", cursor, false)
}

///|
/// Return `(x, y, width, height)` from `getBoundingClientRect()`, defaulting to
/// `(0.0, 0.0, 0.0, 0.0)` when `getBoundingClientRect` is unavailable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/getBoundingClientRect
pub fn Element::bounding_rect_xywh(
  self : Element,
) -> (Double, Double, Double, Double) {
  let raw_el = self.as_any()
  if !@JsRuntime.is_object(raw_el) ||
    @JsRuntime.js_typeof(raw_el.get_prop("getBoundingClientRect")) != "function" {
    return (0.0, 0.0, 0.0, 0.0)
  }
  let rect = self.get_bounding_client_rect().as_any() catch {
      _ => return (0.0, 0.0, 0.0, 0.0)
    }
  if !@JsRuntime.is_object(rect) {
    return (0.0, 0.0, 0.0, 0.0)
  }
  let x = match read_number_prop(rect, "x") {
    Some(v) => v
    None => read_number_prop(rect, "left").unwrap_or(0.0)
  }
  let y = match read_number_prop(rect, "y") {
    Some(v) => v
    None => read_number_prop(rect, "top").unwrap_or(0.0)
  }
  let w = read_number_prop(rect, "width").unwrap_or(0.0)
  let h = read_number_prop(rect, "height").unwrap_or(0.0)
  (x, y, w, h)
}

///|
/// Synchronously offset `scrollLeft` and `scrollTop` by `(dx, dy)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/scrollLeft
pub fn Element::scroll_by_xy(self : Element, dx : Double, dy : Double) -> Unit {
  if !@JsRuntime.is_object(self.as_any()) {
    return
  }
  self.set_scroll_left(self.scroll_left() + dx)
  self.set_scroll_top(self.scroll_top() + dy)
}

///|
fn safe_prevent_default(ev : @Event.Event) -> Unit {
  let raw = ev.as_any()
  if @JsRuntime.is_object(raw) &&
    @JsRuntime.js_typeof(raw.get_prop("preventDefault")) == "function" {
    ev.prevent_default() catch {
      _ => ()
    }
  }
}

///|
fn read_drop_files(raw_ev : @JsRuntime.Any) -> Array[@Blob.File] {
  let out : Array[@Blob.File] = []
  let fl = raw_ev.get_prop("dataTransfer").get_prop("files")
  if !@JsRuntime.is_object(fl) {
    return out
  }
  let len = match read_number_prop(fl, "length") {
    Some(d) => if d > 0.0 { d.to_int() } else { 0 }
    None => 0
  }
  let has_item = @JsRuntime.js_typeof(fl.get_prop("item")) == "function"
  for i in 0..<len {
    let mut f = fl.get_index(i)
    if !@JsRuntime.is_object(f) && has_item {
      f = @JsRuntime.try_sync(fn() { fl.call("item", [@JsRuntime.any(i)]) }) catch {
        _ => @JsRuntime.undefined()
      }
    }
    if @JsRuntime.is_object(f) {
      out.push(@JsRuntime.from_any(f))
    }
  }
  out
}

///|
fn can_listen(el : Element) -> Bool {
  let raw_el = el.as_any()
  @JsRuntime.is_object(raw_el) &&
  @JsRuntime.js_typeof(raw_el.get_prop("addEventListener")) == "function"
}

///|
/// Listen for `"contextmenu"` events on this `Element`, extract `(clientX, clientY)`,
/// and call `preventDefault()` whenever `handler(x, y)` returns `true`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/contextmenu_event
pub fn Element::on_context_menu(
  self : Element,
  handler : (Double, Double) -> Bool,
) -> @JsRuntime.Subscription {
  if !can_listen(self) {
    return @JsRuntime.Subscription::empty()
  }
  self.on("contextmenu", fn(ev) {
    let raw_ev = ev.as_any()
    let x = read_number_prop(raw_ev, "clientX").unwrap_or(0.0)
    let y = read_number_prop(raw_ev, "clientY").unwrap_or(0.0)
    if handler(x, y) {
      safe_prevent_default(ev)
    }
  })
}

///|
/// Listen for HTML5 file drops on this `Element`: cancels `dragover` default
/// so drops are accepted, cancels `drop` default, extracts `dataTransfer.files`
/// and coordinates `(x, y)` (element-relative when `getBoundingClientRect()` is
/// available), and invokes `handler(files, x, y)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLElement/drop_event
pub fn Element::on_file_drop(
  self : Element,
  handler : (Array[@Blob.File], Double, Double) -> Unit,
) -> @JsRuntime.Subscription {
  if !can_listen(self) {
    return @JsRuntime.Subscription::empty()
  }
  let sub_over = self.on("dragover", fn(ev) { safe_prevent_default(ev) })
  let sub_drop = self.on("drop", fn(ev) {
    let raw_ev = ev.as_any()
    safe_prevent_default(ev)
    let files = read_drop_files(raw_ev)
    let (x, y) = read_drop_coords(self, raw_ev)
    handler(files, x, y)
  })
  @JsRuntime.Subscription::combine([sub_over, sub_drop])
}

///|
/// Listen for the full HTML5 drag-and-drop lifecycle on this `Element`
/// (`dragenter`, `dragover`, `dragleave`, `drop`) with element-relative `(x, y)`
/// coordinates. Calls `preventDefault()` on `dragover` whenever `on_over(x, y)`
/// returns `true`, and always calls `preventDefault()` on `drop`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTML_Drag_and_Drop_API
pub fn Element::on_drag_lifecycle(
  self : Element,
  on_enter~ : (Double, Double) -> Unit = fn(_, _) {  },
  on_over~ : (Double, Double) -> Bool = fn(_, _) { false },
  on_leave~ : () -> Unit = fn() {  },
  on_drop~ : (Array[@Blob.File], Double, Double) -> Unit = fn(_, _, _) {  },
) -> @JsRuntime.Subscription {
  if !can_listen(self) {
    return @JsRuntime.Subscription::empty()
  }
  let sub_enter = self.on("dragenter", fn(ev) {
    let (x, y) = read_drop_coords(self, ev.as_any())
    on_enter(x, y)
  })
  let sub_over = self.on("dragover", fn(ev) {
    let (x, y) = read_drop_coords(self, ev.as_any())
    if on_over(x, y) {
      safe_prevent_default(ev)
    }
  })
  let sub_leave = self.on("dragleave", fn(_ev) { on_leave() })
  let sub_drop = self.on("drop", fn(ev) {
    let raw_ev = ev.as_any()
    safe_prevent_default(ev)
    let files = read_drop_files(raw_ev)
    let (x, y) = read_drop_coords(self, raw_ev)
    on_drop(files, x, y)
  })
  @JsRuntime.Subscription::combine([sub_enter, sub_over, sub_leave, sub_drop])
}

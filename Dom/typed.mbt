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
extern "js" fn ffi_drop_coords(el : Element, ev : @JsRuntime.Any) -> FixedArray[Double] =
  #| (el, ev) => {
  #|   const num = (o, k) => { const v = o == null ? undefined : o[k]; return typeof v === "number" && v === v ? v : undefined; };
  #|   const cx = num(ev, "clientX");
  #|   const cy = num(ev, "clientY");
  #|   if (cx !== undefined && cy !== undefined) {
  #|     if (el != null && typeof el === "object" && typeof el.getBoundingClientRect === "function") {
  #|       try {
  #|         const r = el.getBoundingClientRect();
  #|         if (r != null && typeof r === "object") {
  #|           return [cx - (num(r, "left") ?? num(r, "x") ?? 0), cy - (num(r, "top") ?? num(r, "y") ?? 0)];
  #|         }
  #|       } catch (_) {}
  #|     }
  #|     return [cx, cy];
  #|   }
  #|   return [num(ev, "offsetX") ?? 0, num(ev, "offsetY") ?? 0];
  #| }

///|
fn read_drop_coords(el : Element, raw_ev : @JsRuntime.Any) -> (Double, Double) {
  let xy = ffi_drop_coords(el, raw_ev)
  (xy[0], xy[1])
}

///|
extern "js" fn ffi_set_style_prop(
  el : Element,
  name : String,
  value : String,
  remove_empty : Bool,
) -> Unit =
  #| (el, name, value, removeEmpty) => {
  #|   if (el == null || typeof el !== "object") return;
  #|   const style = el.style;
  #|   if (style == null || typeof style !== "object") return;
  #|   try {
  #|     if (removeEmpty && value === "" && typeof style.removeProperty === "function") {
  #|       style.removeProperty(name);
  #|     } else if (typeof style.setProperty === "function") {
  #|       style.setProperty(name, value);
  #|     }
  #|   } catch (_) {}
  #| }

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
  ffi_set_style_prop(self, name, value, true)
}

///|
/// Set the inline CSS `cursor` style property (`style.setProperty("cursor", cursor)`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/CSS/cursor
pub fn Element::set_cursor(self : Element, cursor : String) -> Unit {
  ffi_set_style_prop(self, "cursor", cursor, false)
}

///|
extern "js" fn ffi_bounding_rect_xywh(el : Element) -> FixedArray[Double] =
  #| (el) => {
  #|   if (el == null || typeof el !== "object" || typeof el.getBoundingClientRect !== "function") return [0, 0, 0, 0];
  #|   let r;
  #|   try { r = el.getBoundingClientRect(); } catch (_) { return [0, 0, 0, 0]; }
  #|   if (r == null || typeof r !== "object") return [0, 0, 0, 0];
  #|   const num = (k) => { const v = r[k]; return typeof v === "number" && v === v ? v : undefined; };
  #|   return [num("x") ?? num("left") ?? 0, num("y") ?? num("top") ?? 0, num("width") ?? 0, num("height") ?? 0];
  #| }

///|
/// Return `(x, y, width, height)` from `getBoundingClientRect()`, defaulting to
/// `(0.0, 0.0, 0.0, 0.0)` when `getBoundingClientRect` is unavailable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/getBoundingClientRect
pub fn Element::bounding_rect_xywh(
  self : Element,
) -> (Double, Double, Double, Double) {
  let r = ffi_bounding_rect_xywh(self)
  (r[0], r[1], r[2], r[3])
}

///|
/// Synchronously offset `scrollLeft` and `scrollTop` by `(dx, dy)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/scrollLeft
pub fn Element::scroll_by_xy(
  self : Element,
  dx : Double,
  dy : Double,
) -> Unit {
  if !@JsRuntime.is_object(self.as_any()) {
    return
  }
  self.set_scroll_left(self.scroll_left() + dx)
  self.set_scroll_top(self.scroll_top() + dy)
}

///|
extern "js" fn ffi_safe_prevent_default(ev : @Event.Event) -> Unit =
  #| (ev) => { try { if (ev != null && typeof ev.preventDefault === "function") ev.preventDefault(); } catch (_) {} }

///|
fn safe_prevent_default(ev : @Event.Event) -> Unit {
  ffi_safe_prevent_default(ev)
}

///|
extern "js" fn ffi_read_drop_files(raw_ev : @JsRuntime.Any) -> FixedArray[@Blob.File] =
  #| (ev) => {
  #|   const out = [];
  #|   const fl = ev?.dataTransfer?.files;
  #|   if (fl != null && typeof fl === "object") {
  #|     const len = typeof fl.length === "number" && fl.length === fl.length ? (fl.length | 0) : 0;
  #|     for (let i = 0; i < len; i++) {
  #|       let f = fl[i];
  #|       if ((f == null || typeof f !== "object") && typeof fl.item === "function") {
  #|         try { f = fl.item(i); } catch (_) { f = undefined; }
  #|       }
  #|       if (f != null && typeof f === "object") out.push(f);
  #|     }
  #|   }
  #|   return out;
  #| }

///|
fn read_drop_files(raw_ev : @JsRuntime.Any) -> Array[@Blob.File] {
  Array::from_fixed_array(ffi_read_drop_files(raw_ev))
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
  on_enter? : (Double, Double) -> Unit = fn(_, _) {},
  on_over? : (Double, Double) -> Bool = fn(_, _) { false },
  on_leave? : () -> Unit = fn() {},
  on_drop? : (Array[@Blob.File], Double, Double) -> Unit = fn(_, _, _) {},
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

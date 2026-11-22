///|
test "Html is_available guard and HTMLDocument alias" {
  assert_false(@Html.is_available())
  let _doc : @Html.HTMLDocument? = None
  ignore(_doc)
}

///|
extern "js" fn make_fake_html_element() -> @JsRuntime.Any =
  #| () => {
  #|   const m = new Map();
  #|   return {
  #|     style: {
  #|       setProperty(k, v) { m.set(k, String(v)); },
  #|       getPropertyValue(k) { return m.get(k) || ""; },
  #|     },
  #|   };
  #| }

///|
test "HTMLElement::style returns CSSStyleDeclaration" {
  let el : @Html.HTMLElement = @JsRuntime.from_any(make_fake_html_element())
  let style : @Css.CSSStyleDeclaration = el.style()
  style.set_property("display", "flex")
  assert_eq(style.get_property_value("display"), "flex")
  // Non-EventTarget mock safely yields empty subscription
  let sub = el.on_click(fn(_ev) { () })
  assert_false(sub.is_active())
}

///|
extern "js" fn install_fake_ui_events() -> @JsRuntime.Any =
  #| () => {
  #|   globalThis.__orig_ui_ev = {
  #|     MouseEvent: globalThis.MouseEvent,
  #|     KeyboardEvent: globalThis.KeyboardEvent,
  #|     InputEvent: globalThis.InputEvent,
  #|   };
  #|   class MouseEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.clientX = init.clientX || 0; this.clientY = init.clientY || 0; }
  #|   }
  #|   class KeyboardEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.key = init.key || ""; }
  #|   }
  #|   class InputEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.data = init.data ?? null; }
  #|   }
  #|   globalThis.MouseEvent = MouseEvent;
  #|   globalThis.KeyboardEvent = KeyboardEvent;
  #|   globalThis.InputEvent = InputEvent;
  #|   class FakeEl extends EventTarget {
  #|     constructor() { super(); this.value = ""; }
  #|   }
  #|   return {
  #|     btn: new FakeEl(),
  #|     input: new FakeEl(),
  #|     form: new FakeEl(),
  #|     makeClick: (x, y) => new MouseEvent("click", { clientX: x, clientY: y }),
  #|     makeKeyDown: (k) => new KeyboardEvent("keydown", { key: k }),
  #|     makeInput: (d) => new InputEvent("input", { data: d }),
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_ui_events() -> Unit =
  #| () => {
  #|   const o = globalThis.__orig_ui_ev;
  #|   if (!o) return;
  #|   for (const k of ["MouseEvent", "KeyboardEvent", "InputEvent"]) {
  #|     if (o[k] === undefined) delete globalThis[k];
  #|     else globalThis[k] = o[k];
  #|   }
  #|   delete globalThis.__orig_ui_ev;
  #| }

///|
test "Html typed UI event helpers (on_click, on_keydown, on_input, on_change, on_submit)" {
  let bag = install_fake_ui_events()
  let btn : @Html.HTMLButtonElement = @JsRuntime.from_any(bag["btn"])
  let input : @Html.HTMLInputElement = @JsRuntime.from_any(bag["input"])
  let form : @Html.HTMLFormElement = @JsRuntime.from_any(bag["form"])

  let coords : Array[(Int, Int)] = []
  let sub_click = btn.on_click(fn(me) { coords.push((me.client_x(), me.client_y())) })
  let keys : Array[String] = []
  let sub_key = btn.on_keydown(fn(ke) { keys.push(ke.key()) })
  let inputs : Array[String?] = []
  let sub_in = input.on_input(fn(ie) { inputs.push(ie.data()) })
  let changed : Ref[Int] = { val: 0 }
  let sub_chg = input.on_change(fn(_e) { changed.val += 1 })
  let submitted : Ref[Int] = { val: 0 }
  let sub_sub = form.on_submit(fn(_e) { submitted.val += 1 })

  let click_ev : @Event.Event = @JsRuntime.from_any(
    bag.call("makeClick", [@JsRuntime.any(12), @JsRuntime.any(34)]),
  )
  ignore(btn.dispatch_event(click_ev))
  let key_ev : @Event.Event = @JsRuntime.from_any(
    bag.call("makeKeyDown", [@JsRuntime.any("Enter")]),
  )
  ignore(btn.dispatch_event(key_ev))
  let in_ev : @Event.Event = @JsRuntime.from_any(
    bag.call("makeInput", [@JsRuntime.any("a")]),
  )
  ignore(input.dispatch_event(in_ev))
  ignore(input.dispatch_event(@Event.Event::new("change")))
  ignore(form.dispatch_event(@Event.Event::new("submit")))

  assert_eq(coords, [(12, 34)])
  assert_eq(keys, ["Enter"])
  assert_eq(inputs, [Some("a")])
  assert_eq(changed.val, 1)
  assert_eq(submitted.val, 1)

  let combined = @JsRuntime.Subscription::combine([
    sub_click, sub_key, sub_in, sub_chg, sub_sub,
  ])
  assert_true(combined.is_active())
  combined.cancel()
  assert_false(combined.is_active())
  uninstall_fake_ui_events()
}

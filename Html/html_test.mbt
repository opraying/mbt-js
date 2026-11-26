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
  #|     CompositionEvent: globalThis.CompositionEvent,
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
  #|   class CompositionEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.data = init.data ?? ""; }
  #|   }
  #|   globalThis.MouseEvent = MouseEvent;
  #|   globalThis.KeyboardEvent = KeyboardEvent;
  #|   globalThis.InputEvent = InputEvent;
  #|   globalThis.CompositionEvent = CompositionEvent;
  #|   class FakeEl extends EventTarget {
  #|     constructor() { super(); this.value = ""; }
  #|   }
  #|   return {
  #|     div: new FakeEl(),
  #|     btn: new FakeEl(),
  #|     input: new FakeEl(),
  #|     textarea: new FakeEl(),
  #|     form: new FakeEl(),
  #|     makeClick: (x, y) => new MouseEvent("click", { clientX: x, clientY: y }),
  #|     makeKeyDown: (k) => new KeyboardEvent("keydown", { key: k }),
  #|     makeInput: (d) => new InputEvent("input", { data: d }),
  #|     makeComp: (t, d) => new CompositionEvent(t, { data: d }),
  #|   };
  #| }
  #|

///|
extern "js" fn uninstall_fake_ui_events() -> Unit =
  #| () => {
  #|   const o = globalThis.__orig_ui_ev;
  #|   if (!o) return;
  #|   for (const k of ["MouseEvent", "KeyboardEvent", "InputEvent", "CompositionEvent"]) {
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

  let coords : Array[(Int32, Int32)] = []
  let sub_click = btn.on_click(fn(me) {
    coords.push((me.client_x(), me.client_y()))
  })
  let keys : Array[String] = []
  let sub_key = btn.on_keydown(fn(ke) { keys.push(ke.key()) })
  let inputs : Array[String?] = []
  let sub_in = input.on_input(fn(ie) { inputs.push(ie.data()) })
  let changed : Ref[Int32] = { val: 0, }
  let sub_chg = input.on_change(fn(_e) { changed.val += 1 })
  let submitted : Ref[Int32] = { val: 0, }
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

///|
test "Html typed IME composition helpers (on_composition_start, on_composition_update, on_composition_end)" {
  let bag = install_fake_ui_events()
  let el : @Html.HTMLElement = @JsRuntime.from_any(bag["div"])
  let input : @Html.HTMLInputElement = @JsRuntime.from_any(bag["input"])
  let textarea : @Html.HTMLTextAreaElement = @JsRuntime.from_any(
    bag["textarea"],
  )

  let el_log : Array[String] = []
  let input_log : Array[String] = []
  let ta_log : Array[String] = []

  let subs = [
    el.on_composition_start(fn(ce) { el_log.push("start:" + ce.data()) }),
    el.on_composition_update(fn(ce) { el_log.push("update:" + ce.data()) }),
    el.on_composition_end(fn(ce) { el_log.push("end:" + ce.data()) }),
    input.on_composition_start(fn(ce) { input_log.push("start:" + ce.data()) }),
    input.on_composition_update(fn(ce) { input_log.push("update:" + ce.data()) }),
    input.on_composition_end(fn(ce) { input_log.push("end:" + ce.data()) }),
    textarea.on_composition_start(fn(ce) { ta_log.push("start:" + ce.data()) }),
    textarea.on_composition_update(fn(ce) { ta_log.push("update:" + ce.data()) }),
    textarea.on_composition_end(fn(ce) { ta_log.push("end:" + ce.data()) }),
  ]

  let send = fn(
    target : @Html.HTMLElement,
    kind : String,
    data : String,
  ) raise {
    let ev : @Event.Event = @JsRuntime.from_any(
      bag.call("makeComp", [@JsRuntime.any(kind), @JsRuntime.any(data)]),
    )
    ignore(target.dispatch_event(ev))
  }

  send(el, "compositionstart", "")
  send(el, "compositionupdate", "ni")
  send(el, "compositionend", "你")
  // Plain Event (not CompositionEvent) is ignored by cast
  ignore(el.dispatch_event(@Event.Event::new("compositionstart")))

  send(input.as_html_element(), "compositionstart", "")
  send(input.as_html_element(), "compositionupdate", "nihao")
  send(input.as_html_element(), "compositionend", "你好")

  send(textarea.as_html_element(), "compositionstart", "")
  send(textarea.as_html_element(), "compositionupdate", "shijie")
  send(textarea.as_html_element(), "compositionend", "世界")

  assert_eq(el_log, ["start:", "update:ni", "end:你"])
  assert_eq(input_log, ["start:", "update:nihao", "end:你好"])
  assert_eq(ta_log, ["start:", "update:shijie", "end:世界"])

  let combined = @JsRuntime.Subscription::combine(subs)
  assert_true(combined.is_active())
  combined.cancel()
  assert_false(combined.is_active())
  send(el, "compositionend", "ignored")
  assert_eq(el_log.length(), 3)
  uninstall_fake_ui_events()
}

///|
test "Html generated .on(...) Subscription and AddEventListenerOptions.signal" {
  let bag = install_fake_ui_events()
  let btn : @Html.HTMLButtonElement = @JsRuntime.from_any(bag["btn"])
  let pings : Ref[Int32] = { val: 0, }
  let sub = btn.on("ping", fn(_ev) { pings.val += 1 })
  assert_true(sub.is_active())
  ignore(btn.dispatch_event(@Event.Event::new("ping")))
  assert_eq(pings.val, 1)
  sub.cancel()
  assert_false(sub.is_active())
  ignore(btn.dispatch_event(@Event.Event::new("ping")))
  assert_eq(pings.val, 1)

  let ctrl = @Abort.AbortController::new()
  let pongs : Ref[Int32] = { val: 0, }
  btn.add_event_listener(
    "pong",
    @JsRuntime.from_fn1(fn(_ev : @Event.Event) { pongs.val += 1 }),
    signal=ctrl.signal(),
  )
  ignore(btn.dispatch_event(@Event.Event::new("pong")))
  assert_eq(pongs.val, 1)
  ctrl.abort()
  ignore(btn.dispatch_event(@Event.Event::new("pong")))
  assert_eq(pongs.val, 1)
  uninstall_fake_ui_events()
}

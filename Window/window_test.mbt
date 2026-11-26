///|
test "Window is_available guard on Node" {
  if !@Window.is_available() {
    let e = try {
      ignore(@Window.window())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
}

///|
extern "js" fn install_fake_realm_dom(
  with_body : Bool,
  with_doc_el : Bool,
) -> @JsRuntime.Any =
  #| (withBody, withDocEl) => {
  #|   globalThis.__orig_window_realm_dom = {
  #|     Window: globalThis.Window,
  #|     HTMLIFrameElement: globalThis.HTMLIFrameElement,
  #|   };
  #|   class OuterWindow {}
  #|   class RealmWindow {
  #|     constructor() {
  #|       this.document = { tag: "realm-doc" };
  #|       this.eval = (code) => new Function("realm", `with (realm) { return (${code}); }`)(this);
  #|     }
  #|   }
  #|   class FakeNode {
  #|     constructor(tag) {
  #|       this.tagName = tag;
  #|       this.children = [];
  #|       this.parentNode = null;
  #|     }
  #|     appendChild(child) {
  #|       child.parentNode = this;
  #|       this.children.push(child);
  #|       return child;
  #|     }
  #|     remove() {
  #|       if (this.parentNode) {
  #|         const idx = this.parentNode.children.indexOf(this);
  #|         if (idx >= 0) this.parentNode.children.splice(idx, 1);
  #|         this.parentNode = null;
  #|       }
  #|       this.removeCalls = (this.removeCalls || 0) + 1;
  #|     }
  #|   }
  #|   class HTMLIFrameElement extends FakeNode {
  #|     constructor() {
  #|       super("IFRAME");
  #|       this.src = "";
  #|       this.tabIndex = 0;
  #|       this.style = { cssText: "" };
  #|       this._attrs = new Map();
  #|       this.contentWindow = null;
  #|       this.removeCalls = 0;
  #|     }
  #|     setAttribute(k, v) { this._attrs.set(k, String(v)); }
  #|     getAttribute(k) { return this._attrs.has(k) ? this._attrs.get(k) : null; }
  #|   }
  #|   globalThis.Window = OuterWindow;
  #|   globalThis.HTMLIFrameElement = HTMLIFrameElement;
  #|   const body = withBody ? new FakeNode("BODY") : null;
  #|   const docEl = withDocEl ? new FakeNode("HTML") : null;
  #|   const doc = {
  #|     body,
  #|     documentElement: docEl,
  #|     lastIframe: null,
  #|     nextContentWindowMode: "realm",
  #|     createElement(tag) {
  #|       if (tag !== "iframe") return new FakeNode(tag.toUpperCase());
  #|       const iframe = new HTMLIFrameElement();
  #|       if (doc.nextContentWindowMode === "realm") {
  #|         iframe.contentWindow = new RealmWindow();
  #|       } else if (doc.nextContentWindowMode === "invalid") {
  #|         iframe.contentWindow = { notAWindow: true };
  #|       } else {
  #|         iframe.contentWindow = null;
  #|       }
  #|       doc.lastIframe = iframe;
  #|       return iframe;
  #|     },
  #|   };
  #|   return doc;
  #| }

///|
extern "js" fn uninstall_fake_realm_dom() -> Unit =
  #| () => {
  #|   const orig = globalThis.__orig_window_realm_dom;
  #|   if (!orig) return;
  #|   if (orig.Window === undefined) delete globalThis.Window;
  #|   else globalThis.Window = orig.Window;
  #|   if (orig.HTMLIFrameElement === undefined) delete globalThis.HTMLIFrameElement;
  #|   else globalThis.HTMLIFrameElement = orig.HTMLIFrameElement;
  #|   delete globalThis.__orig_window_realm_dom;
  #| }

///|
extern "js" fn make_detached_iframe(with_realm : Bool) -> @JsRuntime.Any =
  #| (withRealm) => {
  #|   class CrossRealmWin {
  #|     constructor() {
  #|       this.document = {};
  #|       this.eval = (c) => c;
  #|     }
  #|   }
  #|   return {
  #|     contentWindow: withRealm ? new CrossRealmWin() : { document: null },
  #|   };
  #| }

///|
test "Window::from_iframe works across realms without instanceof Window" {
  let doc_any = install_fake_realm_dom(true, true)
  ignore(doc_any)
  let iframe_ok : @Html.HTMLIFrameElement = @JsRuntime.from_any(
    make_detached_iframe(true),
  )
  let raw_cw = iframe_ok.content_window().unwrap()
  // Distinct prototype: Window::cast fails across realms, Window::from_iframe succeeds
  assert_true(@Window.Window::cast(raw_cw) is None)
  assert_true(@Window.Window::from_iframe(iframe_ok) is Some(_))

  let iframe_bad : @Html.HTMLIFrameElement = @JsRuntime.from_any(
    make_detached_iframe(false),
  )
  assert_true(@Window.Window::from_iframe(iframe_bad) is None)
  uninstall_fake_realm_dom()
}

///|
test "create_hidden_realm lifecycle, slots, eval, and VirtualClock" {
  let doc_any = install_fake_realm_dom(true, true)
  let doc : @Dom.Document = @JsRuntime.from_any(doc_any)

  let (realm_win, iframe, sub) = @Window.create_hidden_realm(doc~)
  assert_eq(iframe.src(), "about:blank")
  assert_eq(iframe.as_element().get_attribute("aria-hidden"), Some("true"))
  assert_eq(iframe.as_html_element().tab_index(), -1)
  let style : @Css.CSSStyleDeclaration = @JsRuntime.from_any(
    iframe.as_any()["style"],
  )
  assert_eq(
    style.css_text(),
    "display:none !important;width:0;height:0;border:0;position:absolute",
  )
  let body_children_len : Int32 = doc_any["body"]["children"]["length"].cast()
  assert_eq(body_children_len, 1)

  // Slot read/write + synchronous eval inside the Realm
  realm_win.set_slot(
    "__holt",
    @JsRuntime.from_fn1(fn(x : Int32) -> Int32 { x * 2 }),
  )
  assert_false(@JsRuntime.is_undefined(realm_win.get_slot("__holt")))
  let doubled : Int32 = realm_win.eval("__holt(21)").cast()
  assert_eq(doubled, 42)

  // VirtualClock on the Realm Window
  let clock = realm_win.install_virtual_clock()
  assert_eq(clock.now(), 0.0)
  realm_win.set_slot("__raf_ts", @JsRuntime.null())
  ignore(realm_win.eval("requestAnimationFrame((ts) => { __raf_ts = ts; })"))
  assert_eq(clock.pending_count(), 1)
  let stepped = clock.step_frames()
  assert_eq(stepped, 1000.0 / 60.0)
  let raf_ts : Double = realm_win.get_slot("__raf_ts").cast()
  assert_eq(raf_ts, 1000.0 / 60.0)
  clock.restore()

  // Subscription cancels idempotently and removes iframe from DOM
  assert_true(sub.is_active())
  sub.cancel()
  assert_false(sub.is_active())
  let after_len : Int32 = doc_any["body"]["children"]["length"].cast()
  assert_eq(after_len, 0)
  let remove_calls : Int32 = iframe.as_any()["removeCalls"].cast()
  assert_eq(remove_calls, 1)
  sub.cancel()
  assert_eq((iframe.as_any()["removeCalls"].cast() : Int32), 1)
  uninstall_fake_realm_dom()
}

///|
test "create_hidden_realm fallback to documentElement and error paths" {
  // 1. Falls back to documentElement when body is null
  let doc_no_body = install_fake_realm_dom(false, true)
  let (_, iframe, sub) = @Window.create_hidden_realm(
    doc=@JsRuntime.from_any(doc_no_body),
  )
  assert_eq(
    (doc_no_body["documentElement"]["children"]["length"].cast() : Int32),
    1,
  )
  sub.cancel()
  assert_eq(
    (doc_no_body["documentElement"]["children"]["length"].cast() : Int32),
    0,
  )
  ignore(iframe)
  uninstall_fake_realm_dom()

  // 2. Raises InvalidStateError when neither body nor documentElement exists
  let doc_empty = install_fake_realm_dom(false, false)
  let e_empty = try {
    ignore(@Window.create_hidden_realm(doc=@JsRuntime.from_any(doc_empty)))
    panic()
  } catch {
    e => e
  }
  assert_eq(e_empty.name(), "InvalidStateError")
  uninstall_fake_realm_dom()

  // 3. Detaches iframe and raises InvalidStateError when contentWindow is missing
  let doc_bad_cw = install_fake_realm_dom(true, true)
  doc_bad_cw.set("nextContentWindowMode", @JsRuntime.any("none"))
  let e_cw = try {
    ignore(@Window.create_hidden_realm(doc=@JsRuntime.from_any(doc_bad_cw)))
    panic()
  } catch {
    e => e
  }
  assert_eq(e_cw.name(), "InvalidStateError")
  assert_eq((doc_bad_cw["body"]["children"]["length"].cast() : Int32), 0)
  assert_eq((doc_bad_cw["lastIframe"]["removeCalls"].cast() : Int32), 1)
  uninstall_fake_realm_dom()
}

///|
extern "js" fn install_fake_window_env() -> @JsRuntime.Any =
  #| () => {
  #|   globalThis.__orig_win_env = {
  #|     MediaQueryListEvent: globalThis.MediaQueryListEvent,
  #|     PopStateEvent: globalThis.PopStateEvent,
  #|     HashChangeEvent: globalThis.HashChangeEvent,
  #|     KeyboardEvent: globalThis.KeyboardEvent,
  #|   };
  #|   class MediaQueryListEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.media = init.media || ""; this.matches = !!init.matches; }
  #|   }
  #|   class PopStateEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.state = init.state ?? null; }
  #|   }
  #|   class HashChangeEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.oldURL = init.oldURL || ""; this.newURL = init.newURL || ""; }
  #|   }
  #|   class KeyboardEvent extends Event {
  #|     constructor(type, init = {}) { super(type, init); this.key = init.key || ""; }
  #|   }
  #|   globalThis.MediaQueryListEvent = MediaQueryListEvent;
  #|   globalThis.PopStateEvent = PopStateEvent;
  #|   globalThis.HashChangeEvent = HashChangeEvent;
  #|   globalThis.KeyboardEvent = KeyboardEvent;
  #|   const darkMql = new EventTarget();
  #|   darkMql.media = "(prefers-color-scheme: dark)";
  #|   darkMql.matches = true;
  #|   const motionMql = new EventTarget();
  #|   motionMql.media = "(prefers-reduced-motion: reduce)";
  #|   motionMql.matches = true;
  #|   const win = new EventTarget();
  #|   win.navigator = { language: "fr-FR" };
  #|   win.matchMedia = (q) => q.includes("dark") ? darkMql : motionMql;
  #|   win._darkMql = darkMql;
  #|   win.fireDarkChange = (m) => {
  #|     darkMql.matches = m;
  #|     darkMql.dispatchEvent(new MediaQueryListEvent("change", { media: darkMql.media, matches: m }));
  #|   };
  #|   win.firePopState = (st) => win.dispatchEvent(new PopStateEvent("popstate", { state: st }));
  #|   win.fireHashChange = (oldU, newU) => win.dispatchEvent(new HashChangeEvent("hashchange", { oldURL: oldU, newURL: newU }));
  #|   win.fireKeyDown = (k) => win.dispatchEvent(new KeyboardEvent("keydown", { key: k }));
  #|   return win;
  #| }

///|
extern "js" fn uninstall_fake_window_env() -> Unit =
  #| () => {
  #|   const o = globalThis.__orig_win_env;
  #|   if (!o) return;
  #|   for (const k of ["MediaQueryListEvent", "PopStateEvent", "HashChangeEvent", "KeyboardEvent"]) {
  #|     if (o[k] === undefined) delete globalThis[k];
  #|     else globalThis[k] = o[k];
  #|   }
  #|   delete globalThis.__orig_win_env;
  #| }

///|
test "Window media queries, locale, events, and Window::on_animation_frame" {
  if !@Window.is_available() {
    let e = try {
      ignore(@Window.on_animation_frame(fn(_ts) { () }))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
  }
  let bare_win : @Window.Window = @JsRuntime.from_any(@JsRuntime.new_object())
  assert_false(bare_win.is_dark_mode())
  assert_false(bare_win.is_reduce_motion_enabled())
  assert_eq(bare_win.user_locale(), "en-US")
  assert_false(bare_win.on_color_scheme_change(fn(_b) { () }).is_active())
  assert_false(bare_win.on_resize(fn(_e) { () }).is_active())
  assert_false(bare_win.on_animation_frame(fn(_ts) { () }).is_active())

  let win_any = install_fake_window_env()
  let win : @Window.Window = @JsRuntime.from_any(win_any)
  assert_true(win.is_dark_mode())
  assert_true(win.is_reduce_motion_enabled())
  assert_eq(win.user_locale(), "fr-FR")

  let scheme_log : Array[Bool] = []
  let sub1 = win.on_color_scheme_change(fn(b) { scheme_log.push(b) })
  ignore(win_any.call("fireDarkChange", [@JsRuntime.any(false)]))
  assert_eq(scheme_log, [false])
  sub1.cancel()

  let resized : Ref[Int32] = { val: 0, }
  let sub2 = win.on_resize(fn(_e) { resized.val += 1 })
  ignore(win.dispatch_event(@Event.Event::new("resize")))
  assert_eq(resized.val, 1)

  let pop_states : Array[Int32] = []
  let sub3 = win.on_popstate(fn(pe) { pop_states.push(pe.state().cast()) })
  ignore(win_any.call("firePopState", [@JsRuntime.any(99)]))
  assert_eq(pop_states, [99])

  let hashes : Array[(String, String)] = []
  let sub4 = win.on_hashchange(fn(he) {
    hashes.push((he.old_url(), he.new_url()))
  })
  ignore(
    win_any.call("fireHashChange", [@JsRuntime.any("#a"), @JsRuntime.any("#b")]),
  )
  assert_eq(hashes, [("#a", "#b")])

  let keys : Array[String] = []
  let sub5 = win.on_keydown(fn(ke) { keys.push(ke.key()) })
  ignore(win_any.call("fireKeyDown", [@JsRuntime.any("Escape")]))
  assert_eq(keys, ["Escape"])

  @JsRuntime.Subscription::combine([sub2, sub3, sub4, sub5]).cancel()

  // Window::on_animation_frame works on VirtualClock realms
  let clock = win.install_virtual_clock(start_ms=10.0, frame_ms=16.0)
  let raf_seen : Array[Double] = []
  let raf_sub = win.on_animation_frame(fn(ts) { raf_seen.push(ts) })
  assert_true(raf_sub.is_active())
  ignore(clock.step_frames())
  assert_eq(raf_seen, [26.0])
  assert_false(raf_sub.is_active())
  clock.restore()
  uninstall_fake_window_env()
}

///|
test "Window::device_pixel_ratio free helper" {
  let g = @JsRuntime.global_this()
  let prev = g.get_prop("devicePixelRatio")
  ignore(g.delete_prop("devicePixelRatio"))
  assert_eq(@Window.device_pixel_ratio(), 1.0)
  g.set_prop("devicePixelRatio", @JsRuntime.any(2.5))
  assert_eq(@Window.device_pixel_ratio(), 2.5)
  g.set_prop("devicePixelRatio", @JsRuntime.any(0.0))
  assert_eq(@Window.device_pixel_ratio(), 1.0)
  if @JsRuntime.is_undefined(prev) {
    ignore(g.delete_prop("devicePixelRatio"))
  } else {
    g.set_prop("devicePixelRatio", prev)
  }
}

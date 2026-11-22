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
extern "js" fn install_fake_realm_dom(with_body : Bool, with_doc_el : Bool) -> @JsRuntime.Any =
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
  let body_children_len : Int = doc_any["body"]["children"]["length"].cast()
  assert_eq(body_children_len, 1)

  // Slot read/write + synchronous eval inside the Realm
  realm_win.set_slot(
    "__holt",
    @JsRuntime.from_fn1(fn(x : Int) -> Int { x * 2 }),
  )
  assert_false(@JsRuntime.is_undefined(realm_win.get_slot("__holt")))
  let doubled : Int = realm_win.eval("__holt(21)").cast()
  assert_eq(doubled, 42)

  // VirtualClock on the Realm Window
  let clock = realm_win.install_virtual_clock()
  assert_eq(clock.now(), 0.0)
  realm_win.set_slot("__raf_ts", @JsRuntime.null())
  ignore(
    realm_win.eval(
      "requestAnimationFrame((ts) => { __raf_ts = ts; })",
    ),
  )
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
  let after_len : Int = doc_any["body"]["children"]["length"].cast()
  assert_eq(after_len, 0)
  let remove_calls : Int = iframe.as_any()["removeCalls"].cast()
  assert_eq(remove_calls, 1)
  sub.cancel()
  assert_eq((iframe.as_any()["removeCalls"].cast() : Int), 1)
  uninstall_fake_realm_dom()
}

///|
test "create_hidden_realm fallback to documentElement and error paths" {
  // 1. Falls back to documentElement when body is null
  let doc_no_body = install_fake_realm_dom(false, true)
  let (_, iframe, sub) = @Window.create_hidden_realm(
    doc=@JsRuntime.from_any(doc_no_body),
  )
  assert_eq((doc_no_body["documentElement"]["children"]["length"].cast() : Int), 1)
  sub.cancel()
  assert_eq((doc_no_body["documentElement"]["children"]["length"].cast() : Int), 0)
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
  assert_eq((doc_bad_cw["body"]["children"]["length"].cast() : Int), 0)
  assert_eq((doc_bad_cw["lastIframe"]["removeCalls"].cast() : Int), 1)
  uninstall_fake_realm_dom()
}

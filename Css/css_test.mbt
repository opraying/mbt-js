///|
extern "js" fn install_fake_css() -> Unit =
  #| () => {
  #|   globalThis.__orig_CSSStyleDeclaration = globalThis.CSSStyleDeclaration;
  #|   globalThis.__orig_CSS = globalThis.CSS;
  #|   globalThis.CSSStyleDeclaration = class CSSStyleDeclaration {
  #|     constructor() { this._m = new Map(); }
  #|     setProperty(k, v) { this._m.set(k, v); }
  #|     getPropertyValue(k) { return this._m.get(k) || ""; }
  #|   };
  #|   globalThis.CSS = {
  #|     supports(prop, val) { return prop === "display" && val === "grid"; },
  #|     escape(id) { return String(id).replace(/[^a-zA-Z0-9_-]/g, "\\$&"); },
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_css() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_CSSStyleDeclaration === undefined) delete globalThis.CSSStyleDeclaration; else globalThis.CSSStyleDeclaration = globalThis.__orig_CSSStyleDeclaration;
  #|   if (globalThis.__orig_CSS === undefined) delete globalThis.CSS; else globalThis.CSS = globalThis.__orig_CSS;
  #|   delete globalThis.__orig_CSSStyleDeclaration;
  #|   delete globalThis.__orig_CSS;
  #| }

///|
test "Css is_available guard and synthetic CSS namespace" {
  if !@Css.is_available() {
    let e = try {
      ignore(@Css.supports("display", "grid"))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
  install_fake_css()
  assert_true(@Css.is_available())
  assert_true(@Css.supports("display", "grid"))
  assert_false(@Css.supports("display", "bogus"))
  let style : @Css.CSSStyleDeclaration = @JsRuntime.from_any(
    @JsRuntime.js_new(@JsRuntime.global_this()["CSSStyleDeclaration"], []),
  )
  style.set_property("color", "red")
  assert_eq(style.get_property_value("color"), "red")
  uninstall_fake_css()
}

///|
extern "js" fn make_styled_element(with_style : Bool) -> @Dom.Element =
  #| (withStyle) => {
  #|   if (!withStyle) return {};
  #|   const m = new Map();
  #|   return {
  #|     style: {
  #|       setProperty(k, v) { m.set(k, String(v)); },
  #|       getPropertyValue(k) { return m.get(k) || ""; },
  #|     },
  #|   };
  #| }

///|
test "Css::element_style returns Some when style object exists and None otherwise" {
  let styled = make_styled_element(true)
  match @Css.element_style(styled) {
    Some(s) => {
      s.set_property("opacity", "0.5")
      assert_eq(s.get_property_value("opacity"), "0.5")
    }
    None => fail("expected Some(CSSStyleDeclaration)")
  }
  let plain = make_styled_element(false)
  assert_true(@Css.element_style(plain) is None)
  let non_obj : @Dom.Element = @JsRuntime.from_any(
    {
      let o = @JsRuntime.new_object()
      o.set("style", @JsRuntime.any("color: red"))
      o
    },
  )
  assert_true(@Css.element_style(non_obj) is None)
}

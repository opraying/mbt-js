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
}

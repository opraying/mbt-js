///|
test "Svg is_available guard on Node" {
  assert_false(@Svg.is_available())
  let check_upcast = fn(p : @Svg.SVGPathElement) -> @Dom.Element {
    p.as_svg_graphics_element().as_svg_element().as_element()
  }
  ignore(check_upcast)
}

///|
extern "js" fn make_fake_svg_element() -> @JsRuntime.Any =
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
test "SVGElement::style returns CSSStyleDeclaration" {
  let el : @Svg.SVGElement = @JsRuntime.from_any(make_fake_svg_element())
  let style : @Css.CSSStyleDeclaration = el.style()
  style.set_property("fill", "rebeccapurple")
  assert_eq(style.get_property_value("fill"), "rebeccapurple")
}

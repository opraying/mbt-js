///|
test "Svg is_available guard on Node" {
  assert_false(@Svg.is_available())
  let check_upcast = fn(p : @Svg.SVGPathElement) -> @Dom.Element {
    p.as_svg_graphics_element().as_svg_element().as_element()
  }
  ignore(check_upcast)
}

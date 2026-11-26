///|
/// - **Overlay**: higher-order
/// Typed `Element.animate(keyframes, options?)` wrapper.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/animate
pub fn element_animate(
  el : @Dom.Element,
  keyframes : @JsRuntime.Any,
  duration_ms? : Double,
) -> Animation raise @JsRuntime.JsError {
  require_available()
  match duration_ms {
    Some(ms) =>
      @JsRuntime.from_any(
        el.animate(
          keyframes,
          options=@JsRuntime.from_entries([("duration", @JsRuntime.any(ms))]),
        ),
      )
    None => @JsRuntime.from_any(el.animate(keyframes))
  }
}

///|
/// Typed `Element.getAnimations()` wrapper.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Element/getAnimations
pub fn element_get_animations(
  el : @Dom.Element,
) -> Array[Animation] raise @JsRuntime.JsError {
  require_available()
  el.get_animations().map(fn(a) { @JsRuntime.from_any(a) })
}

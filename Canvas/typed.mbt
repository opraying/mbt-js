///|
/// Obtain a typed 2D rendering context from an `HTMLCanvasElement`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLCanvasElement/getContext
pub fn HTMLCanvasElement::get_context_2d(
  self : HTMLCanvasElement,
) -> CanvasRenderingContext2D? raise @JsRuntime.JsError {
  match self.get_context("2d") {
    Some(ctx) => CanvasRenderingContext2D::cast(ctx)
    None => None
  }
}

///|
/// Set `fillStyle` to a CSS color string.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/fillStyle
pub fn CanvasRenderingContext2D::set_fill_color(
  self : CanvasRenderingContext2D,
  color : String,
) -> Unit {
  self.set_fill_style(@JsRuntime.any(color))
}

///|
/// Set `strokeStyle` to a CSS color string.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/strokeStyle
pub fn CanvasRenderingContext2D::set_stroke_color(
  self : CanvasRenderingContext2D,
  color : String,
) -> Unit {
  self.set_stroke_style(@JsRuntime.any(color))
}

///|
/// Set `fillStyle` to a `CanvasGradient`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/fillStyle
pub fn CanvasRenderingContext2D::set_fill_gradient(
  self : CanvasRenderingContext2D,
  gradient : CanvasGradient,
) -> Unit {
  self.set_fill_style(gradient.as_any())
}

///|
/// Set `fillStyle` to a `CanvasPattern`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/fillStyle
pub fn CanvasRenderingContext2D::set_fill_pattern(
  self : CanvasRenderingContext2D,
  pattern : CanvasPattern,
) -> Unit {
  self.set_fill_style(pattern.as_any())
}

///|
/// - **Overlay**: builder-values
/// Obtain a typed `WebGLRenderingContext` from an `HTMLCanvasElement`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLCanvasElement/getContext
pub fn get_context_webgl(
  canvas : @Canvas.HTMLCanvasElement,
) -> WebGLRenderingContext? raise @JsRuntime.JsError {
  require_available()
  match canvas.get_context("webgl") {
    Some(ctx) => WebGLRenderingContext::cast(ctx)
    None => None
  }
}

///|
/// Obtain a typed `WebGL2RenderingContext` from an `HTMLCanvasElement`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLCanvasElement/getContext
pub fn get_context_webgl2(
  canvas : @Canvas.HTMLCanvasElement,
) -> WebGL2RenderingContext? raise @JsRuntime.JsError {
  require_available()
  match canvas.get_context("webgl2") {
    Some(ctx) => WebGL2RenderingContext::cast(ctx)
    None => None
  }
}

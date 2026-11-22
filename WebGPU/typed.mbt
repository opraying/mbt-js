///|
/// Read `navigator.gpu`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/gpu
pub fn navigator_gpu(nav : @Navigator.Navigator) -> GPU? raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.identity_option(nav.as_any()["gpu"])
}

///|
/// Obtain a typed `GPUCanvasContext` from an `HTMLCanvasElement`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLCanvasElement/getContext
pub fn get_context_webgpu(
  canvas : @Canvas.HTMLCanvasElement,
) -> GPUCanvasContext? raise @JsRuntime.JsError {
  require_available()
  match canvas.get_context("webgpu") {
    Some(ctx) => GPUCanvasContext::cast(ctx)
    None => None
  }
}

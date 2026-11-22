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

///|
/// Obtain a typed 2D rendering context from an `OffscreenCanvas`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OffscreenCanvas/getContext
pub fn OffscreenCanvas::get_context_2d(
  self : OffscreenCanvas,
) -> OffscreenCanvasRenderingContext2D? raise @JsRuntime.JsError {
  match self.get_context("2d") {
    Some(ctx) => OffscreenCanvasRenderingContext2D::cast(ctx)
    None => None
  }
}

///|
/// Write raw RGBA pixel bytes (`width * height * 4` bytes) onto the canvas at
/// `(dx, dy)` using a `Uint8ClampedArray`-backed `ImageData`.
/// Raises `JsError` (`RangeError` on non-positive dimensions or byte length
/// mismatch; `NotSupportedError` when `Canvas` is unavailable).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/putImageData
pub fn CanvasRenderingContext2D::put_rgba_bytes(
  self : CanvasRenderingContext2D,
  bytes : Bytes,
  width : Int,
  height : Int,
  dx? : Double = 0.0,
  dy? : Double = 0.0,
) -> Unit raise @JsRuntime.JsError {
  require_available()
  if width <= 0 || height <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "ImageData dimensions must be positive",
    )
  }
  let expected = width.to_int64() * height.to_int64() * 4L
  if bytes.length().to_int64() != expected {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "RGBA byte length (\{bytes.length()}) does not match \{width}x\{height}x4 (\{expected})",
    )
  }
  let clamped = @JsRuntime.try_sync(fn() {
    let u8_cls = @JsRuntime.global_this()["Uint8ClampedArray"]
    @JsRuntime.js_new(u8_cls, [@JsRuntime.bytes_to_uint8_array(bytes)])
  })
  let img : ImageData = @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      let img_cls = @JsRuntime.global_this()["ImageData"]
      @JsRuntime.js_new(img_cls, [
        clamped,
        @JsRuntime.any(width),
        @JsRuntime.any(height),
      ])
    }),
  )
  self.put_image_data(img, dx.to_int(), dy.to_int())
}

///|
fn read_finite_double(obj : @JsRuntime.Any, key : String) -> Double {
  let v = obj.get_prop(key)
  if @JsRuntime.js_typeof(v) == "number" {
    let d : Double = v.cast()
    if d == d {
      d
    } else {
      0.0
    }
  } else {
    0.0
  }
}

///|
/// Measure `text` with this 2D context and return
/// `(width, font_bounding_box_ascent, font_bounding_box_descent)` (defaulting
/// missing font bounding box metrics to `0.0`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/measureText
pub fn CanvasRenderingContext2D::measure_text_box(
  self : CanvasRenderingContext2D,
  text : String,
) -> (Double, Double, Double) raise @JsRuntime.JsError {
  let m = self.measure_text(text)
  let raw = m.as_any()
  (
    read_finite_double(raw, "width"),
    read_finite_double(raw, "fontBoundingBoxAscent"),
    read_finite_double(raw, "fontBoundingBoxDescent"),
  )
}

///|
/// - **Overlay**: builder-values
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
  match self.get_context(OffscreenRenderingContextId::V2d) {
    Some(ctx) => OffscreenCanvasRenderingContext2D::cast(ctx)
    None => None
  }
}

///|
/// Set `fillStyle` to a CSS color string.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/fillStyle
pub fn OffscreenCanvasRenderingContext2D::set_fill_color(
  self : OffscreenCanvasRenderingContext2D,
  color : String,
) -> Unit {
  self.set_fill_style(@JsRuntime.any(color))
}

///|
/// Set `strokeStyle` to a CSS color string.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/strokeStyle
pub fn OffscreenCanvasRenderingContext2D::set_stroke_color(
  self : OffscreenCanvasRenderingContext2D,
  color : String,
) -> Unit {
  self.set_stroke_style(@JsRuntime.any(color))
}

///|
/// Set `fillStyle` to a `CanvasGradient`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/fillStyle
pub fn OffscreenCanvasRenderingContext2D::set_fill_gradient(
  self : OffscreenCanvasRenderingContext2D,
  gradient : CanvasGradient,
) -> Unit {
  self.set_fill_style(gradient.as_any())
}

///|
/// Set `fillStyle` to a `CanvasPattern`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/fillStyle
pub fn OffscreenCanvasRenderingContext2D::set_fill_pattern(
  self : OffscreenCanvasRenderingContext2D,
  pattern : CanvasPattern,
) -> Unit {
  self.set_fill_style(pattern.as_any())
}

///|
fn validate_rgba_dims(
  byte_len : Int32,
  width : Int32,
  height : Int32,
) -> Unit raise @JsRuntime.JsError {
  if width <= 0 || height <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError", "ImageData dimensions must be positive",
    )
  }
  let expected = width.to_int64() * height.to_int64() * 4L
  if byte_len.to_int64() != expected {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "RGBA byte length (\{byte_len}) does not match \{width}x\{height}x4 (\{expected})",
    )
  }
}

///|
fn image_data_from_clamped_source(
  source : @JsRuntime.Any,
  width : Int32,
  height : Int32,
) -> ImageData raise @JsRuntime.JsError {
  let clamped = @JsRuntime.try_sync(fn() {
    let u8_cls = @JsRuntime.global_this()["Uint8ClampedArray"]
    @JsRuntime.js_new(u8_cls, [source])
  })
  @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      let img_cls = @JsRuntime.global_this()["ImageData"]
      @JsRuntime.js_new(img_cls, [
        clamped,
        @JsRuntime.any(width),
        @JsRuntime.any(height),
      ])
    }),
  )
}

///|
/// Create an `ImageData` directly from immutable RGBA8 `Bytes` (`width * height * 4`),
/// copying once into a fresh `Uint8ClampedArray` so MoonBit `Bytes` remains immutable.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ImageData/ImageData
pub fn ImageData::from_rgba_bytes(
  bytes : Bytes,
  width : Int32,
  height : Int32,
) -> ImageData raise @JsRuntime.JsError {
  require_available()
  validate_rgba_dims(bytes.length(), width, height)
  image_data_from_clamped_source(@JsRuntime.any(bytes), width, height)
}

///|
/// Create an `ImageData` from a mutable RGBA8 `FixedArray[Byte]` (`width * height * 4`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ImageData/ImageData
pub fn ImageData::from_rgba_fixed(
  data : FixedArray[Byte],
  width : Int32,
  height : Int32,
) -> ImageData raise @JsRuntime.JsError {
  require_available()
  validate_rgba_dims(data.length(), width, height)
  image_data_from_clamped_source(@JsRuntime.any(data), width, height)
}

///|
/// Copy this `ImageData` pixel buffer into an immutable MoonBit `Bytes`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ImageData/data
pub fn ImageData::to_rgba_bytes(
  self : ImageData,
) -> Bytes raise @JsRuntime.JsError {
  @JsRuntime.bytes_from_uint8_array(self.as_any().get_prop("data"))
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
  width : Int32,
  height : Int32,
  dx~ : Double = 0.0,
  dy~ : Double = 0.0,
) -> Unit raise @JsRuntime.JsError {
  let img = ImageData::from_rgba_bytes(bytes, width, height)
  self.put_image_data(img, dx.to_int(), dy.to_int())
}

///|
/// Write raw RGBA pixel bytes (`width * height * 4` bytes) onto the offscreen
/// canvas at `(dx, dy)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/putImageData
pub fn OffscreenCanvasRenderingContext2D::put_rgba_bytes(
  self : OffscreenCanvasRenderingContext2D,
  bytes : Bytes,
  width : Int32,
  height : Int32,
  dx~ : Double = 0.0,
  dy~ : Double = 0.0,
) -> Unit raise @JsRuntime.JsError {
  let img = ImageData::from_rgba_bytes(bytes, width, height)
  self.put_image_data(img, dx.to_int(), dy.to_int())
}

///|
/// Upload an RGBA8 `Bytes` buffer (`width * height * 4`) to the 2D canvas at
/// `(dx, dy)`, optionally blitting only the dirty sub-rectangle.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/putImageData
pub fn CanvasRenderingContext2D::put_image_data_rgba(
  self : CanvasRenderingContext2D,
  rgba : Bytes,
  width : Int32,
  height : Int32,
  dx~ : Int32 = 0,
  dy~ : Int32 = 0,
  dirty_x? : Int32,
  dirty_y? : Int32,
  dirty_width? : Int32,
  dirty_height? : Int32,
) -> Unit raise @JsRuntime.JsError {
  let img = ImageData::from_rgba_bytes(rgba, width, height)
  if dirty_x is Some(_) ||
    dirty_y is Some(_) ||
    dirty_width is Some(_) ||
    dirty_height is Some(_) {
    self.put_image_data_int(
      img,
      dx,
      dy,
      dirty_x.unwrap_or(0),
      dirty_y.unwrap_or(0),
      dirty_width.unwrap_or(width),
      dirty_height.unwrap_or(height),
    )
  } else {
    self.put_image_data(img, dx, dy)
  }
}

///|
/// Upload an RGBA8 `Bytes` buffer (`width * height * 4`) to the offscreen 2D
/// canvas at `(dx, dy)`, optionally blitting only the dirty sub-rectangle.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/putImageData
pub fn OffscreenCanvasRenderingContext2D::put_image_data_rgba(
  self : OffscreenCanvasRenderingContext2D,
  rgba : Bytes,
  width : Int32,
  height : Int32,
  dx~ : Int32 = 0,
  dy~ : Int32 = 0,
  dirty_x? : Int32,
  dirty_y? : Int32,
  dirty_width? : Int32,
  dirty_height? : Int32,
) -> Unit raise @JsRuntime.JsError {
  let img = ImageData::from_rgba_bytes(rgba, width, height)
  if dirty_x is Some(_) ||
    dirty_y is Some(_) ||
    dirty_width is Some(_) ||
    dirty_height is Some(_) {
    self.put_image_data_int(
      img,
      dx,
      dy,
      dirty_x.unwrap_or(0),
      dirty_y.unwrap_or(0),
      dirty_width.unwrap_or(width),
      dirty_height.unwrap_or(height),
    )
  } else {
    self.put_image_data(img, dx, dy)
  }
}

///|
fn read_finite_double(obj : @JsRuntime.Any, key : String) -> Double {
  let v = obj.get_prop(key)
  if @JsRuntime.js_typeof(v) == "number" {
    let d : Double = v.cast()
    if d - d == 0.0 {
      d
    } else {
      0.0
    }
  } else {
    0.0
  }
}

///|
/// Full `TextMetrics` snapshot with missing or non-finite fields normalized to `0.0`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/TextMetrics
#derive(Eq)
pub(all) struct MeasuredText {
  width : Double
  actual_bounding_box_left : Double
  actual_bounding_box_right : Double
  actual_bounding_box_ascent : Double
  actual_bounding_box_descent : Double
  font_bounding_box_ascent : Double
  font_bounding_box_descent : Double
  em_height_ascent : Double
  em_height_descent : Double
  alphabetic_baseline : Double
  hanging_baseline : Double
  ideographic_baseline : Double
}

///|
pub extend MeasuredText with Eq::{equal, not_equal}

///|
pub fn MeasuredText::font_height(self : MeasuredText) -> Double {
  self.font_bounding_box_ascent + self.font_bounding_box_descent
}

///|
pub fn MeasuredText::actual_height(self : MeasuredText) -> Double {
  self.actual_bounding_box_ascent + self.actual_bounding_box_descent
}

///|
pub fn MeasuredText::actual_width(self : MeasuredText) -> Double {
  self.actual_bounding_box_left + self.actual_bounding_box_right
}

///|
pub fn MeasuredText::line_height(self : MeasuredText) -> Double {
  let fh = self.font_height()
  if fh > 0.0 {
    fh
  } else {
    self.actual_height()
  }
}

///|
/// Extract a normalized `MeasuredText` snapshot from a `TextMetrics` object.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/TextMetrics
pub fn TextMetrics::to_measured(self : TextMetrics) -> MeasuredText {
  let raw = self.as_any()
  {
    width: read_finite_double(raw, "width"),
    actual_bounding_box_left: read_finite_double(raw, "actualBoundingBoxLeft"),
    actual_bounding_box_right: read_finite_double(raw, "actualBoundingBoxRight"),
    actual_bounding_box_ascent: read_finite_double(
      raw, "actualBoundingBoxAscent",
    ),
    actual_bounding_box_descent: read_finite_double(
      raw, "actualBoundingBoxDescent",
    ),
    font_bounding_box_ascent: read_finite_double(raw, "fontBoundingBoxAscent"),
    font_bounding_box_descent: read_finite_double(raw, "fontBoundingBoxDescent"),
    em_height_ascent: read_finite_double(raw, "emHeightAscent"),
    em_height_descent: read_finite_double(raw, "emHeightDescent"),
    alphabetic_baseline: read_finite_double(raw, "alphabeticBaseline"),
    hanging_baseline: read_finite_double(raw, "hangingBaseline"),
    ideographic_baseline: read_finite_double(raw, "ideographicBaseline"),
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
  let m = self.measure_text_metrics(text)
  (m.width, m.font_bounding_box_ascent, m.font_bounding_box_descent)
}

///|
/// Measure `text` on an offscreen 2D context and return
/// `(width, font_bounding_box_ascent, font_bounding_box_descent)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/measureText
pub fn OffscreenCanvasRenderingContext2D::measure_text_box(
  self : OffscreenCanvasRenderingContext2D,
  text : String,
) -> (Double, Double, Double) raise @JsRuntime.JsError {
  let m = self.measure_text_metrics(text)
  (m.width, m.font_bounding_box_ascent, m.font_bounding_box_descent)
}

///|
/// Measure `text` with this 2D context and return a normalized `MeasuredText`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/measureText
pub fn CanvasRenderingContext2D::measure_text_metrics(
  self : CanvasRenderingContext2D,
  text : String,
) -> MeasuredText raise @JsRuntime.JsError {
  self.measure_text(text).to_measured()
}

///|
/// Measure `text` with this offscreen 2D context and return a normalized `MeasuredText`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D/measureText
pub fn OffscreenCanvasRenderingContext2D::measure_text_metrics(
  self : OffscreenCanvasRenderingContext2D,
  text : String,
) -> MeasuredText raise @JsRuntime.JsError {
  self.measure_text(text).to_measured()
}

///|
pub const OP_SAVE : Int32 = 1

///|
pub const OP_RESTORE : Int32 = 2

///|
pub const OP_RESET_TRANSFORM : Int32 = 3

///|
pub const OP_TRANSLATE : Int32 = 4

///|
pub const OP_SCALE : Int32 = 5

///|
pub const OP_ROTATE : Int32 = 6

///|
pub const OP_TRANSFORM : Int32 = 7

///|
pub const OP_SET_TRANSFORM : Int32 = 8

///|
pub const OP_SET_FILL_COLOR : Int32 = 9

///|
pub const OP_SET_STROKE_COLOR : Int32 = 10

///|
pub const OP_SET_GLOBAL_ALPHA : Int32 = 11

///|
pub const OP_SET_COMPOSITE_OP : Int32 = 12

///|
pub const OP_SET_LINE_WIDTH : Int32 = 13

///|
pub const OP_SET_LINE_CAP : Int32 = 14

///|
pub const OP_SET_LINE_JOIN : Int32 = 15

///|
pub const OP_SET_MITER_LIMIT : Int32 = 16

///|
pub const OP_SET_LINE_DASH : Int32 = 17

///|
pub const OP_SET_LINE_DASH_OFFSET : Int32 = 18

///|
pub const OP_SET_SHADOW : Int32 = 19

///|
pub const OP_SET_FONT : Int32 = 20

///|
pub const OP_SET_TEXT_ALIGN : Int32 = 21

///|
pub const OP_SET_TEXT_BASELINE : Int32 = 22

///|
pub const OP_CLEAR_RECT : Int32 = 23

///|
pub const OP_FILL_RECT : Int32 = 24

///|
pub const OP_STROKE_RECT : Int32 = 25

///|
pub const OP_BEGIN_PATH : Int32 = 26

///|
pub const OP_CLOSE_PATH : Int32 = 27

///|
pub const OP_MOVE_TO : Int32 = 28

///|
pub const OP_LINE_TO : Int32 = 29

///|
pub const OP_QUADRATIC_CURVE_TO : Int32 = 30

///|
pub const OP_BEZIER_CURVE_TO : Int32 = 31

///|
pub const OP_ARC : Int32 = 32

///|
pub const OP_ELLIPSE : Int32 = 33

///|
pub const OP_RECT : Int32 = 34

///|
pub const OP_ROUND_RECT : Int32 = 35

///|
pub const OP_FILL : Int32 = 36

///|
pub const OP_FILL_EVENODD : Int32 = 37

///|
pub const OP_STROKE : Int32 = 38

///|
pub const OP_CLIP : Int32 = 39

///|
pub const OP_CLIP_EVENODD : Int32 = 40

///|
pub const OP_FILL_TEXT : Int32 = 41

///|
pub const OP_FILL_TEXT_MAX : Int32 = 42

///|
pub const OP_STROKE_TEXT : Int32 = 43

///|
pub const OP_STROKE_TEXT_MAX : Int32 = 44

///|
/// Compact draw-command list (`ops`, `nums`, `strs`) for batched 2D Canvas replay.
pub struct DrawBatch {
  priv ops : Array[Int32]
  priv nums : Array[Double]
  priv strs : Array[String]
}

///|
/// Create a reusable `DrawBatch` buffer.
pub fn DrawBatch::new(capacity~ : Int32 = 0) -> DrawBatch {
  let cap = if capacity > 0 { capacity } else { 0 }
  {
    ops: Array(capacity=cap),
    nums: Array(capacity=cap * 4),
    strs: Array(capacity=cap / 4),
  }
}

///|
/// Reset the batch buffers for the next frame without reallocating backing storage.
pub fn DrawBatch::clear(self : DrawBatch) -> Unit {
  self.ops.clear()
  self.nums.clear()
  self.strs.clear()
}

///|
/// Number of encoded commands in this batch.
pub fn DrawBatch::len(self : DrawBatch) -> Int32 {
  self.ops.length()
}

///|
/// Whether this batch has zero commands.
pub fn DrawBatch::is_empty(self : DrawBatch) -> Bool {
  self.ops.is_empty()
}

///|
/// View the encoded opcode stream.
pub fn DrawBatch::opcodes(self : DrawBatch) -> ArrayView[Int32] {
  self.ops[:]
}

///|
/// View the encoded `Double` operand stream.
pub fn DrawBatch::numbers(self : DrawBatch) -> ArrayView[Double] {
  self.nums[:]
}

///|
/// View the encoded `String` operand stream.
pub fn DrawBatch::strings(self : DrawBatch) -> ArrayView[String] {
  self.strs[:]
}

///|
pub fn DrawBatch::save(self : DrawBatch) -> Unit {
  self.ops.push(OP_SAVE)
}

///|
pub fn DrawBatch::restore(self : DrawBatch) -> Unit {
  self.ops.push(OP_RESTORE)
}

///|
pub fn DrawBatch::reset_transform(self : DrawBatch) -> Unit {
  self.ops.push(OP_RESET_TRANSFORM)
}

///|
pub fn DrawBatch::translate(self : DrawBatch, x : Double, y : Double) -> Unit {
  self.ops.push(OP_TRANSLATE)
  self.nums.push(x)
  self.nums.push(y)
}

///|
pub fn DrawBatch::scale(self : DrawBatch, x : Double, y : Double) -> Unit {
  self.ops.push(OP_SCALE)
  self.nums.push(x)
  self.nums.push(y)
}

///|
pub fn DrawBatch::rotate(self : DrawBatch, angle : Double) -> Unit {
  self.ops.push(OP_ROTATE)
  self.nums.push(angle)
}

///|
pub fn DrawBatch::transform(
  self : DrawBatch,
  a : Double,
  b : Double,
  c : Double,
  d : Double,
  e : Double,
  f : Double,
) -> Unit {
  self.ops.push(OP_TRANSFORM)
  self.nums.push(a)
  self.nums.push(b)
  self.nums.push(c)
  self.nums.push(d)
  self.nums.push(e)
  self.nums.push(f)
}

///|
pub fn DrawBatch::set_transform(
  self : DrawBatch,
  a : Double,
  b : Double,
  c : Double,
  d : Double,
  e : Double,
  f : Double,
) -> Unit {
  self.ops.push(OP_SET_TRANSFORM)
  self.nums.push(a)
  self.nums.push(b)
  self.nums.push(c)
  self.nums.push(d)
  self.nums.push(e)
  self.nums.push(f)
}

///|
pub fn DrawBatch::set_fill_color(self : DrawBatch, color : String) -> Unit {
  self.ops.push(OP_SET_FILL_COLOR)
  self.strs.push(color)
}

///|
pub fn DrawBatch::set_stroke_color(self : DrawBatch, color : String) -> Unit {
  self.ops.push(OP_SET_STROKE_COLOR)
  self.strs.push(color)
}

///|
pub fn DrawBatch::set_global_alpha(self : DrawBatch, alpha : Double) -> Unit {
  self.ops.push(OP_SET_GLOBAL_ALPHA)
  self.nums.push(alpha)
}

///|
pub fn DrawBatch::set_global_composite_operation(
  self : DrawBatch,
  op : String,
) -> Unit {
  self.ops.push(OP_SET_COMPOSITE_OP)
  self.strs.push(op)
}

///|
pub fn DrawBatch::set_line_width(self : DrawBatch, width : Double) -> Unit {
  self.ops.push(OP_SET_LINE_WIDTH)
  self.nums.push(width)
}

///|
pub fn DrawBatch::set_line_cap(self : DrawBatch, cap : String) -> Unit {
  self.ops.push(OP_SET_LINE_CAP)
  self.strs.push(cap)
}

///|
pub fn DrawBatch::set_line_join(self : DrawBatch, join : String) -> Unit {
  self.ops.push(OP_SET_LINE_JOIN)
  self.strs.push(join)
}

///|
pub fn DrawBatch::set_miter_limit(self : DrawBatch, limit : Double) -> Unit {
  self.ops.push(OP_SET_MITER_LIMIT)
  self.nums.push(limit)
}

///|
pub fn DrawBatch::set_line_dash(
  self : DrawBatch,
  segments : ArrayView[Double],
) -> Unit {
  self.ops.push(OP_SET_LINE_DASH)
  self.nums.push(segments.length().to_double())
  for s in segments {
    self.nums.push(s)
  }
}

///|
pub fn DrawBatch::set_line_dash_offset(
  self : DrawBatch,
  offset : Double,
) -> Unit {
  self.ops.push(OP_SET_LINE_DASH_OFFSET)
  self.nums.push(offset)
}

///|
pub fn DrawBatch::set_shadow(
  self : DrawBatch,
  color : String,
  blur : Double,
  offset_x~ : Double = 0.0,
  offset_y~ : Double = 0.0,
) -> Unit {
  self.ops.push(OP_SET_SHADOW)
  self.strs.push(color)
  self.nums.push(blur)
  self.nums.push(offset_x)
  self.nums.push(offset_y)
}

///|
pub fn DrawBatch::set_font(self : DrawBatch, font : String) -> Unit {
  self.ops.push(OP_SET_FONT)
  self.strs.push(font)
}

///|
pub fn DrawBatch::set_text_align(self : DrawBatch, align : String) -> Unit {
  self.ops.push(OP_SET_TEXT_ALIGN)
  self.strs.push(align)
}

///|
pub fn DrawBatch::set_text_baseline(
  self : DrawBatch,
  baseline : String,
) -> Unit {
  self.ops.push(OP_SET_TEXT_BASELINE)
  self.strs.push(baseline)
}

///|
pub fn DrawBatch::clear_rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit {
  self.ops.push(OP_CLEAR_RECT)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(w)
  self.nums.push(h)
}

///|
pub fn DrawBatch::fill_rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit {
  self.ops.push(OP_FILL_RECT)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(w)
  self.nums.push(h)
}

///|
pub fn DrawBatch::stroke_rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit {
  self.ops.push(OP_STROKE_RECT)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(w)
  self.nums.push(h)
}

///|
pub fn DrawBatch::begin_path(self : DrawBatch) -> Unit {
  self.ops.push(OP_BEGIN_PATH)
}

///|
pub fn DrawBatch::close_path(self : DrawBatch) -> Unit {
  self.ops.push(OP_CLOSE_PATH)
}

///|
pub fn DrawBatch::move_to(self : DrawBatch, x : Double, y : Double) -> Unit {
  self.ops.push(OP_MOVE_TO)
  self.nums.push(x)
  self.nums.push(y)
}

///|
pub fn DrawBatch::line_to(self : DrawBatch, x : Double, y : Double) -> Unit {
  self.ops.push(OP_LINE_TO)
  self.nums.push(x)
  self.nums.push(y)
}

///|
pub fn DrawBatch::quadratic_curve_to(
  self : DrawBatch,
  cpx : Double,
  cpy : Double,
  x : Double,
  y : Double,
) -> Unit {
  self.ops.push(OP_QUADRATIC_CURVE_TO)
  self.nums.push(cpx)
  self.nums.push(cpy)
  self.nums.push(x)
  self.nums.push(y)
}

///|
pub fn DrawBatch::bezier_curve_to(
  self : DrawBatch,
  cp1x : Double,
  cp1y : Double,
  cp2x : Double,
  cp2y : Double,
  x : Double,
  y : Double,
) -> Unit {
  self.ops.push(OP_BEZIER_CURVE_TO)
  self.nums.push(cp1x)
  self.nums.push(cp1y)
  self.nums.push(cp2x)
  self.nums.push(cp2y)
  self.nums.push(x)
  self.nums.push(y)
}

///|
pub fn DrawBatch::arc(
  self : DrawBatch,
  x : Double,
  y : Double,
  radius : Double,
  start_angle : Double,
  end_angle : Double,
  counterclockwise~ : Bool = false,
) -> Unit {
  self.ops.push(OP_ARC)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(radius)
  self.nums.push(start_angle)
  self.nums.push(end_angle)
  self.nums.push(if counterclockwise { 1.0 } else { 0.0 })
}

///|
pub fn DrawBatch::ellipse(
  self : DrawBatch,
  x : Double,
  y : Double,
  radius_x : Double,
  radius_y : Double,
  rotation : Double,
  start_angle : Double,
  end_angle : Double,
  counterclockwise~ : Bool = false,
) -> Unit {
  self.ops.push(OP_ELLIPSE)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(radius_x)
  self.nums.push(radius_y)
  self.nums.push(rotation)
  self.nums.push(start_angle)
  self.nums.push(end_angle)
  self.nums.push(if counterclockwise { 1.0 } else { 0.0 })
}

///|
pub fn DrawBatch::rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit {
  self.ops.push(OP_RECT)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(w)
  self.nums.push(h)
}

///|
pub fn DrawBatch::round_rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  radius~ : Double = 0.0,
) -> Unit {
  self.ops.push(OP_ROUND_RECT)
  self.nums.push(x)
  self.nums.push(y)
  self.nums.push(w)
  self.nums.push(h)
  self.nums.push(radius)
}

///|
pub fn DrawBatch::fill_round_rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  radius~ : Double = 0.0,
) -> Unit {
  self.begin_path()
  self.round_rect(x, y, w, h, radius~)
  self.fill()
}

///|
pub fn DrawBatch::stroke_round_rect(
  self : DrawBatch,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  radius~ : Double = 0.0,
) -> Unit {
  self.begin_path()
  self.round_rect(x, y, w, h, radius~)
  self.stroke()
}

///|
pub fn DrawBatch::fill(self : DrawBatch, evenodd~ : Bool = false) -> Unit {
  self.ops.push(if evenodd { OP_FILL_EVENODD } else { OP_FILL })
}

///|
pub fn DrawBatch::stroke(self : DrawBatch) -> Unit {
  self.ops.push(OP_STROKE)
}

///|
pub fn DrawBatch::clip(self : DrawBatch, evenodd~ : Bool = false) -> Unit {
  self.ops.push(if evenodd { OP_CLIP_EVENODD } else { OP_CLIP })
}

///|
pub fn DrawBatch::fill_text(
  self : DrawBatch,
  text : String,
  x : Double,
  y : Double,
  max_width? : Double,
) -> Unit {
  self.strs.push(text)
  self.nums.push(x)
  self.nums.push(y)
  match max_width {
    Some(mw) => {
      self.ops.push(OP_FILL_TEXT_MAX)
      self.nums.push(mw)
    }
    None => self.ops.push(OP_FILL_TEXT)
  }
}

///|
pub fn DrawBatch::stroke_text(
  self : DrawBatch,
  text : String,
  x : Double,
  y : Double,
  max_width? : Double,
) -> Unit {
  self.strs.push(text)
  self.nums.push(x)
  self.nums.push(y)
  match max_width {
    Some(mw) => {
      self.ops.push(OP_STROKE_TEXT_MAX)
      self.nums.push(mw)
    }
    None => self.ops.push(OP_STROKE_TEXT)
  }
}

///|
priv trait Draw2DTarget {
  fn save_state(Self) -> Unit raise @JsRuntime.JsError
  fn restore_state(Self) -> Unit raise @JsRuntime.JsError
  fn reset_xform(Self) -> Unit raise @JsRuntime.JsError
  fn translate_xy(Self, Double, Double) -> Unit raise @JsRuntime.JsError
  fn scale_xy(Self, Double, Double) -> Unit raise @JsRuntime.JsError
  fn rotate_rad(Self, Double) -> Unit raise @JsRuntime.JsError
  fn apply_transform(Self, Double, Double, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn assign_transform(Self, Double, Double, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn put_fill_color(Self, String) -> Unit
  fn put_stroke_color(Self, String) -> Unit
  fn put_global_alpha(Self, Double) -> Unit
  fn put_composite_op(Self, String) -> Unit
  fn put_line_width(Self, Double) -> Unit
  fn put_line_cap(Self, String) -> Unit
  fn put_line_join(Self, String) -> Unit
  fn put_miter_limit(Self, Double) -> Unit
  fn put_line_dash(Self, ArrayView[Double]) -> Unit raise @JsRuntime.JsError
  fn put_line_dash_offset(Self, Double) -> Unit
  fn put_shadow_color(Self, String) -> Unit
  fn put_shadow_blur(Self, Double) -> Unit
  fn put_shadow_offset_x(Self, Double) -> Unit
  fn put_shadow_offset_y(Self, Double) -> Unit
  fn put_font(Self, String) -> Unit
  fn put_text_align(Self, String) -> Unit
  fn put_text_baseline(Self, String) -> Unit
  fn clear_rect_xywh(Self, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn fill_rect_xywh(Self, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn stroke_rect_xywh(Self, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn begin_subpath(Self) -> Unit raise @JsRuntime.JsError
  fn close_subpath(Self) -> Unit raise @JsRuntime.JsError
  fn move_to_xy(Self, Double, Double) -> Unit raise @JsRuntime.JsError
  fn line_to_xy(Self, Double, Double) -> Unit raise @JsRuntime.JsError
  fn quad_curve_to(Self, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn cubic_curve_to(Self, Double, Double, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn arc_seg(Self, Double, Double, Double, Double, Double, Bool) -> Unit raise @JsRuntime.JsError
  fn ellipse_seg(
    Self,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Bool,
  ) -> Unit raise @JsRuntime.JsError
  fn rect_seg(Self, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn round_rect_seg(Self, Double, Double, Double, Double, Double) -> Unit raise @JsRuntime.JsError
  fn fill_path(Self, fill_rule? : String) -> Unit raise @JsRuntime.JsError
  fn stroke_path(Self) -> Unit raise @JsRuntime.JsError
  fn clip_path(Self, fill_rule? : String) -> Unit raise @JsRuntime.JsError
  fn fill_text_at(Self, String, Double, Double, max_width? : Double) -> Unit raise @JsRuntime.JsError
  fn stroke_text_at(Self, String, Double, Double, max_width? : Double) -> Unit raise @JsRuntime.JsError
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn save_state(self) {
  self.save()
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn restore_state(self) {
  self.restore()
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn reset_xform(self) {
  self.reset_transform()
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn translate_xy(self, x, y) {
  self.translate(x, y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn scale_xy(self, x, y) {
  self.scale(x, y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn rotate_rad(self, a) {
  self.rotate(a)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn apply_transform(
  self,
  a,
  b,
  c,
  d,
  e,
  f,
) {
  self.transform(a, b, c, d, e, f)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn assign_transform(
  self,
  a,
  b,
  c,
  d,
  e,
  f,
) {
  self.set_transform(a, b, c, d, e, f)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_fill_color(self, c) {
  self.set_fill_color(c)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_stroke_color(self, c) {
  self.set_stroke_color(c)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_global_alpha(self, a) {
  self.set_global_alpha(a)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_composite_op(
  self,
  op,
) {
  self.set_global_composite_operation(op)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_line_width(self, w) {
  self.set_line_width(w)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_line_cap(self, c) {
  if CanvasLineCap::from_string(c) is Some(cap) {
    self.set_line_cap(cap)
  }
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_line_join(self, j) {
  if CanvasLineJoin::from_string(j) is Some(join) {
    self.set_line_join(join)
  }
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_miter_limit(self, m) {
  self.set_miter_limit(m)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_line_dash(self, segs) {
  self.set_line_dash(segs)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_line_dash_offset(
  self,
  off,
) {
  self.set_line_dash_offset(off)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_shadow_color(self, c) {
  self.set_shadow_color(c)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_shadow_blur(self, b) {
  self.set_shadow_blur(b)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_shadow_offset_x(
  self,
  x,
) {
  self.set_shadow_offset_x(x)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_shadow_offset_y(
  self,
  y,
) {
  self.set_shadow_offset_y(y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_font(self, f) {
  self.set_font(f)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_text_align(self, a) {
  if CanvasTextAlign::from_string(a) is Some(align) {
    self.set_text_align(align)
  }
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn put_text_baseline(
  self,
  b,
) {
  if CanvasTextBaseline::from_string(b) is Some(base) {
    self.set_text_baseline(base)
  }
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn clear_rect_xywh(
  self,
  x,
  y,
  w,
  h,
) {
  self.clear_rect(x, y, w, h)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn fill_rect_xywh(
  self,
  x,
  y,
  w,
  h,
) {
  self.fill_rect(x, y, w, h)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn stroke_rect_xywh(
  self,
  x,
  y,
  w,
  h,
) {
  self.stroke_rect(x, y, w, h)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn begin_subpath(self) {
  self.begin_path()
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn close_subpath(self) {
  self.close_path()
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn move_to_xy(self, x, y) {
  self.move_to(x, y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn line_to_xy(self, x, y) {
  self.line_to(x, y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn quad_curve_to(
  self,
  cpx,
  cpy,
  x,
  y,
) {
  self.quadratic_curve_to(cpx, cpy, x, y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn cubic_curve_to(
  self,
  cp1x,
  cp1y,
  cp2x,
  cp2y,
  x,
  y,
) {
  self.bezier_curve_to(cp1x, cp1y, cp2x, cp2y, x, y)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn arc_seg(
  self,
  x,
  y,
  r,
  sa,
  ea,
  ccw,
) {
  self.arc(x, y, r, sa, ea, counterclockwise=ccw)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn ellipse_seg(
  self,
  x,
  y,
  rx,
  ry,
  rot,
  sa,
  ea,
  ccw,
) {
  self.ellipse(x, y, rx, ry, rot, sa, ea, counterclockwise=ccw)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn rect_seg(
  self,
  x,
  y,
  w,
  h,
) {
  self.rect(x, y, w, h)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn round_rect_seg(
  self,
  x,
  y,
  w,
  h,
  r,
) {
  self.round_rect(x, y, w, h, radii=@JsRuntime.any(r))
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn fill_path(
  self,
  fill_rule?,
) {
  self.fill(fill_rule?=fill_rule.bind(CanvasFillRule::from_string))
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn stroke_path(self) {
  self.stroke()
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn clip_path(
  self,
  fill_rule?,
) {
  self.clip(fill_rule?=fill_rule.bind(CanvasFillRule::from_string))
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn fill_text_at(
  self,
  text,
  x,
  y,
  max_width?,
) {
  self.fill_text(text, x, y, max_width?)
}

///|
impl Draw2DTarget for CanvasRenderingContext2D with fn stroke_text_at(
  self,
  text,
  x,
  y,
  max_width?,
) {
  self.stroke_text(text, x, y, max_width?)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn save_state(self) {
  self.save()
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn restore_state(
  self,
) {
  self.restore()
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn reset_xform(
  self,
) {
  self.reset_transform()
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn translate_xy(
  self,
  x,
  y,
) {
  self.translate(x, y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn scale_xy(
  self,
  x,
  y,
) {
  self.scale(x, y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn rotate_rad(
  self,
  a,
) {
  self.rotate(a)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn apply_transform(
  self,
  a,
  b,
  c,
  d,
  e,
  f,
) {
  self.transform(a, b, c, d, e, f)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn assign_transform(
  self,
  a,
  b,
  c,
  d,
  e,
  f,
) {
  self.set_transform(a, b, c, d, e, f)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_fill_color(
  self,
  c,
) {
  self.set_fill_color(c)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_stroke_color(
  self,
  c,
) {
  self.set_stroke_color(c)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_global_alpha(
  self,
  a,
) {
  self.set_global_alpha(a)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_composite_op(
  self,
  op,
) {
  self.set_global_composite_operation(op)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_line_width(
  self,
  w,
) {
  self.set_line_width(w)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_line_cap(
  self,
  c,
) {
  if CanvasLineCap::from_string(c) is Some(cap) {
    self.set_line_cap(cap)
  }
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_line_join(
  self,
  j,
) {
  if CanvasLineJoin::from_string(j) is Some(join) {
    self.set_line_join(join)
  }
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_miter_limit(
  self,
  m,
) {
  self.set_miter_limit(m)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_line_dash(
  self,
  segs,
) {
  self.set_line_dash(segs)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_line_dash_offset(
  self,
  off,
) {
  self.set_line_dash_offset(off)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_shadow_color(
  self,
  c,
) {
  self.set_shadow_color(c)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_shadow_blur(
  self,
  b,
) {
  self.set_shadow_blur(b)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_shadow_offset_x(
  self,
  x,
) {
  self.set_shadow_offset_x(x)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_shadow_offset_y(
  self,
  y,
) {
  self.set_shadow_offset_y(y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_font(
  self,
  f,
) {
  self.set_font(f)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_text_align(
  self,
  a,
) {
  if CanvasTextAlign::from_string(a) is Some(align) {
    self.set_text_align(align)
  }
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn put_text_baseline(
  self,
  b,
) {
  if CanvasTextBaseline::from_string(b) is Some(base) {
    self.set_text_baseline(base)
  }
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn clear_rect_xywh(
  self,
  x,
  y,
  w,
  h,
) {
  self.clear_rect(x, y, w, h)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn fill_rect_xywh(
  self,
  x,
  y,
  w,
  h,
) {
  self.fill_rect(x, y, w, h)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn stroke_rect_xywh(
  self,
  x,
  y,
  w,
  h,
) {
  self.stroke_rect(x, y, w, h)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn begin_subpath(
  self,
) {
  self.begin_path()
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn close_subpath(
  self,
) {
  self.close_path()
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn move_to_xy(
  self,
  x,
  y,
) {
  self.move_to(x, y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn line_to_xy(
  self,
  x,
  y,
) {
  self.line_to(x, y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn quad_curve_to(
  self,
  cpx,
  cpy,
  x,
  y,
) {
  self.quadratic_curve_to(cpx, cpy, x, y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn cubic_curve_to(
  self,
  cp1x,
  cp1y,
  cp2x,
  cp2y,
  x,
  y,
) {
  self.bezier_curve_to(cp1x, cp1y, cp2x, cp2y, x, y)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn arc_seg(
  self,
  x,
  y,
  r,
  sa,
  ea,
  ccw,
) {
  self.arc(x, y, r, sa, ea, counterclockwise=ccw)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn ellipse_seg(
  self,
  x,
  y,
  rx,
  ry,
  rot,
  sa,
  ea,
  ccw,
) {
  self.ellipse(x, y, rx, ry, rot, sa, ea, counterclockwise=ccw)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn rect_seg(
  self,
  x,
  y,
  w,
  h,
) {
  self.rect(x, y, w, h)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn round_rect_seg(
  self,
  x,
  y,
  w,
  h,
  r,
) {
  self.round_rect(x, y, w, h, radii=@JsRuntime.any(r))
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn fill_path(
  self,
  fill_rule?,
) {
  self.fill(fill_rule?=fill_rule.bind(CanvasFillRule::from_string))
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn stroke_path(
  self,
) {
  self.stroke()
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn clip_path(
  self,
  fill_rule?,
) {
  self.clip(fill_rule?=fill_rule.bind(CanvasFillRule::from_string))
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn fill_text_at(
  self,
  text,
  x,
  y,
  max_width?,
) {
  self.fill_text(text, x, y, max_width?)
}

///|
impl Draw2DTarget for OffscreenCanvasRenderingContext2D with fn stroke_text_at(
  self,
  text,
  x,
  y,
  max_width?,
) {
  self.stroke_text(text, x, y, max_width?)
}

///|
fn take_num(
  nums : ArrayView[Double],
  ni : Ref[Int32],
  op : Int32,
) -> Double raise @JsRuntime.JsError {
  let idx = ni.val
  if idx >= nums.length() {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "DrawBatch truncated numeric operands for opcode \{op}",
    )
  }
  ni.val = idx + 1
  nums[idx]
}

///|
fn take_str(
  strs : ArrayView[String],
  si : Ref[Int32],
  op : Int32,
) -> String raise @JsRuntime.JsError {
  let idx = si.val
  if idx >= strs.length() {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "DrawBatch truncated string operands for opcode \{op}",
    )
  }
  si.val = idx + 1
  strs[idx]
}

///|
fn[C : Draw2DTarget] replay_opcodes_impl(
  ctx : C,
  ops : ArrayView[Int32],
  nums : ArrayView[Double],
  strs : ArrayView[String],
) -> Int32 raise @JsRuntime.JsError {
  let ni : Ref[Int32] = { val: 0, }
  let si : Ref[Int32] = { val: 0, }
  let mut count = 0
  for op in ops {
    match op {
      OP_SAVE => ctx.save_state()
      OP_RESTORE => ctx.restore_state()
      OP_RESET_TRANSFORM => ctx.reset_xform()
      OP_TRANSLATE => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.translate_xy(x, y)
      }
      OP_SCALE => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.scale_xy(x, y)
      }
      OP_ROTATE => ctx.rotate_rad(take_num(nums, ni, op))
      OP_TRANSFORM => {
        let a = take_num(nums, ni, op)
        let b = take_num(nums, ni, op)
        let c = take_num(nums, ni, op)
        let d = take_num(nums, ni, op)
        let e = take_num(nums, ni, op)
        let f = take_num(nums, ni, op)
        ctx.apply_transform(a, b, c, d, e, f)
      }
      OP_SET_TRANSFORM => {
        let a = take_num(nums, ni, op)
        let b = take_num(nums, ni, op)
        let c = take_num(nums, ni, op)
        let d = take_num(nums, ni, op)
        let e = take_num(nums, ni, op)
        let f = take_num(nums, ni, op)
        ctx.assign_transform(a, b, c, d, e, f)
      }
      OP_SET_FILL_COLOR => ctx.put_fill_color(take_str(strs, si, op))
      OP_SET_STROKE_COLOR => ctx.put_stroke_color(take_str(strs, si, op))
      OP_SET_GLOBAL_ALPHA => ctx.put_global_alpha(take_num(nums, ni, op))
      OP_SET_COMPOSITE_OP => ctx.put_composite_op(take_str(strs, si, op))
      OP_SET_LINE_WIDTH => ctx.put_line_width(take_num(nums, ni, op))
      OP_SET_LINE_CAP => ctx.put_line_cap(take_str(strs, si, op))
      OP_SET_LINE_JOIN => ctx.put_line_join(take_str(strs, si, op))
      OP_SET_MITER_LIMIT => ctx.put_miter_limit(take_num(nums, ni, op))
      OP_SET_LINE_DASH => {
        let count_d = take_num(nums, ni, op)
        let dash_n = count_d.to_int()
        if dash_n < 0 || count_d - count_d != 0.0 {
          raise @JsRuntime.JsError::new(
            "RangeError",
            "DrawBatch invalid line dash segment count: \{count_d}",
          )
        }
        let segs : Array[Double] = Array(capacity=dash_n)
        for _ in 0..<dash_n {
          segs.push(take_num(nums, ni, op))
        }
        ctx.put_line_dash(segs)
      }
      OP_SET_LINE_DASH_OFFSET =>
        ctx.put_line_dash_offset(take_num(nums, ni, op))
      OP_SET_SHADOW => {
        let color = take_str(strs, si, op)
        let blur = take_num(nums, ni, op)
        let ox = take_num(nums, ni, op)
        let oy = take_num(nums, ni, op)
        ctx.put_shadow_color(color)
        ctx.put_shadow_blur(blur)
        ctx.put_shadow_offset_x(ox)
        ctx.put_shadow_offset_y(oy)
      }
      OP_SET_FONT => ctx.put_font(take_str(strs, si, op))
      OP_SET_TEXT_ALIGN => ctx.put_text_align(take_str(strs, si, op))
      OP_SET_TEXT_BASELINE => ctx.put_text_baseline(take_str(strs, si, op))
      OP_CLEAR_RECT => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let w = take_num(nums, ni, op)
        let h = take_num(nums, ni, op)
        ctx.clear_rect_xywh(x, y, w, h)
      }
      OP_FILL_RECT => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let w = take_num(nums, ni, op)
        let h = take_num(nums, ni, op)
        ctx.fill_rect_xywh(x, y, w, h)
      }
      OP_STROKE_RECT => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let w = take_num(nums, ni, op)
        let h = take_num(nums, ni, op)
        ctx.stroke_rect_xywh(x, y, w, h)
      }
      OP_BEGIN_PATH => ctx.begin_subpath()
      OP_CLOSE_PATH => ctx.close_subpath()
      OP_MOVE_TO => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.move_to_xy(x, y)
      }
      OP_LINE_TO => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.line_to_xy(x, y)
      }
      OP_QUADRATIC_CURVE_TO => {
        let cpx = take_num(nums, ni, op)
        let cpy = take_num(nums, ni, op)
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.quad_curve_to(cpx, cpy, x, y)
      }
      OP_BEZIER_CURVE_TO => {
        let cp1x = take_num(nums, ni, op)
        let cp1y = take_num(nums, ni, op)
        let cp2x = take_num(nums, ni, op)
        let cp2y = take_num(nums, ni, op)
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.cubic_curve_to(cp1x, cp1y, cp2x, cp2y, x, y)
      }
      OP_ARC => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let r = take_num(nums, ni, op)
        let sa = take_num(nums, ni, op)
        let ea = take_num(nums, ni, op)
        let ccw = take_num(nums, ni, op) != 0.0
        ctx.arc_seg(x, y, r, sa, ea, ccw)
      }
      OP_ELLIPSE => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let rx = take_num(nums, ni, op)
        let ry = take_num(nums, ni, op)
        let rot = take_num(nums, ni, op)
        let sa = take_num(nums, ni, op)
        let ea = take_num(nums, ni, op)
        let ccw = take_num(nums, ni, op) != 0.0
        ctx.ellipse_seg(x, y, rx, ry, rot, sa, ea, ccw)
      }
      OP_RECT => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let w = take_num(nums, ni, op)
        let h = take_num(nums, ni, op)
        ctx.rect_seg(x, y, w, h)
      }
      OP_ROUND_RECT => {
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let w = take_num(nums, ni, op)
        let h = take_num(nums, ni, op)
        let r = take_num(nums, ni, op)
        ctx.round_rect_seg(x, y, w, h, r)
      }
      OP_FILL => ctx.fill_path()
      OP_FILL_EVENODD => ctx.fill_path(fill_rule="evenodd")
      OP_STROKE => ctx.stroke_path()
      OP_CLIP => ctx.clip_path()
      OP_CLIP_EVENODD => ctx.clip_path(fill_rule="evenodd")
      OP_FILL_TEXT => {
        let text = take_str(strs, si, op)
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.fill_text_at(text, x, y)
      }
      OP_FILL_TEXT_MAX => {
        let text = take_str(strs, si, op)
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let mw = take_num(nums, ni, op)
        ctx.fill_text_at(text, x, y, max_width=mw)
      }
      OP_STROKE_TEXT => {
        let text = take_str(strs, si, op)
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        ctx.stroke_text_at(text, x, y)
      }
      OP_STROKE_TEXT_MAX => {
        let text = take_str(strs, si, op)
        let x = take_num(nums, ni, op)
        let y = take_num(nums, ni, op)
        let mw = take_num(nums, ni, op)
        ctx.stroke_text_at(text, x, y, max_width=mw)
      }
      _ =>
        raise @JsRuntime.JsError::new(
          "RangeError",
          "DrawBatch unknown opcode: \{op}",
        )
    }
    count += 1
  }
  count
}

///|
/// Replay all recorded draw commands onto `ctx` and return the executed command count.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D
pub fn DrawBatch::replay(
  self : DrawBatch,
  ctx : CanvasRenderingContext2D,
) -> Int32 raise @JsRuntime.JsError {
  ctx.replay_batch(self)
}

///|
/// Replay all recorded draw commands onto an offscreen 2D context `ctx`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OffscreenCanvasRenderingContext2D
pub fn DrawBatch::replay_offscreen(
  self : DrawBatch,
  ctx : OffscreenCanvasRenderingContext2D,
) -> Int32 raise @JsRuntime.JsError {
  ctx.replay_batch(self)
}

///|
/// Replay a `DrawBatch` onto this `CanvasRenderingContext2D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D
pub fn CanvasRenderingContext2D::replay_batch(
  self : CanvasRenderingContext2D,
  batch : DrawBatch,
) -> Int32 raise @JsRuntime.JsError {
  replay_opcodes_impl(self, batch.ops[:], batch.nums[:], batch.strs[:])
}

///|
/// Replay raw compact opcode, numeric, and string streams onto this `CanvasRenderingContext2D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/CanvasRenderingContext2D
pub fn CanvasRenderingContext2D::replay_opcodes(
  self : CanvasRenderingContext2D,
  ops : ArrayView[Int32],
  nums : ArrayView[Double],
  strs : ArrayView[String],
) -> Int32 raise @JsRuntime.JsError {
  replay_opcodes_impl(self, ops, nums, strs)
}

///|
/// Replay a `DrawBatch` onto this `OffscreenCanvasRenderingContext2D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OffscreenCanvasRenderingContext2D
pub fn OffscreenCanvasRenderingContext2D::replay_batch(
  self : OffscreenCanvasRenderingContext2D,
  batch : DrawBatch,
) -> Int32 raise @JsRuntime.JsError {
  replay_opcodes_impl(self, batch.ops[:], batch.nums[:], batch.strs[:])
}

///|
/// Replay raw compact opcode, numeric, and string streams onto this `OffscreenCanvasRenderingContext2D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OffscreenCanvasRenderingContext2D
pub fn OffscreenCanvasRenderingContext2D::replay_opcodes(
  self : OffscreenCanvasRenderingContext2D,
  ops : ArrayView[Int32],
  nums : ArrayView[Double],
  strs : ArrayView[String],
) -> Int32 raise @JsRuntime.JsError {
  replay_opcodes_impl(self, ops, nums, strs)
}

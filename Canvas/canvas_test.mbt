///|
extern "js" fn install_fake_canvas() -> Unit =
  #| () => {
  #|   globalThis.__orig_canvas = {
  #|     HTMLCanvasElement: globalThis.HTMLCanvasElement,
  #|     CanvasRenderingContext2D: globalThis.CanvasRenderingContext2D,
  #|     OffscreenCanvas: globalThis.OffscreenCanvas,
  #|     OffscreenCanvasRenderingContext2D: globalThis.OffscreenCanvasRenderingContext2D,
  #|     Path2D: globalThis.Path2D,
  #|     ImageData: globalThis.ImageData,
  #|   };
  #|   class Mock2DContext {
  #|     constructor() {
  #|       this.ops = [];
  #|       this.fillStyle = "#000";
  #|       this.strokeStyle = "#000";
  #|       this.globalAlpha = 1;
  #|       this.globalCompositeOperation = "source-over";
  #|       this.lineWidth = 1;
  #|       this.lineCap = "butt";
  #|       this.lineJoin = "miter";
  #|       this.miterLimit = 10;
  #|       this.lineDashOffset = 0;
  #|       this.shadowColor = "rgba(0,0,0,0)";
  #|       this.shadowBlur = 0;
  #|       this.shadowOffsetX = 0;
  #|       this.shadowOffsetY = 0;
  #|       this.font = "10px sans-serif";
  #|       this.textAlign = "start";
  #|       this.textBaseline = "alphabetic";
  #|       this._lineDash = [];
  #|     }
  #|     save() { this.ops.push(["save"]); }
  #|     restore() { this.ops.push(["restore"]); }
  #|     resetTransform() { this.ops.push(["resetTransform"]); }
  #|     translate(x, y) { this.ops.push(["translate", x, y]); }
  #|     scale(x, y) { this.ops.push(["scale", x, y]); }
  #|     rotate(a) { this.ops.push(["rotate", a]); }
  #|     transform(a, b, c, d, e, f) { this.ops.push(["transform", a, b, c, d, e, f]); }
  #|     setTransform(a, b, c, d, e, f) { this.ops.push(["setTransform", a, b, c, d, e, f]); }
  #|     setLineDash(segs) { this._lineDash = Array.from(segs); this.ops.push(["setLineDash", ...this._lineDash]); }
  #|     getLineDash() { return this._lineDash.slice(); }
  #|     clearRect(x, y, w, h) { this.ops.push(["clearRect", x, y, w, h]); }
  #|     fillRect(x, y, w, h) { this.ops.push(["fillRect", x, y, w, h, this.fillStyle, this.globalAlpha]); }
  #|     strokeRect(x, y, w, h) { this.ops.push(["strokeRect", x, y, w, h, this.strokeStyle, this.lineWidth]); }
  #|     beginPath() { this.ops.push("beginPath"); }
  #|     moveTo(x, y) { this.ops.push(["moveTo", x, y]); }
  #|     lineTo(x, y) { this.ops.push(["lineTo", x, y]); }
  #|     quadraticCurveTo(cpx, cpy, x, y) { this.ops.push(["quadraticCurveTo", cpx, cpy, x, y]); }
  #|     bezierCurveTo(cp1x, cp1y, cp2x, cp2y, x, y) { this.ops.push(["bezierCurveTo", cp1x, cp1y, cp2x, cp2y, x, y]); }
  #|     arc(x, y, r, s, e, ccw = false) { this.ops.push(["arc", x, y, r, s, e, ccw]); }
  #|     ellipse(x, y, rx, ry, rot, s, e, ccw = false) { this.ops.push(["ellipse", x, y, rx, ry, rot, s, e, ccw]); }
  #|     rect(x, y, w, h) { this.ops.push(["rect", x, y, w, h]); }
  #|     roundRect(x, y, w, h, radii = 0) { this.ops.push(["roundRect", x, y, w, h, radii]); }
  #|     closePath() { this.ops.push("closePath"); }
  #|     fill(rule) { this.ops.push(["fill", this.fillStyle, rule ?? "nonzero"]); }
  #|     stroke() { this.ops.push(["stroke", this.strokeStyle, this.lineWidth]); }
  #|     clip(rule) { this.ops.push(["clip", rule ?? "nonzero"]); }
  #|     fillText(t, x, y, maxW) { this.ops.push(["fillText", t, x, y, maxW]); }
  #|     strokeText(t, x, y, maxW) { this.ops.push(["strokeText", t, x, y, maxW]); }
  #|     createImageData(w, h) { return new ImageData(w, h); }
  #|     getImageData(x, y, w, h) { return new ImageData(w, h); }
  #|     putImageData(img, dx, dy, dirtyX, dirtyY, dirtyW, dirtyH) {
  #|       if (dirtyX !== undefined) {
  #|         this.ops.push(["putImageDataDirty", img, dx, dy, dirtyX, dirtyY, dirtyW, dirtyH]);
  #|       } else {
  #|         this.ops.push(["putImageData", img, dx, dy]);
  #|       }
  #|     }
  #|     measureText(t) {
  #|       if (t === "__sparse__") {
  #|         return { width: 15, fontBoundingBoxAscent: null, fontBoundingBoxDescent: Number.NaN, actualBoundingBoxAscent: 9, actualBoundingBoxDescent: 3 };
  #|       }
  #|       return {
  #|         width: t.length * 8,
  #|         actualBoundingBoxLeft: 1,
  #|         actualBoundingBoxRight: t.length * 8 - 1,
  #|         actualBoundingBoxAscent: 10,
  #|         actualBoundingBoxDescent: 3,
  #|         fontBoundingBoxAscent: 12,
  #|         fontBoundingBoxDescent: 4,
  #|         emHeightAscent: 11,
  #|         emHeightDescent: 3,
  #|         alphabeticBaseline: 0,
  #|         hangingBaseline: 9,
  #|         ideographicBaseline: -2,
  #|       };
  #|     }
  #|   }
  #|   class CanvasRenderingContext2D extends Mock2DContext {}
  #|   class OffscreenCanvasRenderingContext2D extends Mock2DContext {}
  #|   class HTMLCanvasElement {
  #|     constructor() { this.width = 300; this.height = 150; this._ctx = new CanvasRenderingContext2D(); }
  #|     getContext(id) { return id === "2d" ? this._ctx : null; }
  #|   }
  #|   class OffscreenCanvas {
  #|     constructor(w, h) { this.width = w; this.height = h; this._ctx = new OffscreenCanvasRenderingContext2D(); }
  #|     getContext(id) { return id === "2d" ? this._ctx : null; }
  #|   }
  #|   class Path2D {
  #|     constructor() { this.ops = []; }
  #|     moveTo(x, y) { this.ops.push(["moveTo", x, y]); }
  #|     lineTo(x, y) { this.ops.push(["lineTo", x, y]); }
  #|     rect(x, y, w, h) { this.ops.push(["rect", x, y, w, h]); }
  #|   }
  #|   class ImageData {
  #|     constructor(a, b, c) {
  #|       if (a instanceof Uint8ClampedArray) {
  #|         this.data = a; this.width = b; this.height = c || (a.length / (4 * b));
  #|       } else {
  #|         this.width = a; this.height = b; this.data = new Uint8ClampedArray(a * b * 4);
  #|       }
  #|     }
  #|   }
  #|   globalThis.HTMLCanvasElement = HTMLCanvasElement;
  #|   globalThis.CanvasRenderingContext2D = CanvasRenderingContext2D;
  #|   globalThis.OffscreenCanvas = OffscreenCanvas;
  #|   globalThis.OffscreenCanvasRenderingContext2D = OffscreenCanvasRenderingContext2D;
  #|   globalThis.Path2D = Path2D;
  #|   globalThis.ImageData = ImageData;
  #| }

///|
extern "js" fn uninstall_fake_canvas() -> Unit =
  #| () => {
  #|   for (const k of ["HTMLCanvasElement", "CanvasRenderingContext2D", "OffscreenCanvas", "OffscreenCanvasRenderingContext2D", "Path2D", "ImageData"]) {
  #|     if (globalThis.__orig_canvas[k] === undefined) delete globalThis[k];
  #|     else globalThis[k] = globalThis.__orig_canvas[k];
  #|   }
  #|   delete globalThis.__orig_canvas;
  #| }

///|
test "Canvas is_available guard and synthetic 2D + CanvasPath + ImageData" {
  if !@Canvas.is_available() {
    let e = try {
      ignore(@Canvas.Path2D::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
  }
  install_fake_canvas()
  assert_true(@Canvas.is_available())
  let canvas : @Canvas.HTMLCanvasElement = @JsRuntime.from_any(
    @JsRuntime.js_new(@JsRuntime.global_this()["HTMLCanvasElement"], []),
  )
  match canvas.get_context_2d() {
    None => fail("expected 2d context")
    Some(ctx) => {
      ctx.set_fill_color("#ff0000")
      ctx.begin_path()
      ctx.move_to(0.0, 0.0)
      ctx.line_to(10.0, 10.0)
      ctx.arc(5.0, 5.0, 2.0, 0.0, 6.28)
      ctx.close_path()
      ctx.fill()
      let img = ctx.get_image_data(0, 0, 2, 2)
      let px : FixedArray[Byte] = img.data()
      assert_eq(px.length(), 16)
      px[0] = b'\xff'
      assert_eq(img.data()[0], b'\xff')
      let rgba = Bytes::from_array([
        b'\x11', b'\x22', b'\x33', b'\xff',
        b'\x44', b'\x55', b'\x66', b'\x80',
      ][:])
      ctx.put_rgba_bytes(rgba, 2, 1, dx=3.0, dy=4.0)
      let ops = ctx.as_any().get_prop("ops")
      let last = ops.get_index(ops.get_prop("length").cast() - 1)
      assert_eq(last.get_index(0).cast(), "putImageData")
      assert_eq(last.get_index(2).cast(), 3)
      assert_eq(last.get_index(3).cast(), 4)
      let put_img : @Canvas.ImageData = @JsRuntime.from_any(last.get_index(1))
      assert_eq(put_img.width(), 2)
      assert_eq(put_img.height(), 1)
      assert_eq(put_img.data()[0], b'\x11')
      assert_eq(put_img.data()[7], b'\x80')
      assert_eq(ctx.measure_text_box("abc"), (24.0, 12.0, 4.0))
      let bad = try {
        ctx.put_rgba_bytes(rgba, 2, 2)
        false
      } catch {
        e => e.name() == "RangeError"
      }
      assert_true(bad)
    }
  }
  let p = @Canvas.Path2D::new()
  p.move_to(1.0, 2.0)
  p.line_to(3.0, 4.0)
  p.rect(0.0, 0.0, 10.0, 10.0)
  uninstall_fake_canvas()
}

///|
test "Canvas ImageData RGBA8 helpers, dirty rect upload, and MeasuredText" {
  install_fake_canvas()
  let rgba = Bytes::from_array([
    b'\xaa', b'\xbb', b'\xcc', b'\xff',
    b'\x10', b'\x20', b'\x30', b'\x40',
  ][:])
  let img = @Canvas.ImageData::from_rgba_bytes(rgba, 2, 1)
  assert_eq(img.width(), 2)
  assert_eq(img.height(), 1)
  assert_eq(img.to_rgba_bytes(), rgba)
  // Mutating JS ImageData buffer must not affect the original immutable Bytes
  img.data()[0] = b'\x00'
  assert_eq(rgba[0], b'\xaa')
  let fixed_src : FixedArray[Byte] = [b'\x01', b'\x02', b'\x03', b'\x04']
  let img_fixed = @Canvas.ImageData::from_rgba_fixed(fixed_src, 1, 1)
  assert_eq(img_fixed.to_rgba_bytes()[3], b'\x04')
  let canvas = @Canvas.HTMLCanvasElement::new()
  let ctx = canvas.get_context_2d().unwrap()
  ctx.put_image_data_rgba(
    rgba,
    2,
    1,
    dx=5,
    dy=6,
    dirty_x=1,
    dirty_y=0,
    dirty_width=1,
    dirty_height=1,
  )
  let ops = ctx.as_any().get_prop("ops")
  let last = ops.get_index(ops.get_prop("length").cast() - 1)
  assert_eq(last.get_index(0).cast(), "putImageDataDirty")
  assert_eq(last.get_index(2).cast(), 5)
  assert_eq(last.get_index(3).cast(), 6)
  assert_eq(last.get_index(4).cast(), 1)
  assert_eq(last.get_index(6).cast(), 1)
  // Full TextMetrics & UTF-16 surrogate pair length check ("A😀B" has UTF-16 length 4)
  let m = ctx.measure_text_metrics("A😀B")
  assert_eq(m.width, 32.0)
  assert_eq(m.font_height(), 16.0)
  assert_eq(m.actual_height(), 13.0)
  assert_eq(m.actual_width(), 32.0)
  assert_eq(m.line_height(), 16.0)
  let sparse = ctx.measure_text_metrics("__sparse__")
  assert_eq(sparse.width, 15.0)
  assert_eq(sparse.font_height(), 0.0)
  assert_eq(sparse.line_height(), 12.0)
  // OffscreenCanvas parity
  let off = @Canvas.OffscreenCanvas::new(16, 16)
  let octx = off.get_context_2d().unwrap()
  octx.put_image_data_rgba(rgba, 2, 1, dx=2, dy=3)
  assert_eq(octx.measure_text_box("hi"), (16.0, 12.0, 4.0))
  uninstall_fake_canvas()
}

///|
test "Canvas DrawBatch opcode recording, replay, and validation" {
  install_fake_canvas()
  let batch = @Canvas.DrawBatch::new(capacity=16)
  assert_true(batch.is_empty())
  batch.save()
  batch.translate(10.0, 20.0)
  batch.scale(2.0, 2.0)
  batch.rotate(0.5)
  batch.transform(1.0, 0.0, 0.0, 1.0, 3.0, 4.0)
  batch.set_transform(1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
  batch.reset_transform()
  batch.set_fill_color("#112233")
  batch.set_stroke_color("#445566")
  batch.set_global_alpha(0.75)
  batch.set_global_composite_operation("multiply")
  batch.set_line_width(2.5)
  batch.set_line_cap("round")
  batch.set_line_join("bevel")
  batch.set_miter_limit(8.0)
  batch.set_line_dash([4.0, 2.0])
  batch.set_line_dash_offset(1.0)
  batch.set_shadow("rgba(0,0,0,0.5)", 6.0, offset_x=1.0, offset_y=2.0)
  batch.set_font("14px monospace")
  batch.set_text_align("center")
  batch.set_text_baseline("middle")
  batch.clear_rect(0.0, 0.0, 100.0, 100.0)
  batch.fill_rect(1.0, 2.0, 30.0, 40.0)
  batch.stroke_rect(2.0, 3.0, 20.0, 10.0)
  batch.fill_round_rect(5.0, 5.0, 20.0, 10.0, radius=4.0)
  batch.begin_path()
  batch.move_to(0.0, 0.0)
  batch.line_to(10.0, 10.0)
  batch.quadratic_curve_to(12.0, 14.0, 16.0, 18.0)
  batch.bezier_curve_to(1.0, 2.0, 3.0, 4.0, 5.0, 6.0)
  batch.arc(5.0, 5.0, 3.0, 0.0, 3.14, counterclockwise=true)
  batch.ellipse(5.0, 5.0, 3.0, 2.0, 0.1, 0.0, 6.28)
  batch.rect(0.0, 0.0, 5.0, 5.0)
  batch.close_path()
  batch.stroke()
  batch.clip(evenodd=true)
  batch.fill_text("Hi🚀", 10.0, 20.0, max_width=80.0)
  batch.stroke_text("Ok", 1.0, 2.0)
  batch.restore()
  let expected_ops = batch.len()
  assert_true(expected_ops > 35)
  let canvas = @Canvas.HTMLCanvasElement::new()
  let ctx = canvas.get_context_2d().unwrap()
  let executed = ctx.replay_batch(batch)
  assert_eq(executed, expected_ops)
  assert_eq(ctx.global_alpha(), 0.75)
  assert_eq(ctx.line_width(), 2.5)
  assert_eq(ctx.font(), "14px monospace")
  assert_eq(ctx.get_line_dash(), [4.0, 2.0])
  // OffscreenCanvas replay parity & raw replay_opcodes
  let off = @Canvas.OffscreenCanvas::new(32, 32)
  let octx = off.get_context_2d().unwrap()
  assert_eq(batch.replay_offscreen(octx), expected_ops)
  assert_eq(
    octx.replay_opcodes(batch.opcodes(), batch.numbers(), batch.strings()),
    expected_ops,
  )
  // Clear & reuse
  batch.clear()
  assert_true(batch.is_empty())
  // Validation: unknown opcode and truncated operands raise RangeError
  let bad_op = try {
    ignore(ctx.replay_opcodes([999][:], [][:], [][:]))
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_op)
  let bad_trunc = try {
    ignore(ctx.replay_opcodes([@Canvas.OP_FILL_RECT][:], [1.0, 2.0][:], [][:]))
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_trunc)
  let bad_dash = try {
    ignore(
      ctx.replay_opcodes([@Canvas.OP_SET_LINE_DASH][:], [-1.0][:], [][:]),
    )
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_dash)
  uninstall_fake_canvas()
}

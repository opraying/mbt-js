///|
extern "js" fn install_fake_canvas() -> Unit =
  #| () => {
  #|   globalThis.__orig_canvas = {
  #|     HTMLCanvasElement: globalThis.HTMLCanvasElement,
  #|     CanvasRenderingContext2D: globalThis.CanvasRenderingContext2D,
  #|     Path2D: globalThis.Path2D,
  #|     ImageData: globalThis.ImageData,
  #|   };
  #|   class CanvasRenderingContext2D {
  #|     constructor() { this.ops = []; this.fillStyle = "#000"; this.strokeStyle = "#000"; }
  #|     beginPath() { this.ops.push("beginPath"); }
  #|     moveTo(x, y) { this.ops.push(["moveTo", x, y]); }
  #|     lineTo(x, y) { this.ops.push(["lineTo", x, y]); }
  #|     arc(x, y, r, s, e) { this.ops.push(["arc", x, y, r, s, e]); }
  #|     closePath() { this.ops.push("closePath"); }
  #|     fill() { this.ops.push(["fill", this.fillStyle]); }
  #|     getImageData(x, y, w, h) { return new ImageData(w, h); }
  #|   }
  #|   class HTMLCanvasElement {
  #|     constructor() { this.width = 300; this.height = 150; this._ctx = new CanvasRenderingContext2D(); }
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
  #|   globalThis.Path2D = Path2D;
  #|   globalThis.ImageData = ImageData;
  #| }

///|
extern "js" fn uninstall_fake_canvas() -> Unit =
  #| () => {
  #|   for (const k of ["HTMLCanvasElement", "CanvasRenderingContext2D", "Path2D", "ImageData"]) {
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
    }
  }
  let p = @Canvas.Path2D::new()
  p.move_to(1.0, 2.0)
  p.line_to(3.0, 4.0)
  p.rect(0.0, 0.0, 10.0, 10.0)
  uninstall_fake_canvas()
}

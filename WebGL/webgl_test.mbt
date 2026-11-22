///|
extern "js" fn install_fake_webgl() -> Unit =
  #| () => {
  #|   globalThis.__orig_webgl = globalThis.WebGLRenderingContext;
  #|   class WebGLRenderingContext {
  #|     readPixels(_x, _y, w, h, _fmt, _ty, pixels) {
  #|       if (pixels) { pixels[0] = 0xaa; pixels[1] = 0xbb; }
  #|     }
  #|   }
  #|   WebGLRenderingContext.COLOR_BUFFER_BIT = 0x4000;
  #|   WebGLRenderingContext.RGBA = 0x1908;
  #|   WebGLRenderingContext.UNSIGNED_BYTE = 0x1401;
  #|   globalThis.WebGLRenderingContext = WebGLRenderingContext;
  #| }

///|
extern "js" fn uninstall_fake_webgl() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_webgl === undefined) delete globalThis.WebGLRenderingContext;
  #|   else globalThis.WebGLRenderingContext = globalThis.__orig_webgl;
  #|   delete globalThis.__orig_webgl;
  #| }

///|
test "WebGL is_available guard and read_pixels FixedArray[Byte]" {
  if !@WebGL.is_available() {
    let e = try {
      ignore(@WebGL.WebGLRenderingContext::color_buffer_bit())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
  }
  install_fake_webgl()
  assert_true(@WebGL.is_available())
  assert_eq(@WebGL.WebGLRenderingContext::color_buffer_bit(), 0x4000)
  let gl : @WebGL.WebGLRenderingContext = @JsRuntime.from_any(
    @JsRuntime.js_new(@JsRuntime.global_this()["WebGLRenderingContext"], []),
  )
  let buf = FixedArray::make(4, b'\x00')
  gl.read_pixels(
    0,
    0,
    1,
    1,
    @WebGL.WebGLRenderingContext::rgba(),
    @WebGL.WebGLRenderingContext::unsigned_byte(),
    buf,
  )
  assert_eq(buf[0], b'\xaa')
  assert_eq(buf[1], b'\xbb')
  uninstall_fake_webgl()
}

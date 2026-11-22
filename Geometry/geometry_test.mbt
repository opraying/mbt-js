///|
extern "js" fn install_fake_geometry() -> Unit =
  #| () => {
  #|   globalThis.__orig_DOMPoint = globalThis.DOMPoint;
  #|   globalThis.__orig_DOMRect = globalThis.DOMRect;
  #|   globalThis.DOMPoint = class DOMPoint {
  #|     constructor(x = 0, y = 0, z = 0, w = 1) { this.x = x; this.y = y; this.z = z; this.w = w; }
  #|     matrixTransform() { return new DOMPoint(this.x + 1, this.y + 2, this.z, this.w); }
  #|   };
  #|   globalThis.DOMRect = class DOMRect {
  #|     constructor(x = 0, y = 0, width = 0, height = 0) {
  #|       this.x = x; this.y = y; this.width = width; this.height = height;
  #|       this.top = y; this.left = x; this.right = x + width; this.bottom = y + height;
  #|     }
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_geometry() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_DOMPoint === undefined) delete globalThis.DOMPoint; else globalThis.DOMPoint = globalThis.__orig_DOMPoint;
  #|   if (globalThis.__orig_DOMRect === undefined) delete globalThis.DOMRect; else globalThis.DOMRect = globalThis.__orig_DOMRect;
  #|   delete globalThis.__orig_DOMPoint;
  #|   delete globalThis.__orig_DOMRect;
  #| }

///|
test "Geometry is_available guard on Node and synthetic DOMPoint/DOMRect" {
  if !@Geometry.is_available() {
    let e = try {
      ignore(@Geometry.DOMRect::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
    assert_eq(e.domain(), "NotSupportedError")
    assert_eq(e.code(), 9)
  }
  install_fake_geometry()
  assert_true(@Geometry.is_available())
  let pt = @Geometry.DOMPoint::new(x=3.0, y=4.0)
  assert_eq(pt.x(), 3.0)
  assert_eq(pt.y(), 4.0)
  assert_true(@Geometry.DOMPoint::cast(pt.as_any()) is Some(_))
  let rect = @Geometry.DOMRect::new(x=10.0, y=20.0, width=100.0, height=50.0)
  assert_eq(rect.width(), 100.0)
  assert_eq(rect.height(), 50.0)
  let ro : @Geometry.DOMRectReadOnly = rect.as_dom_rect_read_only()
  assert_eq(ro.right(), 110.0)
  uninstall_fake_geometry()
}

///|
extern "js" fn install_fake_observer() -> Unit =
  #| () => {
  #|   globalThis.__orig_ResizeObserver = globalThis.ResizeObserver;
  #|   globalThis.ResizeObserver = class ResizeObserver {
  #|     constructor(cb) { this._cb = cb; this._targets = []; }
  #|     observe(target) { this._targets.push(target); }
  #|     unobserve(target) { this._targets = this._targets.filter((t) => t !== target); }
  #|     disconnect() { this._targets = []; }
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_observer() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_ResizeObserver === undefined) delete globalThis.ResizeObserver; else globalThis.ResizeObserver = globalThis.__orig_ResizeObserver;
  #|   delete globalThis.__orig_ResizeObserver;
  #| }

///|
test "Observer is_available guard and synthetic ResizeObserver" {
  if !@Observer.is_available() {
    let e = try {
      ignore(@Observer.ResizeObserver::new(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () })))
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
  }
  install_fake_observer()
  assert_true(@Observer.is_available())
  let ro = @Observer.ResizeObserver::new(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
  ro.disconnect()
  uninstall_fake_observer()
}

///|
extern "js" fn install_fake_observer() -> Unit =
  #| () => {
  #|   globalThis.__orig_ResizeObserver = globalThis.ResizeObserver;
  #|   globalThis.__orig_IntersectionObserver = globalThis.IntersectionObserver;
  #|   globalThis.__observer_log = [];
  #|   globalThis.ResizeObserver = class ResizeObserver {
  #|     constructor(cb) { this._cb = cb; this._targets = []; globalThis.__last_ro = this; }
  #|     observe(target) { this._targets.push(target); globalThis.__observer_log.push(["ro:observe", target]); }
  #|     unobserve(target) { this._targets = this._targets.filter((t) => t !== target); globalThis.__observer_log.push(["ro:unobserve", target]); }
  #|     disconnect() { this._targets = []; globalThis.__observer_log.push(["ro:disconnect"]); }
  #|   };
  #|   globalThis.IntersectionObserver = class IntersectionObserver {
  #|     constructor(cb, opts) { this._cb = cb; this._opts = opts || {}; this._targets = []; globalThis.__last_io = this; }
  #|     observe(target) { this._targets.push(target); globalThis.__observer_log.push(["io:observe", target]); }
  #|     unobserve(target) { this._targets = this._targets.filter((t) => t !== target); globalThis.__observer_log.push(["io:unobserve", target]); }
  #|     disconnect() { this._targets = []; globalThis.__observer_log.push(["io:disconnect"]); }
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_observer() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_ResizeObserver === undefined) delete globalThis.ResizeObserver; else globalThis.ResizeObserver = globalThis.__orig_ResizeObserver;
  #|   if (globalThis.__orig_IntersectionObserver === undefined) delete globalThis.IntersectionObserver; else globalThis.IntersectionObserver = globalThis.__orig_IntersectionObserver;
  #|   delete globalThis.__orig_ResizeObserver;
  #|   delete globalThis.__orig_IntersectionObserver;
  #|   delete globalThis.__last_ro;
  #|   delete globalThis.__last_io;
  #|   delete globalThis.__observer_log;
  #| }

///|
extern "js" fn trigger_last_resize(w : Double, h : Double) -> Unit =
  #| (w, h) => {
  #|   const ro = globalThis.__last_ro;
  #|   if (ro && ro._cb) ro._cb([{ contentRect: { width: w, height: h } }], ro);
  #| }

///|
extern "js" fn trigger_last_intersection(
  is_intersecting : Bool,
  ratio : Double,
) -> Unit =
  #| (is_intersecting, ratio) => {
  #|   const io = globalThis.__last_io;
  #|   if (io && io._cb) io._cb([{ isIntersecting: is_intersecting, intersectionRatio: ratio }], io);
  #| }

///|
extern "js" fn last_io_threshold() -> Double =
  #| () => globalThis.__last_io?._opts?.threshold ?? -1

///|
extern "js" fn observer_log_has(tag : String) -> Bool =
  #| (tag) => (globalThis.__observer_log || []).some((e) => e[0] === tag)

///|
test "Observer is_available guard and synthetic ResizeObserver" {
  if !@Observer.is_available() {
    let e = try {
      ignore(
        @Observer.ResizeObserver::new(
          @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }),
        ),
      )
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
  }
  install_fake_observer()
  assert_true(@Observer.is_available())
  let ro = @Observer.ResizeObserver::new(
    @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }),
  )
  ro.disconnect()
  uninstall_fake_observer()
}

///|
test "Observer observe_box and observe_ratio subscriptions" {
  let target : @Dom.Element = @JsRuntime.from_any(@JsRuntime.new_object())
  if !@Observer.is_available() {
    let sub_unavail_r = @Observer.ResizeObserver::observe_box(target, fn(
      _w,
      _h,
    ) {
      ()
    })
    assert_false(sub_unavail_r.is_active())
    sub_unavail_r.cancel()
    let sub_unavail_i = @Observer.IntersectionObserver::observe_ratio(target, fn(
      _v,
      _r,
    ) {
      ()
    })
    assert_false(sub_unavail_i.is_active())
    sub_unavail_i.cancel()
  }
  install_fake_observer()
  let boxes : Array[(Double, Double)] = []
  let sub_r = @Observer.ResizeObserver::observe_box(target, fn(w, h) {
    boxes.push((w, h))
  })
  assert_true(sub_r.is_active())
  assert_true(observer_log_has("ro:observe"))
  trigger_last_resize(320.0, 240.0)
  assert_eq(boxes, [(320.0, 240.0)])
  sub_r.cancel()
  assert_false(sub_r.is_active())
  assert_true(observer_log_has("ro:unobserve"))
  assert_true(observer_log_has("ro:disconnect"))
  trigger_last_resize(640.0, 480.0)
  assert_eq(boxes, [(320.0, 240.0)])
  sub_r.cancel()

  let ratios : Array[(Bool, Double)] = []
  let sub_i = @Observer.IntersectionObserver::observe_ratio(
    target,
    fn(vis, r) { ratios.push((vis, r)) },
    threshold=0.25,
  )
  assert_true(sub_i.is_active())
  assert_eq(last_io_threshold(), 0.25)
  assert_true(observer_log_has("io:observe"))
  trigger_last_intersection(true, 0.75)
  assert_eq(ratios, [(true, 0.75)])
  sub_i.cancel()
  assert_false(sub_i.is_active())
  assert_true(observer_log_has("io:unobserve"))
  assert_true(observer_log_has("io:disconnect"))
  trigger_last_intersection(false, 0.0)
  assert_eq(ratios, [(true, 0.75)])
  uninstall_fake_observer()
}

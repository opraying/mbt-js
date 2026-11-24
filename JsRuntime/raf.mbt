///|
/// Browser animation frame helpers and host availability guards.

///|
extern "js" fn ffi_browser_raf_available() -> Bool =
  #| () => typeof requestAnimationFrame === "function" && typeof cancelAnimationFrame === "function"

///|
/// Whether browser animation frame APIs (`requestAnimationFrame` /
/// `cancelAnimationFrame`) are available on this host.
pub fn has_animation_frame() -> Bool {
  ffi_browser_raf_available()
}

///|
fn require_animation_frame() -> Unit raise JsError {
  if !has_animation_frame() {
    raise JsError::new(
      "NotSupportedError",
      "Browser animation frame APIs are not available on this host",
    )
  }
}

///|
extern "js" fn ffi_request_animation_frame(cb : Any) -> Int =
  #| (cb) => requestAnimationFrame(cb) | 0

///|
/// Schedule `cb(timestamp_ms)` for the next animation frame. Returns the
/// numeric handle for `cancel_animation_frame`.
pub fn request_animation_frame(cb : (Double) -> Unit) -> Int raise JsError {
  require_animation_frame()
  from_any(try_sync(fn() { any(ffi_request_animation_frame(from_fn1(cb))) }))
}

///|
/// Cancel a previously scheduled animation frame request.
pub extern "js" fn cancel_animation_frame(id : Int) -> Unit =
  #| (id) => { if (typeof cancelAnimationFrame === "function") cancelAnimationFrame(id); }

///|
/// Schedule `cb(timestamp_ms)` on the next animation frame and return a
/// cancellable `Subscription`.
pub fn on_animation_frame(cb : (Double) -> Unit) -> Subscription raise JsError {
  let alive : Ref[Bool] = { val: true }
  let id = request_animation_frame(fn(ts) {
    if alive.val {
      alive.val = false
      cb(ts)
    }
  })
  Subscription::new(
    fn() {
      if alive.val {
        alive.val = false
        cancel_animation_frame(id)
      }
    },
    is_active=fn() { alive.val },
  )
}

///|
extern "js" fn ffi_next_animation_frame(on_id : Any) -> Promise[Double] =
  #| (on_id) => new Promise((resolve) => {
  #|   const id = requestAnimationFrame((ts) => resolve(ts));
  #|   on_id(id | 0);
  #| })

///|
/// Suspend until the next browser animation frame and return its timestamp
/// (milliseconds). Cancels the frame request if the MoonBit task is cancelled.
pub async fn next_animation_frame() -> Double raise JsError {
  require_animation_frame()
  let id : Ref[Int] = { val: 0 }
  errdefer {
    if id.val != 0 {
      cancel_animation_frame(id.val)
    }
  }
  let p = ffi_next_animation_frame(from_fn1(fn(raf_id : Int) { id.val = raf_id }))
  p.wait()
}

///|
fn iter_observer_entries(
  alive : Ref[Bool],
  entries : @JsRuntime.Any,
  f : (@JsRuntime.Any) -> Unit,
) -> Unit {
  if !alive.val || !@JsRuntime.is_object(entries) {
    return
  }
  let len_val = entries["length"]
  if @JsRuntime.js_typeof(len_val) != "number" {
    return
  }
  let len : Int = len_val.cast()
  for i in 0..<len {
    if !alive.val {
      return
    }
    let raw_entry = entries.get_index(i)
    if @JsRuntime.is_object(raw_entry) {
      f(raw_entry)
    }
  }
}

///|
/// Subscribe to `ResizeObserver` size changes on `target`, invoking
/// `handler(width, height)` with each entry's `contentRect` dimensions.
/// Calling `cancel()` unobserves `target` and disconnects the observer.
/// Returns `Subscription::empty()` when `ResizeObserver` is unavailable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ResizeObserver
pub fn ResizeObserver::observe_box(
  target : @Dom.Element,
  handler : (Double, Double) -> Unit,
) -> @JsRuntime.Subscription {
  if @JsRuntime.js_typeof(@JsRuntime.global_this()["ResizeObserver"]) !=
    "function" {
    return @JsRuntime.Subscription::empty()
  }
  let alive : Ref[Bool] = { val: true }
  let cb = @JsRuntime.from_fn1(fn(entries : @JsRuntime.Any) {
    iter_observer_entries(alive, entries, fn(raw_entry) {
      if @JsRuntime.is_object(raw_entry["contentRect"]) {
        let entry : ResizeObserverEntry = @JsRuntime.from_any(raw_entry)
        let rect = entry.content_rect()
        handler(rect.width(), rect.height())
      }
    })
  })
  let ro = ResizeObserver::new(cb) catch {
    _ => return @JsRuntime.Subscription::empty()
  }
  ro.observe(target) catch {
    _ => {
      ro.disconnect() catch {
        _ => ()
      }
      return @JsRuntime.Subscription::empty()
    }
  }
  @JsRuntime.Subscription::new(
    fn() {
      if alive.val {
        alive.val = false
        ro.unobserve(target) catch {
          _ => ()
        }
        ro.disconnect() catch {
          _ => ()
        }
      }
    },
    is_active=fn() { alive.val },
  )
}

///|
/// Subscribe to `IntersectionObserver` visibility changes on `target`, invoking
/// `handler(is_intersecting, intersection_ratio)` for each entry.
/// Calling `cancel()` unobserves `target` and disconnects the observer.
/// Returns `Subscription::empty()` when `IntersectionObserver` is unavailable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/IntersectionObserver
pub fn IntersectionObserver::observe_ratio(
  target : @Dom.Element,
  handler : (Bool, Double) -> Unit,
  threshold? : Double = 0.0,
) -> @JsRuntime.Subscription {
  if @JsRuntime.js_typeof(@JsRuntime.global_this()["IntersectionObserver"]) !=
    "function" {
    return @JsRuntime.Subscription::empty()
  }
  let alive : Ref[Bool] = { val: true }
  let cb = @JsRuntime.from_fn1(fn(entries : @JsRuntime.Any) {
    iter_observer_entries(alive, entries, fn(raw_entry) {
      let entry : IntersectionObserverEntry = @JsRuntime.from_any(raw_entry)
      handler(entry.is_intersecting(), entry.intersection_ratio())
    })
  })
  let io = IntersectionObserver::new(cb, threshold=@JsRuntime.any(threshold)) catch {
    _ => return @JsRuntime.Subscription::empty()
  }
  io.observe(target) catch {
    _ => {
      io.disconnect() catch {
        _ => ()
      }
      return @JsRuntime.Subscription::empty()
    }
  }
  @JsRuntime.Subscription::new(
    fn() {
      if alive.val {
        alive.val = false
        io.unobserve(target) catch {
          _ => ()
        }
        io.disconnect() catch {
          _ => ()
        }
      }
    },
    is_active=fn() { alive.val },
  )
}

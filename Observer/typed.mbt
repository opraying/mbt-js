///|
/// - **Overlay**: raii-async
fn read_entries_length(entries : @JsRuntime.Any) -> Int32? {
  let len_val = entries.get_prop("length")
  if @JsRuntime.js_typeof(len_val) == "number" {
    let d : Double = len_val.cast()
    if d == d && d >= 0.0 {
      Some(d.to_int())
    } else {
      None
    }
  } else {
    None
  }
}

///|
fn observe_element(
  ctor_name : String,
  target : @Dom.Element,
  options : @JsRuntime.Any,
  on_entry : (@JsRuntime.Any) -> Unit,
) -> @JsRuntime.Subscription {
  let ctor = @JsRuntime.global_this().get_prop(ctor_name)
  if @JsRuntime.js_typeof(ctor) != "function" {
    return @JsRuntime.Subscription::empty()
  }
  let alive : Ref[Bool] = { val: true, }
  let cb = @JsRuntime.from_fn1(fn(entries : @JsRuntime.Any) {
    if !alive.val || !@JsRuntime.is_object(entries) {
      return
    }
    if read_entries_length(entries) is Some(len) {
      for i in 0..<len {
        if !alive.val {
          return
        }
        let e = entries.get_index(i)
        if @JsRuntime.is_object(e) {
          on_entry(e)
        }
      }
    }
  })
  let obs = @JsRuntime.try_sync(fn() {
    if @JsRuntime.is_undefined(options) {
      @JsRuntime.js_new(ctor, [cb])
    } else {
      @JsRuntime.js_new(ctor, [cb, options])
    }
  }) catch {
    _ => return @JsRuntime.Subscription::empty()
  }
  let started = try {
    ignore(@JsRuntime.try_sync(fn() { obs.call("observe", [target.as_any()]) }))
    true
  } catch {
    _ => false
  }
  if !started {
    ignore(
      @JsRuntime.try_sync(fn() { obs.call("disconnect", []) }) catch {
        _ => @JsRuntime.undefined()
      },
    )
    return @JsRuntime.Subscription::empty()
  }
  @JsRuntime.Subscription::new(
    fn() {
      if !alive.val {
        return
      }
      alive.val = false
      ignore(
        @JsRuntime.try_sync(fn() { obs.call("unobserve", [target.as_any()]) }) catch {
          _ => @JsRuntime.undefined()
        },
      )
      ignore(
        @JsRuntime.try_sync(fn() { obs.call("disconnect", []) }) catch {
          _ => @JsRuntime.undefined()
        },
      )
    },
    is_active=fn() { alive.val },
  )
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
  observe_element("ResizeObserver", target, @JsRuntime.undefined(), fn(
    raw_entry,
  ) {
    if @JsRuntime.is_object(raw_entry["contentRect"]) {
      let entry : ResizeObserverEntry = @JsRuntime.from_any(raw_entry)
      let rect = entry.content_rect()
      handler(rect.width(), rect.height())
    }
  })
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
  threshold~ : Double = 0.0,
) -> @JsRuntime.Subscription {
  observe_element(
    "IntersectionObserver",
    target,
    @JsRuntime.from_entries([("threshold", @JsRuntime.any(threshold))]),
    fn(raw_entry) {
      let entry : IntersectionObserverEntry = @JsRuntime.from_any(raw_entry)
      handler(entry.is_intersecting(), entry.intersection_ratio())
    },
  )
}

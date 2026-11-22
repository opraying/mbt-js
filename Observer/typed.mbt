///|
extern "js" fn ffi_observe_element(
  ctor_name : String,
  target : @Dom.Element,
  options : @JsRuntime.Any,
  on_entry : (@JsRuntime.Any) -> Unit,
) -> @JsRuntime.Any =
  #| (ctorName, target, options, onEntry) => {
  #|   const Ctor = globalThis[ctorName];
  #|   if (typeof Ctor !== "function") return null;
  #|   let alive = true;
  #|   let obs;
  #|   const cb = (entries) => {
  #|     if (!alive || entries == null || typeof entries !== "object") return;
  #|     const len = entries.length;
  #|     if (typeof len !== "number") return;
  #|     for (let i = 0; i < len; i++) {
  #|       if (!alive) return;
  #|       const e = entries[i];
  #|       if (e != null && typeof e === "object") onEntry(e);
  #|     }
  #|   };
  #|   try {
  #|     obs = options === undefined ? new Ctor(cb) : new Ctor(cb, options);
  #|     obs.observe(target);
  #|   } catch (_) {
  #|     if (obs) try { obs.disconnect(); } catch (_) {}
  #|     return null;
  #|   }
  #|   return () => {
  #|     if (!alive) return;
  #|     alive = false;
  #|     try { obs.unobserve(target); } catch (_) {}
  #|     try { obs.disconnect(); } catch (_) {}
  #|   };
  #| }

///|
extern "js" fn ffi_threshold_opt(threshold : Double) -> @JsRuntime.Any =
  #| (threshold) => ({ threshold })

///|
fn observe_element(
  ctor_name : String,
  target : @Dom.Element,
  options : @JsRuntime.Any,
  on_entry : (@JsRuntime.Any) -> Unit,
) -> @JsRuntime.Subscription {
  let cancel = ffi_observe_element(ctor_name, target, options, on_entry)
  if @JsRuntime.is_nullish(cancel) {
    @JsRuntime.Subscription::empty()
  } else {
    @JsRuntime.Subscription::new(fn() { ignore(cancel.invoke([])) })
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
  observe_element("ResizeObserver", target, @JsRuntime.undefined(), fn(raw_entry) {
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
  threshold? : Double = 0.0,
) -> @JsRuntime.Subscription {
  observe_element(
    "IntersectionObserver",
    target,
    ffi_threshold_opt(threshold),
    fn(raw_entry) {
      let entry : IntersectionObserverEntry = @JsRuntime.from_any(raw_entry)
      handler(entry.is_intersecting(), entry.intersection_ratio())
    },
  )
}

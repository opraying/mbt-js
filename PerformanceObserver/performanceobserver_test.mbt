///|
test "PerformanceObserver skipped when missing" {
  if @JsRuntime.is_undefined(
    @JsRuntime.global_this().get("PerformanceObserver"),
  ) {
    ()
  } else {
    let obs = @PerformanceObserver.PerformanceObserver::PerformanceObserver(
      @JsRuntime.from_fn1(fn(_e : @JsRuntime.Any) { () }),
    )
    obs.disconnect()
  }
}

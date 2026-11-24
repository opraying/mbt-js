///|
test "Temporal Instant epoch_milliseconds Double roundtrip beyond Int32" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("Temporal")) {
    ()
  } else {
    let ms = 1732400000000.0
    let inst = @Temporal.Instant::from_epoch_milliseconds(ms)
    assert_eq(inst.epoch_milliseconds(), ms)
  }
}

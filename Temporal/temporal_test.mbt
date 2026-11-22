///|
test "Temporal skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("Temporal")) {
    ()
  } else {
    ignore(@Temporal.instant())
    assert_true(@Temporal.time_zone_id().length() > 0)
    let inst = @Temporal.Instant::from(@JsRuntime.any("1970-01-01T00:00:00Z"))
    ignore(inst.epoch_milliseconds())
    ignore(inst.to_string())
    ignore(inst.equals(@JsRuntime.any(inst)))
    ignore(inst.add(@JsRuntime.any("PT0S")))
    ignore(@Temporal.Instant::from_epoch_milliseconds(0))
    let d = @Temporal.PlainDate::from(@JsRuntime.any("1970-01-01"))
    ignore(d.year())
    ignore(d.month())
    ignore(d.day())
    ignore(d.to_string())
    let dur = @Temporal.Duration::from(@JsRuntime.any("PT1S"))
    ignore(dur.seconds())
    ignore(dur.hours())
    ignore(dur.minutes())
    ignore(dur.to_string())
    ignore(@Temporal.PlainDateTime::from(@JsRuntime.any("1970-01-01T00:00:00")))
    ignore(@Temporal.PlainTime::from(@JsRuntime.any("00:00:00")))
    ignore(
      @Temporal.ZonedDateTime::from(
        @JsRuntime.any("1970-01-01T00:00:00+00:00[UTC]"),
      ),
    )
    ignore(@Temporal.PlainYearMonth::from(@JsRuntime.any("1970-01")))
    ignore(@Temporal.PlainMonthDay::from(@JsRuntime.any("01-01")))
  }
}

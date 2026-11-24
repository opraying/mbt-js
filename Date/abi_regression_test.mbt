///|
test "Date Double timestamps and invalid Date NaN safety" {
  let now = @Date.Date::now()
  assert_true(now > 1700000000000.0)
  let ts = 1732400000000.0
  let raw_ms = @JsRuntime.js_new(
    @JsRuntime.global_this().get("Date"),
    [@JsRuntime.any(ts)],
  )
  let d = @Date.Date::cast(raw_ms).unwrap()
  assert_eq(d.get_time(), ts)

  // Invalid Date must yield NaN without crashing (no BigInt(NaN) throw)
  let raw_invalid = @JsRuntime.js_new(
    @JsRuntime.global_this().get("Date"),
    [@JsRuntime.any("not-a-valid-date")],
  )
  let invalid = @Date.Date::cast(raw_invalid).unwrap()
  assert_true(invalid.get_time().is_nan())
  assert_true(@Date.Date::parse("not-a-valid-date").is_nan())
}

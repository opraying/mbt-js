///|
fn returned_performance() -> @Performance.Performance {
  @Performance.performance()
}

///|
test "now is finite and non-negative" {
  let t = @Performance.performance().now()
  assert_false(t.is_nan())
  assert_false(t.is_inf())
  assert_true(t >= 0.0)
}

///|
test "time_origin is non-negative" {
  let origin = @Performance.performance().time_origin()
  assert_true(origin >= 0.0)
}

///|
test "handle identity returns Performance" {
  let perf = returned_performance()
  let t = perf.now()
  assert_false(t.is_nan())
  assert_false(t.is_inf())
  assert_true(t >= 0.0)
}

///|
test "mark measure getEntriesByName" {
  let perf = @Performance.performance()
  ignore(perf.mark("mbt-js-mark"))
  ignore(perf.measure("mbt-js-measure", start_or_measure_options="mbt-js-mark"))
  ignore(perf.get_entries_by_name("mbt-js-mark"))
  ignore(perf.get_entries_by_type("mark"))
  ignore(perf.get_entries())
  perf.clear_marks()
  perf.clear_measures()
}

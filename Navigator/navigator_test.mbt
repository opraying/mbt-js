///|
test "navigator skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("navigator")) {
    ()
  } else {
    assert_true(@Navigator.user_agent().length() > 0)
    ignore(@Navigator.language())
    ignore(@Navigator.languages())
    ignore(@Navigator.hardware_concurrency())
    ignore(@Navigator.on_line())
    ignore(@Navigator.max_touch_points())
  }
}

///|
test "navigator skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("navigator")) {
    ()
  } else {
    assert_true(@Navigator.user_agent().length() > 0)
  }
}

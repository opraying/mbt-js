///|
test "localStorage skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("localStorage")) {
    ()
  } else {
    @Storage.local_storage_set_item("mbt-js-test", "1")
    assert_eq(@Storage.local_storage_get_item("mbt-js-test"), Some("1"))
    @Storage.local_storage_remove_item("mbt-js-test")
    assert_eq(@Storage.local_storage_get_item("mbt-js-test"), None)
  }
}

///|
test "sessionStorage skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("sessionStorage")) {
    ()
  } else {
    @Storage.session_storage_set_item("mbt-js-test", "1")
    assert_eq(@Storage.session_storage_get_item("mbt-js-test"), Some("1"))
    @Storage.session_storage_remove_item("mbt-js-test")
    assert_eq(@Storage.session_storage_get_item("mbt-js-test"), None)
  }
}

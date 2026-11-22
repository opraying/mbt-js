///|
test "localStorage skipped when missing" {
  if @JsRuntime.is_undefined(@JsRuntime.global_this().get("localStorage")) {
    ()
  } else {
    @Storage.local_storage_set_item("mbt-js-test", "1")
    assert_eq(@Storage.local_storage_get_item("mbt-js-test"), Some("1"))
    @Storage.local_storage_remove_item("mbt-js-test")
    assert_eq(@Storage.local_storage_get_item("mbt-js-test"), None)
    @Storage.local_storage_set_item("mbt-js-k1", "v1")
    assert_true(@Storage.local_storage_length() >= 1)
    ignore(@Storage.local_storage_key(0))
    ignore(@Storage.local_storage_keys())
    @Storage.local_storage_clear()
    assert_eq(@Storage.local_storage_length(), 0)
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
    @Storage.session_storage_set_item("mbt-js-k2", "v2")
    assert_true(@Storage.session_storage_length() >= 1)
    ignore(@Storage.session_storage_key(0))
    ignore(@Storage.session_storage_keys())
    @Storage.session_storage_clear()
    assert_eq(@Storage.session_storage_length(), 0)
  }
}

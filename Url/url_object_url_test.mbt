///|
test "create_object_url skipped when missing" {
  let url = @JsRuntime.global_this().get("URL")
  if @JsRuntime.is_undefined(url) ||
    @JsRuntime.is_undefined(url.get("createObjectURL")) {
    ()
  } else {
    let blob = @Blob.Blob::Blob()
    let object_url = @Url.URL::create_object_url(blob.as_any())
    assert_true(object_url.length() > 0)
    @Url.URL::revoke_object_url(object_url)
  }
}

///|
test "NodeUrl pathToFileURL, fileURLToPath, and domain helpers" {
  let u = @NodeUrl.path_to_file_url("/tmp/hello world.txt")
  assert_eq(@NodeUrl.file_url_to_path_url(u), "/tmp/hello world.txt")
  assert_eq(@NodeUrl.file_url_to_path(u.href()), "/tmp/hello world.txt")
  let formatted = @NodeUrl.format(u, fragment=false)
  assert_true(formatted.has_prefix("file:"))
  let has_buf_helper = match @JsRuntime.builtin_module("node:url") {
    Some(m) => @JsRuntime.js_typeof(m.get("fileURLToPathBuffer")) == "function"
    None => false
  }
  if has_buf_helper {
    assert_true(formatted.has_prefix("file://"))
    assert_true(@NodeUrl.file_url_to_path_buffer(u.href()).length() > 0)
  }
  let http_opts = @NodeUrl.url_to_http_options(
    @Url.URL::new("https://example.com:8443/p?x=1"),
  )
  assert_eq((http_opts.get("hostname").cast() : String), "example.com")
  assert_eq((http_opts.get("port").cast() : Int32), 8443)
  assert_eq((http_opts.get("path").cast() : String), "/p?x=1")
  if !@JsRuntime.is_bun() {
    assert_eq(
      @NodeUrl.domain_to_ascii("español.example"),
      "xn--espaol-zwa.example",
    )
    assert_eq(
      @NodeUrl.domain_to_unicode("xn--espaol-zwa.example"),
      "español.example",
    )
  }
}

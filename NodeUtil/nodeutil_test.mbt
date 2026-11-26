///|
test "inspect returns a string" {
  assert_true(@NodeUtil.inspect(@JsRuntime.any(1)).length() > 0)
}

///|
test "promisify and parseArgs" {
  ignore(
    @NodeUtil.promisify(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () })),
  )
  ignore(
    @NodeUtil.parse_args(
      @JsRuntime.json_parse(
        "{\"args\":[\"--help\"],\"options\":{\"help\":{\"type\":\"boolean\"}}}",
      ),
    ),
  )
  assert_true(@NodeUtil.format("mbt-js").length() > 0)
  ignore(@NodeUtil.callbackify(@JsRuntime.from_fn0(fn() { 1 })))
  ignore(@NodeUtil.types())
  ignore(@NodeUtil.inherits)
}

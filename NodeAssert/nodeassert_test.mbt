///|
test "ok strictEqual deepEqual smoke" {
  @NodeAssert.ok(@JsRuntime.any(true))
  @NodeAssert.strict_equal(@JsRuntime.any(1), @JsRuntime.any(1))
  @NodeAssert.equal(@JsRuntime.any(1), @JsRuntime.any(1))
  @NodeAssert.not_equal(@JsRuntime.any(1), @JsRuntime.any(2))
  @NodeAssert.deep_equal(
    @JsRuntime.json_parse("{\"a\":1}"),
    @JsRuntime.json_parse("{\"a\":1}"),
  )
  @NodeAssert.deep_strict_equal(
    @JsRuntime.json_parse("{\"a\":1}"),
    @JsRuntime.json_parse("{\"a\":1}"),
  )
  @NodeAssert.does_not_throw(@JsRuntime.from_fn0(fn() { () }))
  try {
    @NodeAssert.fail(message="boom")
  } catch {
    _ => ()
  }
  try {
    @NodeAssert.throws(@JsRuntime.from_fn0(fn() { () }))
  } catch {
    _ => ()
  }
  @NodeAssert.match_("abc", @RegExp.RegExp::RegExp("a").as_any())
  @NodeAssert.does_not_match("abc", @RegExp.RegExp::RegExp("z").as_any())
  @NodeAssert.if_error(@JsRuntime.undefined())
}

///|
async test "promise resolve wait" {
  let n : Int = @JsRuntime.Promise::resolve(4).wait()
  assert_eq(n, 4)
}

///|
async test "sleep" {
  @JsRuntime.sleep_ms(1)
}

///|
test "user_agent returns a string" {
  let ua = @JsRuntime.user_agent()
  assert_true(ua.length() >= 0)
}

///|
test "host_self is a host object" {
  ignore(@JsRuntime.host_self())
}

///|
test "set_interval can be cleared" {
  let id = @JsRuntime.set_interval(fn() { () }, 10000)
  @JsRuntime.clear_interval(id)
}

///|
test "report_error does not throw" {
  @JsRuntime.report_error(@JsRuntime.any("mbt-js-report"))
}

///|
async test "with_resolvers resolve wait" {
  let bag = @JsRuntime.Promise::with_resolvers()
  let p : @JsRuntime.Promise[Int] = bag.get("promise").cast()
  ignore(bag.get("resolve").invoke([@JsRuntime.any(7)]))
  assert_eq(p.wait(), 7)
}

///|
async test "promise reject becomes JsError" {
  let threw = try {
    ignore(
      @JsRuntime.Promise::reject(@JsRuntime.any("nope")).wait(),
    )
    false
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => {
      ignore(message)
      true
    }
  }
  assert_true(threw)
}

///|
async test "promise all race allSettled any" {
  let xs = @JsRuntime.json_parse("[1]")
  ignore(@JsRuntime.Promise::all(xs).wait())
  ignore(@JsRuntime.Promise::race(xs).wait())
  ignore(@JsRuntime.Promise::all_settled(xs).wait())
  ignore(@JsRuntime.Promise::any(xs).wait())
}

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

///|
extern "js" fn test_async_gen() -> @JsRuntime.Any =
  #| () => ({ async *[Symbol.asyncIterator]() { yield 10; yield 20; yield 30; } })

///|
extern "js" fn test_throw_with_cause() -> Unit =
  #| () => { throw new Error("boom", { cause: "root-cause" }); }

///|
extern "js" fn test_throw_string() -> Unit =
  #| () => { throw "plain-string"; }

///|
test "JsError stack and cause" {
  let e1 = try {
    ignore(@JsRuntime.try_sync(fn() { test_throw_with_cause(); @JsRuntime.undefined() }))
    panic()
  } catch {
    e => e
  }
  assert_eq(e1.message(), "boom")
  assert_true(e1.stack() is Some(_))
  match e1.cause() {
    Some(c) => assert_eq((c.cast() : String), "root-cause")
    None => fail("expected cause")
  }
  let e2 = try {
    ignore(@JsRuntime.try_sync(fn() { test_throw_string(); @JsRuntime.undefined() }))
    panic()
  } catch {
    e => e
  }
  assert_true(e2.stack() is None)
  assert_true(e2.cause() is None)
}

///|
async test "async_iter_next iterates async iterable" {
  let gen = test_async_gen()
  let got : Array[Int] = []
  while @JsRuntime.async_iter_next(gen) is Some(v) {
    got.push(v.cast())
  }
  assert_eq(got, [10, 20, 30])
}

///|
test "from_fn4 and from_fn5" {
  let f4 = @JsRuntime.from_fn4(fn(a : Int, b : Int, c : Int, d : Int) -> Int {
    a + b + c + d
  })
  let r4 : Int = f4.invoke([
    @JsRuntime.any(1),
    @JsRuntime.any(2),
    @JsRuntime.any(3),
    @JsRuntime.any(4),
  ]).cast()
  assert_eq(r4, 10)
  let f5 = @JsRuntime.from_fn5(fn(
    a : Int,
    b : Int,
    c : Int,
    d : Int,
    e : Int,
  ) -> Int {
    a + b + c + d + e
  })
  let r5 : Int = f5.invoke([
    @JsRuntime.any(1),
    @JsRuntime.any(2),
    @JsRuntime.any(3),
    @JsRuntime.any(4),
    @JsRuntime.any(5),
  ]).cast()
  assert_eq(r5, 15)
}

///|
async test "has_animation_frame and NotSupportedError guards on Node" {
  if !@JsRuntime.has_animation_frame() {
    let e1 = try {
      ignore(@JsRuntime.request_animation_frame(fn(_ts) { () }))
      panic()
    } catch {
      e => e
    }
    assert_true(e1.is_unavailable())
    assert_eq(e1.domain(), "NotSupportedError")
    let e2 = try {
      ignore(@JsRuntime.on_animation_frame(fn(_ts) { () }))
      panic()
    } catch {
      e => e
    }
    assert_true(e2.is_unavailable())
    assert_eq(e2.domain(), "NotSupportedError")
    let e3 = try {
      ignore(@JsRuntime.next_animation_frame())
      panic()
    } catch {
      e => e
    }
    assert_true(e3.is_unavailable())
    assert_eq(e3.domain(), "NotSupportedError")
    @JsRuntime.cancel_animation_frame(0)
  }
}

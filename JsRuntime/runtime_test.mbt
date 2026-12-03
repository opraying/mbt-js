///|
async test "promise resolve wait" {
  let n : Int32 = @JsRuntime.Promise::resolve(4).wait()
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
  // Bun dispatches `reportError` to Node's `uncaughtException` hook and exits 1
  // if no listener intercepts it.
  if @JsRuntime.is_bun() {
    let proc = @JsRuntime.global_this().get("process")
    if @JsRuntime.is_object(proc) &&
      @JsRuntime.js_typeof(proc.get("on")) == "function" {
      let seen : Ref[Bool] = { val: false, }
      let listener = @JsRuntime.from_fn1(fn(_err : @JsRuntime.Any) {
        seen.val = true
      })
      ignore(proc.call("on", [@JsRuntime.any("uncaughtException"), listener]))
      @JsRuntime.report_error(@JsRuntime.any("mbt-js-report"))
      ignore(proc.call("off", [@JsRuntime.any("uncaughtException"), listener]))
      assert_true(seen.val)
      return
    }
  }
  @JsRuntime.report_error(@JsRuntime.any("mbt-js-report"))
}

///|
async test "with_resolvers resolve wait" {
  let bag = @JsRuntime.Promise::with_resolvers()
  let p : @JsRuntime.Promise[Int32] = bag.get("promise").cast()
  ignore(bag.get("resolve").invoke([@JsRuntime.any(7)]))
  assert_eq(p.wait(), 7)
}

///|
async test "promise reject becomes JsError" {
  let threw = try {
    ignore(@JsRuntime.Promise::reject(@JsRuntime.any("nope")).wait())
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
    ignore(
      @JsRuntime.try_sync(fn() {
        test_throw_with_cause()
        @JsRuntime.undefined()
      }),
    )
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
    ignore(
      @JsRuntime.try_sync(fn() {
        test_throw_string()
        @JsRuntime.undefined()
      }),
    )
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
  let got : Array[Int32] = []
  while @JsRuntime.async_iter_next(gen) is Some(v) {
    got.push(v.cast())
  }
  assert_eq(got, [10, 20, 30])
}

///|
test "from_fn4 and from_fn5" {
  let f4 = @JsRuntime.from_fn4(fn(
    a : Int32,
    b : Int32,
    c : Int32,
    d : Int32,
  ) -> Int32 {
    a + b + c + d
  })
  let r4 : Int32 = f4
    .invoke([
      @JsRuntime.any(1),
      @JsRuntime.any(2),
      @JsRuntime.any(3),
      @JsRuntime.any(4),
    ])
    .cast()
  assert_eq(r4, 10)
  let f5 = @JsRuntime.from_fn5(fn(
    a : Int32,
    b : Int32,
    c : Int32,
    d : Int32,
    e : Int32,
  ) -> Int32 {
    a + b + c + d + e
  })
  let r5 : Int32 = f5
    .invoke([
      @JsRuntime.any(1),
      @JsRuntime.any(2),
      @JsRuntime.any(3),
      @JsRuntime.any(4),
      @JsRuntime.any(5),
    ])
    .cast()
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

///|
extern "js" fn test_make_cross_realm_window() -> @JsRuntime.Any =
  #| () => {
  #|   class RealmWindow {}
  #|   const realm = new RealmWindow();
  #|   realm.document = {};
  #|   realm.eval = (code) => {
  #|     return new Function("realm", `with (realm) { return (${code}); }`)(realm);
  #|   };
  #|   return realm;
  #| }

///|
extern "js" fn test_make_realm_with_builtins() -> @JsRuntime.Any =
  #| () => {
  #|   const realm = {
  #|     document: {},
  #|     Date: Object.assign(function FakeDate() {}, {
  #|       now: () => 999999,
  #|       marker: "orig-date",
  #|     }),
  #|     performance: {
  #|       now: () => 888888,
  #|       marker: "orig-perf",
  #|     },
  #|     requestAnimationFrame: () => -1,
  #|     cancelAnimationFrame: () => {},
  #|   };
  #|   realm.eval = (code) => {
  #|     return new Function("realm", `with (realm) { return (${code}); }`)(realm);
  #|   };
  #|   return realm;
  #| }

///|
test "is_window_like and realm eval/slot helpers" {
  assert_false(@JsRuntime.is_window_like(@JsRuntime.null()))
  assert_false(@JsRuntime.is_window_like(@JsRuntime.undefined()))
  assert_false(@JsRuntime.is_window_like(@JsRuntime.any(42)))
  assert_false(@JsRuntime.is_window_like(@JsRuntime.new_object()))
  let bad_doc = @JsRuntime.new_object()
  bad_doc.set("document", @JsRuntime.null())
  bad_doc.set("eval", @JsRuntime.from_fn1(fn(x : @JsRuntime.Any) { x }))
  assert_false(@JsRuntime.is_window_like(bad_doc))

  let realm = test_make_cross_realm_window()
  assert_true(@JsRuntime.is_window_like(realm))
  @JsRuntime.realm_set(
    realm,
    "__holt_add",
    @JsRuntime.from_fn2(fn(a : Int32, b : Int32) -> Int32 { a + b }),
  )
  let got_fn = @JsRuntime.realm_get(realm, "__holt_add")
  assert_false(@JsRuntime.is_undefined(got_fn))
  let res : Int32 = @JsRuntime.realm_eval(realm, "__holt_add(19, 23)").cast()
  assert_eq(res, 42)

  let err = try {
    ignore(
      @JsRuntime.realm_eval(
        realm, "(() => { throw new TypeError('realm-boom'); })()",
      ),
    )
    panic()
  } catch {
    e => e
  }
  assert_eq(err.name(), "TypeError")
  assert_eq(err.message(), "realm-boom")

  // Nullish safety on realm_get / realm_set
  @JsRuntime.realm_set(@JsRuntime.null(), "x", @JsRuntime.any(1))
  assert_true(
    @JsRuntime.is_undefined(@JsRuntime.realm_get(@JsRuntime.null(), "x")),
  )
}

///|
test "VirtualClock deterministic frames, RAF scheduling, cancel, error, and restore" {
  let orig_global_date_now = @JsRuntime.global_this()["Date"]["now"]
  let orig_global_raf = @JsRuntime.global_this()["requestAnimationFrame"]

  // 1. Minimal mock without Date / performance initially
  let minimal = test_make_cross_realm_window()
  let c1 = @JsRuntime.install_virtual_clock_on(minimal)
  assert_eq(c1.now(), 0.0)
  assert_eq(c1.frame(), 0)
  assert_eq(c1.frame_ms(), 1000.0 / 60.0)
  assert_eq(c1.pending_count(), 0)

  let log : Array[String] = []
  let timestamps : Array[Double] = []
  let nested_timestamps : Array[Double] = []
  let seen_date_now : Ref[Double] = { val: -1.0, }
  let seen_perf_now : Ref[Double] = { val: -1.0, }

  let raf = minimal["requestAnimationFrame"]
  let caf = minimal["cancelAnimationFrame"]

  let id1 : Int32 = raf
    .invoke([
      @JsRuntime.from_fn1(fn(ts : Double) {
        log.push("cb1")
        timestamps.push(ts)
        seen_date_now.val = minimal["Date"].call("now", []).cast()
        seen_perf_now.val = minimal["performance"].call("now", []).cast()
        // Scheduled inside frame 1 -> must run on frame 2
        ignore(
          raf.invoke([
            @JsRuntime.from_fn1(fn(ts2 : Double) {
              log.push("nested")
              nested_timestamps.push(ts2)
            }),
          ]),
        )
      }),
    ])
    .cast()
  ignore(id1)

  let id_cancelled : Int32 = raf
    .invoke([
      @JsRuntime.from_fn1(fn(_ts : Double) { log.push("should-not-run") }),
    ])
    .cast()

  let id2 : Int32 = raf
    .invoke([
      @JsRuntime.from_fn1(fn(ts : Double) {
        log.push("cb2")
        timestamps.push(ts)
      }),
    ])
    .cast()
  ignore(id2)

  // Cancel before step_frames
  ignore(caf.invoke([@JsRuntime.any(id_cancelled)]))
  assert_eq(c1.pending_count(), 2)

  // Global host must not have been mutated
  assert_true(
    @JsRuntime.js_equal(
      @JsRuntime.global_this()["Date"]["now"],
      orig_global_date_now,
    ),
  )
  assert_true(
    @JsRuntime.js_equal(
      @JsRuntime.global_this()["requestAnimationFrame"],
      orig_global_raf,
    ),
  )

  let t1 = c1.step_frames()
  assert_eq(t1, 1000.0 / 60.0)
  assert_eq(seen_date_now.val, t1)
  assert_eq(seen_perf_now.val, t1)
  assert_eq(c1.frame(), 1)
  assert_eq(c1.now(), t1)
  assert_eq(log, ["cb1", "cb2"])
  assert_eq(timestamps, [t1, t1])
  assert_eq(c1.pending_count(), 1)

  let t2 = c1.step_frames()
  assert_eq(t2, 2.0 * (1000.0 / 60.0))
  assert_eq(c1.frame(), 2)
  assert_eq(log, ["cb1", "cb2", "nested"])
  assert_eq(nested_timestamps, [t2])
  assert_eq(c1.pending_count(), 0)

  // Cancelling a sibling callback queued in the same frame skips it
  let same_frame_log : Array[String] = []
  let victim_ref : Ref[Int32] = { val: 0, }
  ignore(
    raf.invoke([
      @JsRuntime.from_fn1(fn(_ts : Double) {
        same_frame_log.push("first")
        ignore(caf.invoke([@JsRuntime.any(victim_ref.val)]))
      }),
    ]),
  )
  victim_ref.val = raf
    .invoke([
      @JsRuntime.from_fn1(fn(_ts : Double) { same_frame_log.push("victim") }),
    ])
    .cast()
  ignore(c1.step_frames())
  assert_eq(same_frame_log, ["first"])

  // set_now advances cleanly on subsequent step_frames
  c1.set_now(500.0)
  assert_eq(c1.now(), 500.0)
  let t4 = c1.step_frames(count=2)
  assert_eq(c1.frame(), 5)
  assert_eq(t4, 500.0 + 2.0 * (1000.0 / 60.0))

  // Callback error propagates as JsError
  ignore(
    raf.invoke([
      @JsRuntime.from_fn1(fn(_ts : Double) {
        @JsRuntime.throw_error("raf-failure")
      }),
    ]),
  )
  let step_err = try {
    ignore(c1.step_frames())
    panic()
  } catch {
    e => e
  }
  assert_eq(step_err.message(), "raf-failure")

  c1.restore()
  c1.restore() // idempotent
  assert_true(@JsRuntime.is_undefined(minimal["Date"]))
  assert_true(@JsRuntime.is_undefined(minimal["performance"]))
  assert_true(@JsRuntime.is_undefined(minimal["requestAnimationFrame"]))

  // 2. Realm with existing Date & performance preserves other properties & restores originals
  let with_builtins = test_make_realm_with_builtins()
  let c2 = @JsRuntime.install_virtual_clock_on(
    with_builtins,
    start_ms=100.0,
    frame_ms=10.0,
  )
  let d_marker : String = with_builtins["Date"]["marker"].cast()
  let p_marker : String = with_builtins["performance"]["marker"].cast()
  assert_eq(d_marker, "orig-date")
  assert_eq(p_marker, "orig-perf")
  assert_eq(
    (@JsRuntime.realm_eval(with_builtins, "Date.now()") : @JsRuntime.Any).cast(),
    100.0,
  )
  ignore(c2.step_frames(count=3))
  assert_eq(
    (@JsRuntime.realm_eval(with_builtins, "performance.now()") : @JsRuntime.Any).cast(),
    130.0,
  )
  c2.restore()
  assert_eq(
    (@JsRuntime.realm_eval(with_builtins, "Date.now()") : @JsRuntime.Any).cast(),
    999999.0,
  )
  assert_eq(
    (@JsRuntime.realm_eval(with_builtins, "performance.now()") : @JsRuntime.Any).cast(),
    888888.0,
  )
  let restored_raf : Int32 = with_builtins["requestAnimationFrame"]
    .invoke([])
    .cast()
  assert_eq(restored_raf, -1)
}

///|
extern "js" fn test_make_method_target() -> @JsRuntime.Any =
  #| () => {
  #|   const proto = { inherited: 77 };
  #|   const obj = Object.create(proto);
  #|   obj.sum = function(a, b) { return this.base + a + b; };
  #|   obj.base = 10;
  #|   obj.boom = function() { throw new RangeError("method-boom"); };
  #|   return obj;
  #| }

///|
test "Any::get_prop, set_prop, has_prop, delete_prop, and call_method" {
  let obj = test_make_method_target()
  assert_true(obj.has_prop("base"))
  assert_true(obj.has_prop("inherited"))
  assert_false(obj.has_prop("missing"))

  assert_eq((obj.get_prop("base").cast() : Int32), 10)
  assert_true(@JsRuntime.is_undefined(obj.get_prop("missing")))

  obj.set_prop("extra", @JsRuntime.any("hello"))
  assert_true(obj.has_prop("extra"))
  assert_eq((obj.get_prop("extra").cast() : String), "hello")
  assert_true(obj.delete_prop("extra"))
  assert_false(obj.has_prop("extra"))

  // Function receivers support has_prop / delete_prop / get_prop
  let fn_val = @JsRuntime.from_fn1(fn(x : Int32) -> Int32 { x })
  fn_val.set_prop("tag", @JsRuntime.any("fn-tag"))
  assert_true(fn_val.has_prop("tag"))
  assert_eq((fn_val.get_prop("tag").cast() : String), "fn-tag")
  assert_true(fn_val.delete_prop("tag"))
  assert_false(fn_val.has_prop("tag"))

  // Nullish and primitive safety
  let nul = @JsRuntime.null()
  let undef = @JsRuntime.undefined()
  let num = @JsRuntime.any(123)
  assert_true(@JsRuntime.is_undefined(nul.get_prop("a")))
  assert_true(@JsRuntime.is_undefined(undef.get_prop("a")))
  nul.set_prop("a", @JsRuntime.any(1))
  undef.set_prop("a", @JsRuntime.any(1))
  assert_false(nul.has_prop("a"))
  assert_false(undef.has_prop("a"))
  assert_false(num.has_prop("toFixed"))
  assert_false(nul.delete_prop("a"))
  assert_false(undef.delete_prop("a"))
  assert_false(num.delete_prop("a"))

  // call_method preserves `this` binding and converts throws to JsError
  let res : Int32 = obj
    .call_method("sum", [@JsRuntime.any(5), @JsRuntime.any(3)])
    .cast()
  assert_eq(res, 18)

  let err_boom = try {
    ignore(obj.call_method("boom", []))
    panic()
  } catch {
    e => e
  }
  assert_eq(err_boom.name(), "RangeError")
  assert_eq(err_boom.message(), "method-boom")

  let err_missing = try {
    ignore(obj.call_method("notAMethod", []))
    panic()
  } catch {
    e => e
  }
  assert_eq(err_missing.name(), "TypeError")

  let err_null = try {
    ignore(nul.call_method("foo", []))
    panic()
  } catch {
    e => e
  }
  assert_eq(err_null.name(), "TypeError")
}

///|
test "Subscription::empty and Subscription::combine" {
  let empty = @JsRuntime.Subscription::empty()
  assert_false(empty.is_active())
  empty.cancel()
  assert_false(empty.is_active())

  let log : Array[String] = []
  let active_a : Ref[Bool] = { val: true, }
  let active_b : Ref[Bool] = { val: true, }
  let sub_a = @JsRuntime.Subscription::new(
    fn() {
      active_a.val = false
      log.push("a")
    },
    is_active=fn() { active_a.val },
  )
  let sub_b = @JsRuntime.Subscription::new(
    fn() {
      active_b.val = false
      log.push("b")
    },
    is_active=fn() { active_b.val },
  )
  let combined = @JsRuntime.Subscription::combine([sub_a, sub_b])
  assert_true(combined.is_active())
  sub_a.cancel()
  assert_true(combined.is_active())
  combined.cancel()
  assert_false(combined.is_active())
  combined.cancel()
  assert_eq(log, ["a", "b"])
  assert_false(@JsRuntime.Subscription::combine([]).is_active())
}

///|
struct TestJsBox {
  raw : @JsRuntime.Any
}

///|
impl @JsRuntime.JsValue for TestJsBox with fn as_any(self : TestJsBox) -> @JsRuntime.Any {
  self.raw
}

///|
fn[V : @JsRuntime.JsValue] read_test_tag(v : V) -> String {
  v.as_any().get_prop("tag").cast()
}

///|
test "JsValue trait works for Any and custom types" {
  let obj = @JsRuntime.new_object()
  obj.set_prop("tag", @JsRuntime.any("ok"))
  assert_eq(read_test_tag(obj), "ok")
  let boxed : TestJsBox = { raw: obj, }
  assert_eq(read_test_tag(boxed), "ok")
}

///|
async test "with_async_scope, AsyncTask, and AsyncQueue" {
  let q : @JsRuntime.AsyncQueue[Int32] = @JsRuntime.AsyncQueue::unbounded()
  let bq : @JsRuntime.AsyncQueue[String] = @JsRuntime.AsyncQueue::bounded(2)
  assert_true(bq.try_put("x"))
  assert_true(bq.try_put("y"))
  assert_false(bq.try_put("z"))
  assert_eq(bq.try_get(), Some("x"))
  assert_eq(bq.get(), "y")
  bq.close()

  let deferred : Ref[Bool] = { val: false, }
  @JsRuntime.with_async_scope(async fn(scope) {
    scope.add_defer(fn() { deferred.val = true })
    let t1 = scope.spawn(async fn() {
      @JsRuntime.sleep_ms(1)
      q.put(10)
      21
    })
    scope.spawn_bg(async fn() {
      @JsRuntime.sleep_ms(2)
      q.put(20)
    })
    assert_eq(t1.wait(), 21)
    assert_true(t1.try_wait() is Some(21))
    let first = q.get()
    let second = q.get()
    assert_eq(first + second, 30)
  })
  assert_true(deferred.val)
}

///|
async test "MainLoopWaker coalesces wakes, re-arms, and respects close" {
  let count : Ref[Int32] = { val: 0, }
  let waker = @JsRuntime.MainLoopWaker::new(fn() { count.val += 1 })
  assert_true(waker.is_active())
  let sub = waker.to_subscription()
  assert_true(sub.is_active())

  // 50 synchronous wake() calls coalesce into 1 microtask invocation
  for _ in 0..<50 {
    waker.wake()
  }
  assert_eq(count.val, 0)
  @JsRuntime.sleep_ms(0)
  assert_eq(count.val, 1)

  // Subsequent wake() fires again
  waker.wake()
  @JsRuntime.sleep_ms(0)
  assert_eq(count.val, 2)

  // close() (via Subscription or directly) suppresses pending and future wakes
  waker.wake()
  sub.cancel()
  assert_false(waker.is_active())
  assert_false(sub.is_active())
  waker.wake()
  @JsRuntime.sleep_ms(0)
  assert_eq(count.val, 2)
}

///|
extern "js" fn test_uint8_array_mutate(
  arr : @JsRuntime.Any,
  idx : Int32,
  val : Int32,
) -> Unit =
  #| (arr, idx, val) => { arr[idx] = val; }

///|
extern "js" fn test_uint8_array_shares_buffer(
  arr : @JsRuntime.Any,
  bytes : Bytes,
) -> Bool =
  #| (arr, bytes) => arr instanceof Uint8Array && arr.buffer === bytes.buffer

///|
extern "js" fn test_uint8_array_byte_offset(arr : @JsRuntime.Any) -> Int32 =
  #| (arr) => arr.byteOffset | 0

///|
extern "js" fn test_uint8_array_byte_length(arr : @JsRuntime.Any) -> Int32 =
  #| (arr) => arr.byteLength | 0

///|
test "bytes_view_to_uint8_array copies slice cleanly and isolates mutations" {
  let src = b"\x01\x02\x03\x04\x05\x06"
  let view = src[2:5]
  let copied = @JsRuntime.bytes_view_to_uint8_array(view)
  assert_eq(test_uint8_array_byte_length(copied), 3)
  assert_eq(test_uint8_array_byte_offset(copied), 0)
  assert_false(test_uint8_array_shares_buffer(copied, src))
  assert_eq(@JsRuntime.bytes_from_uint8_array(copied), b"\x03\x04\x05")

  // Mutating the returned Uint8Array must not affect `src`
  test_uint8_array_mutate(copied, 0, 99)
  assert_eq(src[2], b'\x03')

  // Empty slice with non-zero offset
  let empty_view = src[3:3]
  let empty_copied = @JsRuntime.bytes_view_to_uint8_array(empty_view)
  assert_eq(test_uint8_array_byte_length(empty_copied), 0)
  assert_eq(@JsRuntime.bytes_from_uint8_array(empty_copied), b"")
}

///|
test "bytes_view_as_readonly_uint8_array creates O(1) view over slice" {
  let src = b"\x0a\x0b\x0c\x0d\x0e\x0f"
  let view = src[2:5]
  let ro = @JsRuntime.bytes_view_as_readonly_uint8_array(view)
  assert_true(test_uint8_array_shares_buffer(ro, src))
  assert_eq(test_uint8_array_byte_offset(ro), 2)
  assert_eq(test_uint8_array_byte_length(ro), 3)
  assert_eq(@JsRuntime.bytes_from_uint8_array(ro), b"\x0c\x0d\x0e")

  // Empty slice with non-zero offset
  let empty_view = src[4:4]
  let ro_empty = @JsRuntime.bytes_view_as_readonly_uint8_array(empty_view)
  assert_true(test_uint8_array_shares_buffer(ro_empty, src))
  assert_eq(test_uint8_array_byte_offset(ro_empty), 4)
  assert_eq(test_uint8_array_byte_length(ro_empty), 0)
}

///|
test "concat_bytes concatenates empty, single, and multi-chunk arrays" {
  assert_eq(@JsRuntime.concat_bytes([]), b"")
  assert_eq(@JsRuntime.concat_bytes([b"", b""]), b"")
  assert_eq(@JsRuntime.concat_bytes([b"\x01\x02"]), b"\x01\x02")
  assert_eq(
    @JsRuntime.concat_bytes([b"\x01\x02", b"", b"\x03\x04\x05", b"\x06"]),
    b"\x01\x02\x03\x04\x05\x06",
  )
}

///|
test "tap and Any::tap support fluent side-effect chains and error propagation" {
  let obj = @JsRuntime.new_object().tap(fn(o) {
    o.set_prop("x", @JsRuntime.any(10))
    o.set_prop("y", @JsRuntime.any(32))
  })
  let sum : Int32 = (obj.get_prop("x").cast() : Int32) +
    (obj.get_prop("y").cast() : Int32)
  assert_eq(sum, 42)

  let arr = [1, 2]
    |> @JsRuntime.tap(fn(xs) { xs.push(3) })
    |> @JsRuntime.tap(fn(xs) { xs.push(4) })
  assert_eq(arr, [1, 2, 3, 4])

  let raised = try {
    ignore(
      @JsRuntime.tap(obj, fn(o) raise {
        ignore(o.call_method("nonExistentMethod", []))
      }),
    )
    false
  } catch {
    @JsRuntime.JsError::Thrown(..) => true
    _ => false
  }
  assert_true(raised)
}

///|
test "object_keys_fixed, object_values_fixed, and slice-backed bytes conversions" {
  let empty_obj = @JsRuntime.new_object()
  assert_eq(@JsRuntime.object_keys_fixed(empty_obj).length(), 0)
  assert_eq(@JsRuntime.object_values_fixed(empty_obj).length(), 0)

  let obj = @JsRuntime.from_entries([
    ("alpha", @JsRuntime.any(1)),
    ("beta", @JsRuntime.any(2)),
  ])
  let keys = @JsRuntime.object_keys_fixed(obj)
  let vals = @JsRuntime.object_values_fixed(obj)
  assert_eq(keys, ["alpha", "beta"])
  assert_eq(vals.length(), 2)
  assert_eq((vals[0].cast() : Int32), 1)
  assert_eq((vals[1].cast() : Int32), 2)

  // Empty and non-empty ArrayBuffer / Uint8Array / FixedArray roundtrips with mutation isolation
  let empty_ab = @JsRuntime.bytes_to_array_buffer(b"")
  assert_eq(@JsRuntime.bytes_from_array_buffer(empty_ab), b"")
  assert_eq(@JsRuntime.bytes_to_fixed_array(b"").length(), 0)

  let orig = b"\x10\x20\x30\x40\x50"
  let ab = @JsRuntime.bytes_to_array_buffer(orig)
  let copied = @JsRuntime.bytes_from_array_buffer(ab)
  assert_eq(copied, orig)
  let fa = @JsRuntime.bytes_to_fixed_array(copied)
  fa[0] = b'\xff'
  assert_eq(copied[0], b'\x10')
  assert_eq(@JsRuntime.bytes_from_fixed_array(fa), b"\xff\x20\x30\x40\x50")
}

///|
async test "ESM import_module, builtin_module, and runtime detection" {
  let m = @JsRuntime.import_module("data:text/javascript,export const x = 42")
  let x : Int32 = m.get("x").cast()
  assert_eq(x, 42)
  assert_true(@JsRuntime.builtin_module("node:path") is Some(_))
  assert_true(@JsRuntime.builtin_module("node:__does_not_exist__") is None)
  let resolved_readme = @JsRuntime.resolve_module("./README.md")
  assert_true(resolved_readme.has_prefix("file://"))
  assert_true(resolved_readme.has_suffix("/README.md"))
  let resolved_from_file = @JsRuntime.resolve_module(
    "./bytes.mbt",
    parent="JsRuntime/esm.mbt",
  )
  assert_true(resolved_from_file.has_suffix("/JsRuntime/bytes.mbt"))
  let resolved_from_dir = @JsRuntime.resolve_module(
    "./bytes.mbt",
    parent="JsRuntime",
  )
  assert_eq(resolved_from_dir, resolved_from_file)
  let resolved_from_url = @JsRuntime.resolve_module(
    "./bytes.mbt",
    parent=resolved_from_file,
  )
  assert_eq(resolved_from_url, resolved_from_file)
  assert_eq(@JsRuntime.resolve_module("node:fs"), "node:fs")
  let name = @JsRuntime.runtime_name()
  assert_true(
    name == "node" ||
    name == "bun" ||
    name == "deno" ||
    name == "browser" ||
    name == "js",
  )
  if @JsRuntime.is_bun() {
    assert_eq(name, "bun")
  }
}

///|
extern "js" fn test_timer_overflow_harness(
  run_set_timeout : (Int32) -> Int32,
  run_clear_timeout : (Int32) -> Unit,
  run_set_interval : (Int32) -> Int32,
  run_clear_interval : (Int32) -> Unit,
) -> Bool =
  #| (runSetTimeout, runClearTimeout, runSetInterval, runClearInterval) => {
  #|   const origST = globalThis.setTimeout;
  #|   const origCT = globalThis.clearTimeout;
  #|   const origSI = globalThis.setInterval;
  #|   const origCI = globalThis.clearInterval;
  #|   const savedMap = globalThis.__mbt_timers;
  #|   const savedNext = globalThis.__mbt_next_timer;
  #|   try {
  #|     delete globalThis.__mbt_timers;
  #|     delete globalThis.__mbt_next_timer;
  #|     // 1. Fast path (valid positive int32): should NOT allocate __mbt_timers
  #|     let fastCb = null;
  #|     let cleared = [];
  #|     globalThis.setTimeout = (fn) => { fastCb = fn; return 42; };
  #|     globalThis.clearTimeout = (id) => { cleared.push(id); };
  #|     const fastId = runSetTimeout(10);
  #|     if (fastId !== 42) return false;
  #|     if (globalThis.__mbt_timers !== undefined) return false;
  #|     runClearTimeout(fastId);
  #|     if (cleared.length !== 1 || cleared[0] !== 42) return false;
  #|
  #|     // 2. Overflow path (> 0x7fffffff) for setTimeout + clearTimeout
  #|     cleared = [];
  #|     let nextBig = 0x80000001;
  #|     let scheduled = new Map();
  #|     globalThis.setTimeout = (fn) => {
  #|       const h = nextBig++;
  #|       scheduled.set(h, fn);
  #|       return h;
  #|     };
  #|     globalThis.clearTimeout = (h) => {
  #|       cleared.push(h);
  #|       scheduled.delete(h);
  #|     };
  #|     const bigId = runSetTimeout(10);
  #|     if (!(bigId < 0)) return false;
  #|     if (!globalThis.__mbt_timers || !globalThis.__mbt_timers.has(bigId)) return false;
  #|     const activeHandle = globalThis.__mbt_timers.get(bigId);
  #|     if (!(activeHandle > 0x7fffffff)) return false;
  #|     runClearTimeout(bigId);
  #|     if (globalThis.__mbt_timers.has(bigId)) return false;
  #|     if (cleared[cleared.length - 1] !== activeHandle) return false;
  #|
  #|     // 3. Overflow path firing naturally cleans up __mbt_timers
  #|     const bigId2 = runSetTimeout(10);
  #|     const activeHandle2 = globalThis.__mbt_timers.get(bigId2);
  #|     const cb2 = scheduled.get(activeHandle2);
  #|     cb2();
  #|     if (globalThis.__mbt_timers.has(bigId2)) return false;
  #|
  #|     // 4. Overflow path (> 0x7fffffff) for setInterval + clearInterval
  #|     let clearedInterval = null;
  #|     globalThis.setInterval = () => 0x80000055;
  #|     globalThis.clearInterval = (h) => { clearedInterval = h; };
  #|     const bigIntId = runSetInterval(10);
  #|     if (!(bigIntId < 0)) return false;
  #|     runClearInterval(bigIntId);
  #|     if (clearedInterval !== 0x80000055) return false;
  #|     if (globalThis.__mbt_timers.has(bigIntId)) return false;
  #|     return true;
  #|   } finally {
  #|     globalThis.setTimeout = origST;
  #|     globalThis.clearTimeout = origCT;
  #|     globalThis.setInterval = origSI;
  #|     globalThis.clearInterval = origCI;
  #|     if (savedMap === undefined) delete globalThis.__mbt_timers;
  #|     else globalThis.__mbt_timers = savedMap;
  #|     if (savedNext === undefined) delete globalThis.__mbt_next_timer;
  #|     else globalThis.__mbt_next_timer = savedNext;
  #|   }
  #| }

///|
test "timer IDs > 0x7fffffff map to negative handles and clear cleanly without leaking" {
  let fired : Ref[Int32] = { val: 0, }
  let ok = test_timer_overflow_harness(
    fn(ms) { @JsRuntime.set_timeout(fn() { fired.val += 1 }, ms) },
    @JsRuntime.clear_timeout,
    fn(ms) { @JsRuntime.set_interval(fn() { () }, ms) },
    @JsRuntime.clear_interval,
  )
  assert_true(ok)
  assert_eq(fired.val, 1)
}

///|
extern "js" fn test_node_listener_cleanup_mock() -> @JsRuntime.Any =
  #| () => {
  #|   const listeners = { error: [], listening: [] };
  #|   return {
  #|     _listeners: listeners,
  #|     once(ev, fn) { (listeners[ev] || (listeners[ev] = [])).push(fn); },
  #|     removeListener(ev, fn) {
  #|       const arr = listeners[ev];
  #|       if (arr) listeners[ev] = arr.filter((x) => x !== fn);
  #|     },
  #|     listen(_port, cb) {
  #|       listeners.listening.push(cb);
  #|       queueMicrotask(() => {
  #|         const errs = listeners.error.splice(0);
  #|         for (const f of errs) f(new Error("EADDRINUSE"));
  #|       });
  #|     },
  #|     bind(_port, cb) {
  #|       listeners.listening.push(cb);
  #|       queueMicrotask(() => {
  #|         const errs = listeners.error.splice(0);
  #|         for (const f of errs) f(new Error("EADDRINUSE"));
  #|       });
  #|     },
  #|     listeningCount() { return listeners.listening.length; },
  #|     errorCount() { return listeners.error.length; },
  #|   };
  #| }

///|
async test "nodehttp_server_listen_port and nodedgram_bind_port remove listening listener on error" {
  let mock_http = test_node_listener_cleanup_mock()
  let http_failed = try {
    ignore(
      @JsRuntime.nodehttp_server_listen_port_async(
        mock_http,
        0,
        @JsRuntime.undefined(),
      ),
    )
    false
  } catch {
    _ => true
  }
  assert_true(http_failed)
  assert_eq(@JsRuntime.to_int32(mock_http.call("listeningCount", [])), 0)
  assert_eq(@JsRuntime.to_int32(mock_http.call("errorCount", [])), 0)

  let mock_udp = test_node_listener_cleanup_mock()
  let udp_failed = try {
    ignore(
      @JsRuntime.nodedgram_bind_port_async(mock_udp, 0, @JsRuntime.undefined()),
    )
    false
  } catch {
    _ => true
  }
  assert_true(udp_failed)
  assert_eq(@JsRuntime.to_int32(mock_udp.call("listeningCount", [])), 0)
  assert_eq(@JsRuntime.to_int32(mock_udp.call("errorCount", [])), 0)
}

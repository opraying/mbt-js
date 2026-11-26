///|
extern "js" fn wb_missing_global() -> Any =
  #| () => __mbt_js_no_such_global__

///|
extern "js" fn wb_timeout_promise(ms : Int32) -> Promise[Any] =
  #| (ms) => new Promise((_, reject) => {
  #|   const s = AbortSignal.timeout(ms);
  #|   s.addEventListener("abort", () => reject(s.reason));
  #| })

///|
extern "js" fn wb_abortable(sig : Any, flag : Any) -> Promise[Any] =
  #| (sig, flag) => new Promise((_, reject) => {
  #|   sig.addEventListener("abort", () => { flag.aborted = true; reject(sig.reason); });
  #| })

///|
test "sync TypeError keeps name, message and value" {
  let e = try {
    ignore(try_sync(fn() { js_new(global_this()["URL"], [any("not a url")]) }))
    panic()
  } catch {
    e => e
  }
  assert_eq(e.name(), "TypeError")
  assert_eq(e.domain(), "TypeError")
  assert_eq(e.code(), 0)
  assert_true(e.to_string().has_prefix("TypeError: "))
  assert_true(js_instanceof(e.value(), global_this()["TypeError"]))
  assert_false(e.is_cancelled() || e.is_timeout() || e.is_unavailable())
}

///|
test "JsError::new builds DOMException values with codes" {
  let abort = JsError::new("AbortError", "stop")
  assert_true(abort.is_cancelled())
  assert_eq(abort.code(), 20)
  assert_eq(abort.to_string(), "AbortError: stop")
  let ns = JsError::new("NotSupportedError", "no")
  assert_true(ns.is_unavailable())
  assert_eq(ns.code(), 9)
  let to = JsError::new("TimeoutError", "late")
  assert_true(to.is_timeout())
  assert_eq(to.code(), 23)
  let te = JsError::new("TypeError", "bad")
  assert_true(js_instanceof(te.value(), global_this()["TypeError"]))
}

///|
test "missing global is unavailable" {
  let e = try {
    ignore(try_sync(fn() { wb_missing_global() }))
    panic()
  } catch {
    e => e
  }
  assert_eq(e.name(), "ReferenceError")
  assert_true(e.is_unavailable())
}

///|
async test "AbortSignal.timeout rejection is_timeout" {
  let e = try {
    ignore(wb_timeout_promise(1).wait())
    panic()
  } catch {
    e => e
  }
  assert_true(e.is_timeout())
  assert_eq(e.code(), 23)
}

///|
async test "rejection keeps the rejected value" {
  let e = try {
    ignore(Promise::reject(JsError::new("AbortError", "x").value()).wait())
    panic()
  } catch {
    e => e
  }
  assert_true(e.is_cancelled())
  assert_eq(e.message(), "x")
}

///|
async test "with_timeout_ms cancels the host operation" {
  let flag = new_object()
  let r = with_timeout_ms(20, async fn() {
    run_js_promise(fn(sig) { wb_abortable(sig, flag) })
  })
  assert_true(r is None)
  sleep_ms(1)
  let aborted : Bool = flag.get("aborted").cast()
  assert_true(aborted)
}

///|
async test "with_timeout raises TimeoutError" {
  let flag = new_object()
  let e = try {
    ignore(
      with_timeout(20, async fn() {
        run_js_promise(fn(sig) { wb_abortable(sig, flag) })
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_true(e.is_timeout())
  assert_eq(e.domain(), "TimeoutError")
}

///|
async test "with_timeout passes results and errors through" {
  let v = with_timeout(1000, async fn() {
    yield_now()
    7
  })
  assert_eq(v, 7)
  let e = with_timeout(1000, async fn() -> Int32 {
    yield_now()
    raise JsError::new("DataError", "boom")
  }) catch {
    e => {
      assert_eq(e.name(), "DataError")
      0
    }
  }
  assert_eq(e, 0)
}

///|
async test "all_async any_async sleep_ms yield_now" {
  let xs = all_async([
    async fn() {
      sleep_ms(5)
      1
    },
    async fn() {
      yield_now()
      2
    },
  ])
  assert_eq(xs, [1, 2])
  let first = any_async([
    async fn() {
      sleep_ms(50)
      1
    },
    async fn() {
      yield_now()
      2
    },
  ])
  assert_eq(first, 2)
}

///|
async test "run_async starts a root task" {
  let hit : Ref[Int32] = { val: 0, }
  run_async(async fn() {
    sleep_ms(1)
    hit.val += 1
  })
  sleep_ms(20)
  assert_eq(hit.val, 1)
}

///|
async test "Subscription on_timeout once and cancel" {
  let n : Ref[Int32] = { val: 0, }
  let once = on_timeout(1, fn() { n.val += 1 }, once=true)
  sleep_ms(20)
  assert_eq(n.val, 1)
  assert_false(once.is_active())
  let every = on_timeout(1, fn() { n.val += 1 })
  assert_true(every.is_active())
  sleep_ms(20)
  every.cancel()
  every.cancel()
  assert_false(every.is_active())
  let after = n.val
  sleep_ms(20)
  assert_eq(n.val, after)
}

///|
test "Subscription::new cancel is idempotent" {
  let n : Ref[Int32] = { val: 0, }
  let s = Subscription::new(fn() { n.val += 1 })
  assert_true(s.is_active())
  s.cancel()
  s.cancel()
  assert_eq(n.val, 1)
  assert_false(s.is_active())
}

///|
async test "sleep_ms cancellation does not panic" {
  let r = with_timeout_ms(15, async fn() {
    sleep_ms(5000)
    42
  })
  assert_true(r is None)
  let e = try {
    ignore(
      with_timeout(15, async fn() {
        sleep_ms(5000)
        42
      }),
    )
    panic()
  } catch {
    err => err
  }
  assert_true(e.is_timeout())
}

///|
extern "js" fn wb_throw_val(v : Any) -> Unit =
  #| (v) => { throw v; }

///|
extern "js" fn wb_make_plain_err_obj() -> Any =
  #| () => ({ code: "ERR_TEST", detail: 42 })

///|
extern "js" fn wb_make_circular_obj() -> Any =
  #| () => { const o = { a: 1 }; o.self = o; return o; }

///|
extern "js" fn wb_make_null_proto_circular() -> Any =
  #| () => { const o = Object.create(null); o.self = o; return o; }

///|
test "ffi_error_message formats plain objects with JSON.stringify and guards circular refs" {
  let e1 = try {
    ignore(
      try_sync(fn() {
        wb_throw_val(wb_make_plain_err_obj())
        any(0)
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_eq(e1.name(), "Error")
  assert_eq(e1.message(), "{\"code\":\"ERR_TEST\",\"detail\":42}")

  let e2 = try {
    ignore(
      try_sync(fn() {
        wb_throw_val(wb_make_circular_obj())
        any(0)
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_eq(e2.message(), "[object Object]")

  let e3 = try {
    ignore(
      try_sync(fn() {
        wb_throw_val(wb_make_null_proto_circular())
        any(0)
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_eq(e3.message(), "[object Object]")
}

///|
test "try_sync handles falsy/undefined returns and primitive throws" {
  assert_true(is_undefined(try_sync(fn() { undefined() })))
  assert_true(is_null(try_sync(fn() { null() })))
  assert_eq((try_sync(fn() { any(false) }).cast() : Bool), false)
  assert_eq((try_sync(fn() { any(0) }).cast() : Int32), 0)

  let caught_undef = try {
    ignore(
      try_sync(fn() {
        wb_throw_val(undefined())
        any(0)
      }),
    )
    ""
  } catch {
    e => e.message()
  }
  assert_eq(caught_undef, "undefined")

  let caught_zero = try {
    ignore(
      try_sync(fn() {
        wb_throw_val(any(0))
        any(0)
      }),
    )
    ""
  } catch {
    e => e.message()
  }
  assert_eq(caught_zero, "0")
}

///|
test "try_sync nested re-entrancy isolates inner and outer error state" {
  // 1. Outer succeeds when inner fails and is caught inside outer
  let r1 = try_sync(fn() {
    let inner_msg = try {
      ignore(
        try_sync(fn() {
          throw_error("inner-boom")
          any(0)
        }),
      )
      "no"
    } catch {
      e => e.message()
    }
    any("outer-ok:" + inner_msg)
  })
  assert_eq((r1.cast() : String), "outer-ok:inner-boom")

  // 2. Inner succeeds, then outer throws
  let inner_seen : Ref[Int32] = { val: 0, }
  let e2 = try {
    ignore(
      try_sync(fn() {
        inner_seen.val = (try_sync(fn() { any(7) }).cast() : Int32) catch {
          _ => -1
        }
        throw_error("outer-boom")
        any(0)
      }),
    )
    ""
  } catch {
    e => e.message()
  }
  assert_eq(inner_seen.val, 7)
  assert_eq(e2, "outer-boom")

  // 3. Inner fails and is caught, then outer also throws -> outer sees its own error
  let inner_seen3 : Ref[String] = { val: "", }
  let e3 = try {
    ignore(
      try_sync(fn() {
        inner_seen3.val = try {
          ignore(
            try_sync(fn() {
              throw_error("inner-first")
              any(0)
            }),
          )
          ""
        } catch {
          e => e.message()
        }
        throw_error("outer-second")
        any(0)
      }),
    )
    ""
  } catch {
    e => e.message()
  }
  assert_eq(inner_seen3.val, "inner-first")
  assert_eq(e3, "outer-second")

  // 4. Subsequent try_sync still succeeds cleanly after nested throws
  let r4 : Int32 = try_sync(fn() {
    let a = (try_sync(fn() { any(20) }).cast() : Int32) catch { _ => 0 }
    let b = try {
      ignore(
        try_sync(fn() {
          wb_throw_val(any("fail"))
          any(0)
        }),
      )
      0
    } catch {
      _ => 22
    }
    any(a + b)
  }).cast()
  assert_eq(r4, 42)
}

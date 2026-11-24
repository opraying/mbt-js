///|
extern "js" fn test_throw_plain_object() -> Unit =
  #| () => { throw { code: "ENOENT", errno: -2 }; }

///|
extern "js" fn test_throw_circular_object() -> Unit =
  #| () => { const o = { tag: "cyc" }; o.self = o; throw o; }

///|
extern "js" fn test_throw_null_proto_object() -> Unit =
  #| () => { const o = Object.create(null); o.kind = "null-proto"; throw o; }

///|
extern "js" fn test_object_prototype_polluted() -> Bool =
  #| () => ({}).polluted !== undefined

///|
extern "js" fn test_has_own_proto_value(obj : @JsRuntime.Any) -> String =
  #| (obj) => {
  #|   if (!Object.prototype.hasOwnProperty.call(obj, "__proto__")) return "";
  #|   const desc = Object.getOwnPropertyDescriptor(obj, "__proto__");
  #|   return desc && typeof desc.value === "string" ? desc.value : "";
  #| }

///|
test "re-entrant try_sync preserves inner and outer error isolation" {
  // 1. Inner catches while outer succeeds
  let inner_seen : Ref[String] = { val: "" }
  let outer_ok : String = @JsRuntime.try_sync(fn() {
    let inner_res : Result[@JsRuntime.Any, @JsRuntime.JsError] = try {
      Ok(
        @JsRuntime.try_sync(fn() {
          @JsRuntime.throw_error("inner-boom")
          @JsRuntime.undefined()
        }),
      )
    } catch {
      e => Err(e)
    }
    match inner_res {
      Err(e) => {
        inner_seen.val = e.message()
        @JsRuntime.any("outer-recovered")
      }
      Ok(_) => @JsRuntime.any("unexpected-ok")
    }
  }).cast()
  assert_eq(inner_seen.val, "inner-boom")
  assert_eq(outer_ok, "outer-recovered")

  // 2. Inner succeeds while outer throws afterwards
  let inner_ok : Ref[Int] = { val: 0 }
  let outer_err = try {
    ignore(
      @JsRuntime.try_sync(fn() {
        let inner_v : Int = (try {
          @JsRuntime.try_sync(fn() { @JsRuntime.any(42) })
        } catch {
          _ => @JsRuntime.any(-1)
        }).cast()
        inner_ok.val = inner_v
        @JsRuntime.throw_error("outer-after-inner")
        @JsRuntime.undefined()
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_eq(inner_ok.val, 42)
  assert_eq(outer_err.message(), "outer-after-inner")

  // 3. Both inner and outer catch distinct errors without clobbering
  let inner_caught : Ref[String] = { val: "" }
  let both_err = try {
    ignore(
      @JsRuntime.try_sync(fn() {
        inner_caught.val = try {
          ignore(
            @JsRuntime.try_sync(fn() {
              @JsRuntime.throw_error("first")
              @JsRuntime.undefined()
            }),
          )
          ""
        } catch {
          e => e.message()
        }
        @JsRuntime.throw_error("second")
        @JsRuntime.undefined()
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_eq(inner_caught.val, "first")
  assert_eq(both_err.message(), "second")
}

///|
test "try_sync formats plain, circular, and null-proto thrown objects safely" {
  let e1 = try {
    ignore(
      @JsRuntime.try_sync(fn() {
        test_throw_plain_object()
        @JsRuntime.undefined()
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_true(e1.message().contains("\"code\":\"ENOENT\""))
  assert_false(e1.message().contains("[object Object]"))

  let e2 = try {
    ignore(
      @JsRuntime.try_sync(fn() {
        test_throw_circular_object()
        @JsRuntime.undefined()
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_true(e2.message().length() > 0)

  let e3 = try {
    ignore(
      @JsRuntime.try_sync(fn() {
        test_throw_null_proto_object()
        @JsRuntime.undefined()
      }),
    )
    panic()
  } catch {
    e => e
  }
  assert_true(e3.message().contains("null-proto"))
}

///|
test "from_entries with __proto__ key does not pollute Object.prototype" {
  assert_false(test_object_prototype_polluted())
  let malicious = @JsRuntime.from_entries([
    ("__proto__", @JsRuntime.from_entries([("polluted", @JsRuntime.any(true))])),
    ("safe", @JsRuntime.any(1)),
  ])
  assert_false(test_object_prototype_polluted())
  assert_eq((malicious.get_prop("safe").cast() : Int), 1)
  let own_proto = @JsRuntime.from_entries([("__proto__", @JsRuntime.any("own-val"))])
  assert_eq(test_has_own_proto_value(own_proto), "own-val")
  assert_false(test_object_prototype_polluted())
}

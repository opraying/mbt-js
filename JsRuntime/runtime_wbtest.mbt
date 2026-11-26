///|
test "any and cast - Int" {
  let n : Int32 = 42
  let js_val = any(n)
  let back : Int32 = js_val.cast()
  assert_eq(back, 42)
}

///|
test "any and cast - String" {
  let s = any("hello")
  let back : String = s.cast()
  assert_eq(back, "hello")
}

///|
test "any and cast - Bool" {
  let js_val = any(true)
  let back : Bool = js_val.cast()
  assert_eq(back, true)
}

///|
test "get and set property" {
  let obj = new_object()
  obj.set("name", any("moonbit"))
  let name : String = obj.get("name").cast()
  assert_eq(name, "moonbit")
}

///|
test "index alias" {
  let obj = new_object()
  obj["k"] = any(1)
  let n : Int32 = obj["k"].cast()
  assert_eq(n, 1)
}

///|
test "json roundtrip" {
  let obj = from_entries([("n", any(1)), ("s", any("x"))])
  let text = json_stringify(obj)
  let back = json_parse(text)
  let n : Int32 = back.get("n").cast()
  assert_eq(n, 1)
}

///|
test "object_keys" {
  let obj = from_entries([("a", any(1)), ("b", any(2))])
  let keys = object_keys(obj)
  assert_eq(keys.length(), 2)
}

///|
test "nullish missing property" {
  let obj = new_object()
  let missing : String? = identity_option(obj.get("nope"))
  assert_eq(missing, None)
}

///|
test "nullish present property" {
  let obj = new_object()
  obj.set("k", any("v"))
  let got : String? = identity_option(obj.get("k"))
  assert_eq(got, Some("v"))
}

///|
test "is_null / is_undefined" {
  assert_true(is_null(null()))
  assert_true(is_undefined(undefined()))
  assert_true(is_nullish(null()))
  assert_true(is_nullish(undefined()))
  assert_false(is_nullish(any(0)))
}

///|
test "from_option uses null" {
  let n = from_option((None : Int32?))
  assert_true(is_null(n))
  let s = from_option(Some(3))
  let back : Int32 = s.cast()
  assert_eq(back, 3)
}

///|
test "try_sync ok" {
  let v = try_sync(fn() { any(9) })
  let n : Int32 = v.cast()
  assert_eq(n, 9)
}

///|
test "try_sync catches throw" {
  let msg = try {
    ignore(
      try_sync(fn() {
        throw_error("boom")
        any(0)
      }),
    )
    "missing"
  } catch {
    JsError::Thrown(message~, ..) => message
  }
  inspect(msg.contains("boom"), content="true")
}

///|
test "eq for Any" {
  assert_eq(any(1), any(1))
  assert_not_eq(any(1), any(2))
}

///|
test "atob / btoa" {
  let encoded = btoa("hi")
  assert_eq(atob(encoded), "hi")
}

///|
test "structured_clone" {
  let obj = from_entries([("k", any(7))])
  let copy = structured_clone(obj)
  let n : Int32 = copy.get("k").cast()
  assert_eq(n, 7)
  copy.set("k", any(8))
  let orig : Int32 = obj.get("k").cast()
  assert_eq(orig, 7)
}

///|
test "call method" {
  let obj = new_object()
  let s : String = obj.call("toString", []).cast()
  inspect(s, content="[object Object]")
}

///|
test "json_parse, json_stringify, atob, btoa, structured_clone raise JsError on invalid input" {
  let bad_json = try {
    ignore(json_parse("{bad"))
    ""
  } catch {
    e => e.name()
  }
  assert_eq(bad_json, "SyntaxError")

  let circ = new_object()
  circ.set("self", circ)
  let bad_stringify = try {
    ignore(json_stringify(circ))
    ""
  } catch {
    e => e.name()
  }
  assert_eq(bad_stringify, "TypeError")
  assert_eq(json_stringify(undefined()), "")

  let bad_atob = try {
    ignore(atob("!!!"))
    ""
  } catch {
    e => e.name()
  }
  assert_true(bad_atob != "")

  let bad_btoa = try {
    ignore(btoa("你好"))
    ""
  } catch {
    e => e.name()
  }
  assert_true(bad_btoa != "")

  let bad_clone = try {
    ignore(structured_clone(from_fn0(fn() { () })))
    ""
  } catch {
    e => e.name()
  }
  assert_true(bad_clone != "")
}

///|
test "set_timeout and set_interval return numeric Int IDs even on Node Timeout" {
  let t = set_timeout(fn() { () }, 10000)
  assert_eq(js_typeof(any(t)), "number")
  assert_true(t != 0)
  clear_timeout(t)
  let iv = set_interval(fn() { () }, 10000)
  assert_eq(js_typeof(any(iv)), "number")
  assert_true(iv != 0)
  clear_interval(iv)
}

///|
test "Bytes <-> Uint8Array / ArrayBuffer conversions do not alias Bytes" {
  let orig = b"abc"
  let u8 = bytes_to_uint8_array(orig)
  assert_true(js_instanceof(u8, global_this()["Uint8Array"]))
  // Mutating the JS Uint8Array must not mutate orig
  u8.set("0", any(120))
  assert_eq(orig[0].to_int(), 97)
  let back_u8 = bytes_from_uint8_array(u8)
  assert_eq(back_u8[0].to_int(), 120)
  u8.set("0", any(121))
  assert_eq(back_u8[0].to_int(), 120)

  let ab = bytes_to_array_buffer(orig)
  assert_true(js_instanceof(ab, global_this()["ArrayBuffer"]))
  let back_ab = bytes_from_array_buffer(ab)
  assert_eq(back_ab, orig)

  let bad_u8 = try {
    ignore(bytes_from_uint8_array(any(123)))
    ""
  } catch {
    e => e.name()
  }
  assert_eq(bad_u8, "TypeError")
  let bad_ab = try {
    ignore(bytes_from_array_buffer(any("nope")))
    ""
  } catch {
    e => e.name()
  }
  assert_eq(bad_ab, "TypeError")

  let fa = bytes_to_fixed_array(orig)
  fa[0] = b'z'
  assert_eq(orig[0].to_int(), 97)
  let from_fa = bytes_from_fixed_array(fa)
  assert_eq(from_fa[0].to_int(), 122)
}

///|
extern "js" fn wb_is_strict_bigint_eq(v : Any, expected_str : String) -> Bool =
  #| (v, s) => typeof v === "bigint" && v === BigInt(s)

///|
extern "js" fn wb_is_strict_number_eq(v : Any, expected : Double) -> Bool =
  #| (v, n) => typeof v === "number" && v === n

///|
extern "js" fn wb_nan() -> Any =
  #| () => NaN

///|
extern "js" fn wb_inf() -> Any =
  #| () => Infinity

///|
extern "js" fn wb_proto_polluted_check() -> Bool =
  #| () => Object.prototype.polluted !== undefined

///|
test "from_entries accepts ArrayView slice and guards __proto__" {
  let pairs : Array[(String, Any)] = [
    ("skip", any(0)),
    ("a", any(1)),
    ("__proto__", from_entries([("polluted", any(true))])),
    ("b", any("ok")),
  ]
  let obj = from_entries(pairs[1:])
  assert_false(object_has_own(obj, "skip"))
  assert_true(object_has_own(obj, "a"))
  assert_true(object_has_own(obj, "__proto__"))
  assert_eq((obj.get_prop("a").cast() : Int32), 1)
  assert_eq((obj.get_prop("b").cast() : String), "ok")
  assert_eq(
    (obj.get_prop("__proto__").get_prop("polluted").cast() : Bool),
    true,
  )
  assert_false(wb_proto_polluted_check())

  let obj2 = new_object()
  set_prop_safe(obj2, "__proto__", any(99))
  assert_true(object_has_own(obj2, "__proto__"))
  assert_eq((obj2.get_prop("__proto__").cast() : Int32), 99)

  let obj3 = new_object()
  obj3.set_prop("__proto__", from_entries([("polluted", any(true))]))
  assert_true(object_has_own(obj3, "__proto__"))
  assert_false(wb_proto_polluted_check())
}

///|
test "from_option_undef maps None to undefined for sentinel and boxed options" {
  let b_none : Bool? = None
  let b_some : Bool? = Some(false)
  assert_true(is_undefined(from_option_undef(b_none)))
  assert_eq((from_option_undef(b_some).cast() : Bool), false)

  let d_none : Double? = None
  let d_some : Double? = Some(2.5)
  assert_true(is_undefined(from_option_undef(d_none)))
  assert_eq((from_option_undef(d_some).cast() : Double), 2.5)

  let a_none : Any? = None
  let a_some : Any? = Some(any("v"))
  assert_true(is_undefined(from_option_undef(a_none)))
  assert_eq((from_option_undef(a_some).cast() : String), "v")
}

///|
test "ABI normalizers i64_to_js, u32_to_js, to_int32, to_u32, to_bool, num_to_i64_trunc" {
  assert_true(wb_is_strict_bigint_eq(i64_to_js(0L), "0"))
  assert_true(wb_is_strict_bigint_eq(i64_to_js(-1L), "-1"))
  assert_true(
    wb_is_strict_bigint_eq(
      i64_to_js(9223372036854775807L),
      "9223372036854775807",
    ),
  )
  assert_true(
    wb_is_strict_bigint_eq(
      i64_to_js(-9223372036854775808L),
      "-9223372036854775808",
    ),
  )

  assert_true(wb_is_strict_number_eq(u32_to_js(0U), 0.0))
  assert_true(wb_is_strict_number_eq(u32_to_js(2147483648U), 2147483648.0))
  assert_true(wb_is_strict_number_eq(u32_to_js(4294967295U), 4294967295.0))

  assert_eq(to_int32(any(1.9)), 1)
  assert_eq(to_int32(any(-1.9)), -1)
  assert_eq(to_int32(any(4294967295.0)), -1)
  assert_eq(to_u32(any(4294967295.0)), 4294967295U)
  assert_eq(to_u32(any(-1.0)), 4294967295U)
  assert_eq(to_u32(any(2147483648.0)), 2147483648U)

  assert_false(to_bool(any(0)))
  assert_false(to_bool(any("")))
  assert_false(to_bool(null()))
  assert_false(to_bool(undefined()))
  assert_true(to_bool(any(1)))
  assert_true(to_bool(any("x")))

  assert_eq(num_to_i64_trunc(any(1700000000123.9)), 1700000000123L)
  assert_eq(num_to_i64_trunc(any(-42.9)), -42L)
  assert_eq(num_to_i64_trunc(any(-1.0)), -1L)
  assert_eq(
    num_to_i64_trunc(i64_to_js(-9223372036854775808L)),
    -9223372036854775808L,
  )
  assert_eq(
    num_to_i64_trunc(i64_to_js(9223372036854775807L)),
    9223372036854775807L,
  )
  assert_eq(num_to_i64_trunc(wb_nan()), 0L)
  assert_eq(num_to_i64_trunc(wb_inf()), 0L)
  assert_eq(num_to_i64_trunc(undefined()), 0L)
}

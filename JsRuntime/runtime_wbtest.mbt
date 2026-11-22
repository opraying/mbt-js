///|
test "any and cast - Int" {
  let n : Int = 42
  let js_val = any(n)
  let back : Int = js_val.cast()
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
  let n : Int = obj["k"].cast()
  assert_eq(n, 1)
}

///|
test "json roundtrip" {
  let obj = from_entries([("n", any(1)), ("s", any("x"))])
  let text = json_stringify(obj)
  let back = json_parse(text)
  let n : Int = back.get("n").cast()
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
  let n = from_option((None : Int?))
  assert_true(is_null(n))
  let s = from_option(Some(3))
  let back : Int = s.cast()
  assert_eq(back, 3)
}

///|
test "try_sync ok" {
  let v = try_sync(fn() { any(9) })
  let n : Int = v.cast()
  assert_eq(n, 9)
}

///|
test "try_sync catches throw" {
  let msg = try {
    ignore(try_sync(fn() {
      throw_error("boom")
      any(0)
    }))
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
  let n : Int = copy.get("k").cast()
  assert_eq(n, 7)
  copy.set("k", any(8))
  let orig : Int = obj.get("k").cast()
  assert_eq(orig, 7)
}

///|
test "call method" {
  let obj = new_object()
  let s : String = obj.call("toString", []).cast()
  inspect(s, content="[object Object]")
}


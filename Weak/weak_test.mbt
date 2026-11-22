///|
test "weak map set get has" {
  let m = @Weak.WeakMap::WeakMap()
  let key = @JsRuntime.new_object()
  m.set(key, @JsRuntime.any(1))
  assert_eq(m.has(key), true)
  match m.get(key) {
    Some(v) => {
      let n : Int = v.cast()
      assert_eq(n, 1)
    }
    None => fail("expected weak map value")
  }
  assert_eq(m.delete_(key), true)
  assert_eq(m.has(key), false)
}

///|
test "weak set add has" {
  let s = @Weak.WeakSet::WeakSet()
  let v = @JsRuntime.new_object()
  s.add(v)
  assert_eq(s.has(v), true)
  assert_eq(s.delete_(v), true)
}

///|
test "weak ref deref is the target" {
  let target = @JsRuntime.new_object()
  target.set("k", @JsRuntime.any(1))
  let r = @Weak.WeakRef::WeakRef(target)
  match r.deref() {
    Some(got) => {
      let n : Int = got.get("k").cast()
      assert_eq(n, 1)
    }
    None => fail("expected live weak ref")
  }
}

///|
test "finalization registry constructs" {
  let cb = @JsRuntime.from_fn1(fn(_held : @JsRuntime.Any) { () })
  let reg = @Weak.FinalizationRegistry::FinalizationRegistry(cb)
  let target = @JsRuntime.new_object()
  reg.register(target, @JsRuntime.any("x"))
}

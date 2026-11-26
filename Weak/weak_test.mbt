///|
test "weak map set get has" {
  let m = @Weak.WeakMap::new()
  let key = @JsRuntime.new_object()
  m.set(key, @JsRuntime.any(1))
  assert_eq(m.has(key), true)
  match m.get(key) {
    Some(v) => {
      let n : Int32 = v.cast()
      assert_eq(n, 1)
    }
    None => fail("expected weak map value")
  }
  assert_eq(m.delete_(key), true)
  assert_eq(m.has(key), false)
}

///|
test "weak set add has" {
  let s = @Weak.WeakSet::new()
  let v = @JsRuntime.new_object()
  s.add(v)
  assert_eq(s.has(v), true)
  assert_eq(s.delete_(v), true)
}

///|
test "weak ref deref is the target" {
  let target = @JsRuntime.new_object()
  target.set("k", @JsRuntime.any(1))
  let r : @Weak.WeakRef[@JsRuntime.Any] = @Weak.WeakRef::new(target)
  match r.get() {
    Some(got) => {
      let n : Int32 = got.get("k").cast()
      assert_eq(n, 1)
    }
    None => fail("expected live weak ref")
  }
}

///|
test "finalization registry constructs" {
  let cb = @JsRuntime.from_fn1(fn(_held : @JsRuntime.Any) { () })
  let reg = @Weak.FinalizationRegistry::new(cb)
  let target = @JsRuntime.new_object()
  reg.register(target, @JsRuntime.any("x"))
}

///|
priv struct Point {
  x : Int32
}

///|
test "typed WeakRef[T] round-trips a MoonBit value" {
  let p : Point = { x: 3, }
  let r = @Weak.WeakRef::new(p)
  match r.get() {
    Some(q) => assert_eq(q.x, 3)
    None => fail("expected live weak ref")
  }
  let e = try {
    ignore(@Weak.WeakRef::new(1))
    panic()
  } catch {
    e => e
  }
  assert_eq(e.name(), "TypeError")
}

///|
test "map set get has size and delete" {
  let m = @Collection.Map::new()
  let key = @JsRuntime.any("a")
  m.set(key, @JsRuntime.any(1))
  assert_eq(m.has(key), true)
  assert_eq(m.size(), 1)
  match m.get(key) {
    Some(v) => {
      let n : Int32 = v.cast()
      assert_eq(n, 1)
    }
    None => fail("expected map value")
  }
  assert_eq(m.delete_(key), true)
  assert_eq(m.has(key), false)
  m.set(key, @JsRuntime.any(2))
  m.clear()
  assert_eq(m.size(), 0)
  m.set(key, @JsRuntime.any(3))
  m.for_each(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
}

///|
test "set add has size and delete" {
  let s = @Collection.Set::new()
  let v = @JsRuntime.any("x")
  s.add(v)
  assert_eq(s.has(v), true)
  assert_eq(s.size(), 1)
  assert_eq(s.delete_(v), true)
  assert_eq(s.has(v), false)
  s.add(v)
  s.for_each(@JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
}

///|
test "Map iter2 and Set iter" {
  let m = @Collection.Map::new()
  m.set(@JsRuntime.any("a"), @JsRuntime.any(1))
  m.set(@JsRuntime.any("b"), @JsRuntime.any(2))
  let mut total = 0
  for _k, v in m.iter2() {
    let n : Int32 = v.cast()
    total += n
  }
  assert_eq(total, 3)
  let s = @Collection.Set::new()
  s.add(@JsRuntime.any(5))
  assert_eq(s.iter().count(), 1)
  assert_true(@Collection.Map::cast(m.as_any()) is Some(_))
  assert_true(@Collection.Set::cast(m.as_any()) is None)
}

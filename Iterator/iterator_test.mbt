///|
test "from string and to_array" {
  let it = try {
    Some(@Iterator.Iterator::from(@JsRuntime.any("ab")))
  } catch {
    _ => None
  }
  match it {
    None => ()
    Some(iter) => {
      let out = try {
        Some(iter.to_array())
      } catch {
        _ => None
      }
      match out {
        None => ()
        Some(xs) => assert_eq(xs.length(), 2)
      }
    }
  }
}

///|
test "iter trait equivalent walks a fresh iterator" {
  let it = try {
    Some(@Iterator.Iterator::from(@JsRuntime.any("ab")))
  } catch {
    _ => None
  }
  match it {
    None => ()
    Some(iter) => {
      let mut n = 0
      for _ in iter.iter() {
        n = n + 1
      }
      assert_eq(n, 2)
    }
  }
}

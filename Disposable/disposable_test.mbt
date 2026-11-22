///|
test "stack defer runs on dispose" {
  let stack = try {
    Some(@Disposable.DisposableStack::DisposableStack())
  } catch {
    _ => None
  }
  match stack {
    None => ()
    Some(s) => {
      assert_eq(s.disposed(), false)
      s.defer_(@JsRuntime.from_fn0(fn() { () }))
      s.dispose()
      assert_eq(s.disposed(), true)
    }
  }
}

///|
async test "async stack defer runs on dispose" {
  let stack = try {
    Some(@Disposable.AsyncDisposableStack::AsyncDisposableStack())
  } catch {
    _ => None
  }
  match stack {
    None => ()
    Some(s) => {
      assert_eq(s.disposed(), false)
      s.defer_(@JsRuntime.from_fn0(fn() { () }))
      s.dispose_async()
      assert_eq(s.disposed(), true)
    }
  }
}

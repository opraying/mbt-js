///|
test "AsyncLocalStorage run and get_store" {
  let als = @NodeAsyncHooks.AsyncLocalStorage::AsyncLocalStorage()
  ignore(als.get_store())
  ignore(als.run(@JsRuntime.any(1), @JsRuntime.from_fn0(fn() { 2 })))
}

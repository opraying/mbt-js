///|
test "proxy forwards gets to the target" {
  let target = @JsRuntime.new_object()
  target.set("a", @JsRuntime.any(1))
  let proxy = @Proxy.Proxy::Proxy(target, @JsRuntime.new_object())
  let n : Int = proxy.as_any().get("a").cast()
  assert_eq(n, 1)
}

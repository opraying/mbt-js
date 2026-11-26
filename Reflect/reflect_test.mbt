///|
test "get set has and own_keys" {
  let obj = @JsRuntime.new_object()
  assert_eq(@Reflect.set(obj, "a", @JsRuntime.any(1)), true)
  assert_eq(@Reflect.has(obj, "a"), true)
  let n : Int32 = @Reflect.get(obj, "a").cast()
  assert_eq(n, 1)
  let keys = @Reflect.own_keys(obj)
  inspect(keys.length() >= 1, content="true")
}

///|
test "apply uses a MoonBit argument array" {
  let add1 = @JsRuntime.from_fn1(fn(x : Int32) { x + 1 })
  let n : Int32 = @Reflect.apply(add1, @JsRuntime.undefined(), [
    @JsRuntime.any(2),
  ]).cast()
  assert_eq(n, 3)
}

///|
test "construct deleteProperty getPrototypeOf" {
  ignore(@Reflect.get_prototype_of(@JsRuntime.new_object()))
  ignore(
    @Reflect.delete_property(
      @JsRuntime.from_entries([("a", @JsRuntime.any(1))]),
      "a",
    ),
  )
  let empty : Array[@JsRuntime.Any] = []
  ignore(@Reflect.construct(@JsRuntime.global_this().get("Object"), empty))
  inspect(@Reflect.is_extensible(@JsRuntime.new_object()), content="true")
  ignore(@Reflect.set_prototype_of(@JsRuntime.new_object(), @JsRuntime.null()))
}

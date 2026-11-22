///|
test "apply passes a MoonBit array of arguments" {
  let add1 = @JsRuntime.from_fn1(fn(x : Int) { x + 1 })
  let f : @Function.Function = add1.cast()
  let out : Int = f.apply(@JsRuntime.undefined(), [@JsRuntime.any(41)]).cast()
  assert_eq(out, 42)
  inspect(f.length() >= 1, content="true")
}

///|
test "call with this arg" {
  let id = @JsRuntime.from_fn0(fn() { 7 })
  let f : @Function.Function = id.cast()
  let n : Int = f.call(@JsRuntime.undefined()).cast()
  assert_eq(n, 7)
  ignore(f.bind(@JsRuntime.undefined()))
}

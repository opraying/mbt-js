///|
test "log and clear do not throw" {
  @Console.log(@JsRuntime.any("mbt-js"))
  @Console.clear()
}

///|
test "info does not throw" {
  @Console.info(@JsRuntime.any("mbt-js"))
}

///|
test "debug does not throw" {
  @Console.debug(@JsRuntime.any("mbt-js"))
}

///|
test "assert_ does not throw" {
  @Console.assert_(@JsRuntime.any("mbt-js"), condition=true)
}

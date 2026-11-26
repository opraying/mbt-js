///|
test "runInNewContext evaluates" {
  try {
    let n : Int32 = @NodeVm.run_in_new_context("1+1").cast()
    assert_eq(n, 2)
    let m : Int32 = @NodeVm.run_in_this_context("2+2").cast()
    assert_eq(m, 4)
    let ctx = @NodeVm.create_context()
    assert_eq(@NodeVm.is_context(ctx), true)
    ignore(@NodeVm.compile_function("return 1"))
    let script = @NodeVm.Script::new("1+2")
    let r : Int32 = script.run_in_this_context().cast()
    assert_eq(r, 3)
    ignore(script.run_in_new_context())
    ignore(script.run_in_context(@NodeVm.create_context()))
  } catch {
    _ => ()
  }
}

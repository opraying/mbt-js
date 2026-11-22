///|
test "create_interface close" {
  let input = @NodeFs.create_read_stream("moon.mod")
  let opts = @JsRuntime.new_object()
  opts.set("input", input.as_any())
  let rl = @NodeReadline.create_interface(opts)
  ignore(rl.pause())
  rl.close()
  ignore(input.destroy())
}

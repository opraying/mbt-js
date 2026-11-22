///|
test "CompileError constructs" {
  let err = @WebAssembly.CompileError::new(message="boom")
  ignore(err.as_any())
}

///|
test "Tag skipped when missing" {
  let wasm = @JsRuntime.global_this().get("WebAssembly")
  if @JsRuntime.is_undefined(wasm) || @JsRuntime.is_undefined(wasm.get("Tag")) {
    ()
  } else {
    let tag = @WebAssembly.Tag::new(parameters=["i32"])
    ignore(tag.as_any())
    let ex = @WebAssembly.Exception::new(tag, [@JsRuntime.any(0)])
    ignore(ex.as_any())
  }
}

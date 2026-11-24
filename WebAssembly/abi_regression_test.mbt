///|
async test "WebAssembly instantiate returns WebAssemblyInstantiatedSource" {
  let empty_wasm = b"\x00asm\x01\x00\x00\x00"
  let builtins : Array[String] = []
  let src : @WebAssembly.WebAssemblyInstantiatedSource = @WebAssembly.instantiate(
    empty_wasm,
    builtins=builtins[:],
  )
  assert_true(
    @JsRuntime.js_instanceof(
      src.instance().as_any(),
      @JsRuntime.global_this().get("WebAssembly").get("Instance"),
    ),
  )
  assert_true(
    @JsRuntime.js_instanceof(
      src.module_().as_any(),
      @JsRuntime.global_this().get("WebAssembly").get("Module"),
    ),
  )
}

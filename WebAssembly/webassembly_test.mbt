///|
fn empty_wasm_module() -> Bytes {
  b"\x00asm\x01\x00\x00\x00"
}

///|
test "validate rejects garbage bytes" {
  assert_eq(@WebAssembly.validate(b"not wasm"), false)
}

///|
test "validate accepts empty wasm module" {
  assert_eq(@WebAssembly.validate(empty_wasm_module()), true)
}

///|
test "Module constructor compiles empty wasm" {
  let wasm_mod = @WebAssembly.Module::Module(empty_wasm_module())
  assert_eq(
    @JsRuntime.js_instanceof(
      wasm_mod.as_any(),
      @JsRuntime.global_this().get("WebAssembly").get("Module"),
    ),
    true,
  )
  ignore(@WebAssembly.Module::exports(wasm_mod))
  ignore(@WebAssembly.Module::imports(wasm_mod))
}

///|
async test "compile empty module" {
  let wasm_mod = @WebAssembly.compile(empty_wasm_module())
  assert_eq(
    @JsRuntime.js_instanceof(
      wasm_mod.as_any(),
      @JsRuntime.global_this().get("WebAssembly").get("Module"),
    ),
    true,
  )
}

///|
test "Memory initial page is 64KiB" {
  let mem = @WebAssembly.Memory::Memory(initial=1)
  assert_eq(mem.buffer().byte_length(), 65536)
  assert_eq(
    @JsRuntime.js_instanceof(
      mem.as_any(),
      @JsRuntime.global_this().get("WebAssembly").get("Memory"),
    ),
    true,
  )
}

///|
test "Table and Global construct with dictionary fields" {
  let table = @WebAssembly.Table::Table(element="anyfunc", initial=1)
  assert_eq(table.length(), 1)
  let global_ = @WebAssembly.Global::Global(value="i32", v=@JsRuntime.any(1))
  ignore(global_.value_of())
}

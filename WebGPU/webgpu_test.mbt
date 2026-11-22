///|
extern "js" fn install_fake_webgpu() -> Unit =
  #| () => {
  #|   globalThis.__orig_GPUDevice = globalThis.GPUDevice;
  #|   globalThis.__orig_GPUBuffer = globalThis.GPUBuffer;
  #|   globalThis.GPUDevice = class GPUDevice {};
  #|   globalThis.GPUBuffer = class GPUBuffer {
  #|     constructor() { this._ab = new ArrayBuffer(8); }
  #|     getMappedRange() { return this._ab; }
  #|     unmap() {}
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_webgpu() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_GPUDevice === undefined) delete globalThis.GPUDevice; else globalThis.GPUDevice = globalThis.__orig_GPUDevice;
  #|   if (globalThis.__orig_GPUBuffer === undefined) delete globalThis.GPUBuffer; else globalThis.GPUBuffer = globalThis.__orig_GPUBuffer;
  #|   delete globalThis.__orig_GPUDevice;
  #|   delete globalThis.__orig_GPUBuffer;
  #| }

///|
test "WebGPU is_available guard and GPUBuffer::get_mapped_range FixedArray[Byte]" {
  if !@WebGPU.is_available() {
    let e = try {
      ignore(@WebGPU.gpu_buffer_usage_vertex())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
  }
  install_fake_webgpu()
  assert_true(@WebGPU.is_available())
  let buf : @WebGPU.GPUBuffer = @JsRuntime.from_any(
    @JsRuntime.js_new(@JsRuntime.global_this()["GPUBuffer"], []),
  )
  let mapped : FixedArray[Byte] = buf.get_mapped_range()
  assert_eq(mapped.length(), 8)
  mapped[0] = b'\x7f'
  assert_eq(buf.get_mapped_range()[0], b'\x7f')
  buf.unmap()
  uninstall_fake_webgpu()
}

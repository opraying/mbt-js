///|
extern "js" fn install_fake_webgpu() -> Unit =
  #| () => {
  #|   const keys = [
  #|     "GPU", "GPUAdapter", "GPUAdapterInfo", "GPUDevice", "GPUQueue",
  #|     "GPUBuffer", "GPUTexture", "GPUTextureView", "GPUSampler",
  #|     "GPUShaderModule", "GPUBindGroupLayout", "GPUBindGroup",
  #|     "GPUPipelineLayout", "GPURenderPipeline", "GPUComputePipeline",
  #|     "GPUCommandEncoder", "GPURenderPassEncoder", "GPUComputePassEncoder",
  #|     "GPUCommandBuffer", "GPUCanvasContext", "GPUError",
  #|     "GPUValidationError", "GPUOutOfMemoryError", "GPUInternalError",
  #|     "GPUUncapturedErrorEvent", "GPUBufferUsage", "GPUTextureUsage",
  #|     "GPUShaderStage", "GPUMapMode", "GPUColorWrite",
  #|     "HTMLCanvasElement", "OffscreenCanvas", "navigator",
  #|   ];
  #|   const saved = {};
  #|   const had = {};
  #|   for (const k of keys) {
  #|     had[k] = Object.prototype.hasOwnProperty.call(globalThis, k);
  #|     if (had[k]) saved[k] = globalThis[k];
  #|   }
  #|   globalThis.__orig_webgpu = { saved, had };
  #|
  #|   class MockEventTarget {
  #|     constructor() { this._listeners = new Map(); }
  #|     addEventListener(type, cb, opts) {
  #|       if (typeof cb !== "function") return;
  #|       let arr = this._listeners.get(type);
  #|       if (!arr) { arr = []; this._listeners.set(type, arr); }
  #|       arr.push({ cb, once: !!(opts && opts.once) });
  #|       if (opts && opts.signal && typeof opts.signal.addEventListener === "function") {
  #|         if (opts.signal.aborted) this.removeEventListener(type, cb);
  #|         else opts.signal.addEventListener("abort", () => this.removeEventListener(type, cb), { once: true });
  #|       }
  #|     }
  #|     removeEventListener(type, cb) {
  #|       const arr = this._listeners.get(type);
  #|       if (!arr) return;
  #|       this._listeners.set(type, arr.filter((e) => e.cb !== cb));
  #|     }
  #|     dispatchEvent(ev) {
  #|       const arr = (this._listeners.get(ev.type) || []).slice();
  #|       for (const e of arr) {
  #|         if (e.once) this.removeEventListener(ev.type, e.cb);
  #|         e.cb(ev);
  #|       }
  #|       return true;
  #|     }
  #|   }
  #|
  #|   class GPUError {
  #|     constructor(message) { this.message = message; }
  #|   }
  #|   class GPUValidationError extends GPUError {}
  #|   class GPUOutOfMemoryError extends GPUError {}
  #|   class GPUInternalError extends GPUError {}
  #|   class GPUUncapturedErrorEvent {
  #|     constructor(type, init = {}) { this.type = type; this.error = init.error ?? null; }
  #|   }
  #|   class GPUTextureView {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; }
  #|   }
  #|   class GPUTexture {
  #|     constructor(desc = {}) {
  #|       this.label = desc.label ?? "";
  #|       this.width = (desc.size && desc.size.width) || 1;
  #|       this.height = (desc.size && desc.size.height) || 1;
  #|       this.depthOrArrayLayers = (desc.size && desc.size.depthOrArrayLayers) || 1;
  #|       this.mipLevelCount = desc.mipLevelCount ?? 1;
  #|       this.sampleCount = desc.sampleCount ?? 1;
  #|       this.dimension = desc.dimension ?? "2d";
  #|       this.format = desc.format ?? "rgba8unorm";
  #|       this.usage = desc.usage ?? 0;
  #|       this.textureBindingViewDimension = desc.textureBindingViewDimension ?? null;
  #|       this.destroyed = false;
  #|     }
  #|     createView(desc = {}) { return new GPUTextureView(desc); }
  #|     destroy() { this.destroyed = true; }
  #|   }
  #|   class GPUSampler {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.desc = desc; }
  #|   }
  #|   class GPUShaderModule {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.code = desc.code ?? ""; }
  #|     getCompilationInfo() { return Promise.resolve({ messages: [] }); }
  #|   }
  #|   class GPUBindGroupLayout {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.entries = desc.entries || []; }
  #|   }
  #|   class GPUBindGroup {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.layout = desc.layout; this.entries = desc.entries || []; }
  #|   }
  #|   class GPUPipelineLayout {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.bindGroupLayouts = desc.bindGroupLayouts || []; }
  #|   }
  #|   class GPURenderPipeline {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.desc = desc; }
  #|     getBindGroupLayout(_i) { return new GPUBindGroupLayout(); }
  #|   }
  #|   class GPUComputePipeline {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this.desc = desc; }
  #|     getBindGroupLayout(_i) { return new GPUBindGroupLayout(); }
  #|   }
  #|   class GPUCommandBuffer {
  #|     constructor(label = "", ops = []) { this.label = label; this.ops = ops; }
  #|   }
  #|   class GPURenderPassEncoder {
  #|     constructor(ops, desc) { this._ops = ops; this.label = desc.label ?? ""; this._ops.push(["beginRenderPass", desc]); }
  #|     setPipeline(p) { this._ops.push(["renderSetPipeline", p]); }
  #|     setBindGroup(idx, bg, dyn) { this._ops.push(["renderSetBindGroup", idx, bg, dyn]); }
  #|     setVertexBuffer(slot, buf, off = 0, sz) { this._ops.push(["setVertexBuffer", slot, buf, off, sz]); }
  #|     setIndexBuffer(buf, fmt, off = 0, sz) { this._ops.push(["setIndexBuffer", buf, fmt, off, sz]); }
  #|     setViewport(x, y, w, h, minD, maxD) { this._ops.push(["setViewport", x, y, w, h, minD, maxD]); }
  #|     setScissorRect(x, y, w, h) { this._ops.push(["setScissorRect", x, y, w, h]); }
  #|     setBlendConstant(c) { this._ops.push(["setBlendConstant", c]); }
  #|     draw(vc, ic = 1, fv = 0, fi = 0) { this._ops.push(["draw", vc, ic, fv, fi]); }
  #|     drawIndexed(ic, inst = 1, fi = 0, bv = 0, fin = 0) { this._ops.push(["drawIndexed", ic, inst, fi, bv, fin]); }
  #|     end() { this._ops.push(["endRenderPass"]); }
  #|   }
  #|   class GPUComputePassEncoder {
  #|     constructor(ops, desc = {}) { this._ops = ops; this.label = desc.label ?? ""; this._ops.push(["beginComputePass", desc]); }
  #|     setPipeline(p) { this._ops.push(["computeSetPipeline", p]); }
  #|     setBindGroup(idx, bg, dyn) { this._ops.push(["computeSetBindGroup", idx, bg, dyn]); }
  #|     dispatchWorkgroups(x, y = 1, z = 1) { this._ops.push(["dispatchWorkgroups", x, y, z]); }
  #|     end() { this._ops.push(["endComputePass"]); }
  #|   }
  #|   class GPUCommandEncoder {
  #|     constructor(desc = {}) { this.label = desc.label ?? ""; this._ops = []; }
  #|     beginRenderPass(desc) { return new GPURenderPassEncoder(this._ops, desc); }
  #|     beginComputePass(desc = {}) { return new GPUComputePassEncoder(this._ops, desc); }
  #|     copyBufferToBuffer(src, a, b, c, d) {
  #|       if (typeof a === "number") {
  #|         const sz = d ?? (b.size - c);
  #|         b._bytes.set(src._bytes.subarray(a, a + sz), c);
  #|         this._ops.push(["copyB2B", a, c, sz]);
  #|       } else {
  #|         const dst = a;
  #|         const sz = b ?? Math.min(src.size, dst.size);
  #|         dst._bytes.set(src._bytes.subarray(0, sz), 0);
  #|         this._ops.push(["copyB2B", 0, 0, sz]);
  #|       }
  #|     }
  #|     copyBufferToTexture(src, dst, size) { this._ops.push(["copyB2T", src, dst, size]); }
  #|     copyTextureToBuffer(src, dst, size) { this._ops.push(["copyT2B", src, dst, size]); }
  #|     copyTextureToTexture(src, dst, size) { this._ops.push(["copyT2T", src, dst, size]); }
  #|     clearBuffer(buf, off = 0, sz) { this._ops.push(["clearBuffer", buf, off, sz]); }
  #|     finish(desc = {}) { return new GPUCommandBuffer(desc.label ?? this.label, this._ops.slice()); }
  #|   }
  #|   class GPUBuffer {
  #|     constructor(desc = {}) {
  #|       const size = desc.size ?? 8;
  #|       const mapped = desc.mappedAtCreation === undefined ? true : !!desc.mappedAtCreation;
  #|       this.label = desc.label ?? "";
  #|       this.size = size;
  #|       this.usage = desc.usage ?? 0;
  #|       this._bytes = new Uint8Array(size);
  #|       this._ab = new ArrayBuffer(size);
  #|       this.mapState = mapped ? "mapped" : "unmapped";
  #|       this._mappedView = mapped ? new Uint8Array(this._ab) : null;
  #|     }
  #|     mapAsync(_mode, _offset = 0, _size) {
  #|       this.mapState = "mapped";
  #|       this._ab = new ArrayBuffer(this.size);
  #|       this._mappedView = new Uint8Array(this._ab);
  #|       this._mappedView.set(this._bytes);
  #|       return Promise.resolve();
  #|     }
  #|     getMappedRange(offset = 0, size) {
  #|       if (this.mapState !== "mapped") throw new Error("buffer is not mapped");
  #|       const len = size ?? (this.size - offset);
  #|       return this._ab.slice ? this._ab : this._ab;
  #|     }
  #|     unmap() {
  #|       if (this.mapState === "mapped" && this._mappedView) {
  #|         this._bytes.set(this._mappedView);
  #|       }
  #|       this.mapState = "unmapped";
  #|       // Simulate WebGPU ArrayBuffer detachment on unmap:
  #|       this._ab = new ArrayBuffer(0);
  #|       this._mappedView = null;
  #|     }
  #|     destroy() { this.mapState = "unmapped"; }
  #|   }
  #|   // Override getMappedRange so offset/size slice into live _ab when mapped
  #|   GPUBuffer.prototype.getMappedRange = function(offset = 0, size) {
  #|     if (this.mapState !== "mapped") throw new Error("buffer is not mapped");
  #|     const end = size === undefined ? this.size : offset + size;
  #|     if (offset === 0 && end === this._ab.byteLength) return this._ab;
  #|     return new Uint8Array(this._ab, offset, end - offset);
  #|   };
  #|   class GPUQueue {
  #|     constructor() { this.label = ""; this.submitted = []; this.writes = []; }
  #|     submit(cbs) { this.submitted.push(...cbs); }
  #|     onSubmittedWorkDone() { return Promise.resolve(); }
  #|     writeBuffer(buf, bufOffset, data, dataOffset = 0, size) {
  #|       const src = data instanceof Uint8Array ? data : new Uint8Array(data);
  #|       const len = size ?? (src.length - dataOffset);
  #|       buf._bytes.set(src.subarray(dataOffset, dataOffset + len), bufOffset);
  #|       this.writes.push(["writeBuffer", buf, bufOffset, len]);
  #|     }
  #|     writeTexture(dst, data, layout, size) {
  #|       const src = data instanceof Uint8Array ? data : new Uint8Array(data);
  #|       this.writes.push(["writeTexture", dst.texture, src.length, layout, size]);
  #|     }
  #|   }
  #|   class GPUDevice extends MockEventTarget {
  #|     constructor(label = "") {
  #|       super();
  #|       this.label = label;
  #|       this.queue = new GPUQueue();
  #|       this.features = new Set(["bgra8unorm-storage"]);
  #|       this.limits = { maxBindGroups: 4 };
  #|       this.adapterInfo = { vendor: "mock", architecture: "mock", device: "mock", description: "mock", isFallbackAdapter: false, subgroupMinSize: 4, subgroupMaxSize: 32 };
  #|       this._scopes = [];
  #|       this.onuncapturederror = null;
  #|     }
  #|     createBuffer(desc) { return new GPUBuffer({ ...desc, mappedAtCreation: !!desc.mappedAtCreation }); }
  #|     createTexture(desc) { return new GPUTexture(desc); }
  #|     createSampler(desc) { return new GPUSampler(desc); }
  #|     createShaderModule(desc) { return new GPUShaderModule(desc); }
  #|     createBindGroupLayout(desc) { return new GPUBindGroupLayout(desc); }
  #|     createBindGroup(desc) { return new GPUBindGroup(desc); }
  #|     createPipelineLayout(desc) { return new GPUPipelineLayout(desc); }
  #|     createRenderPipeline(desc) { return new GPURenderPipeline(desc); }
  #|     createRenderPipelineAsync(desc) { return Promise.resolve(new GPURenderPipeline(desc)); }
  #|     createComputePipeline(desc) { return new GPUComputePipeline(desc); }
  #|     createComputePipelineAsync(desc) { return Promise.resolve(new GPUComputePipeline(desc)); }
  #|     createCommandEncoder(desc) { return new GPUCommandEncoder(desc); }
  #|     pushErrorScope(filter) { this._scopes.push({ filter, error: null }); }
  #|     popErrorScope() {
  #|       const top = this._scopes.pop();
  #|       return Promise.resolve(top ? top.error : null);
  #|     }
  #|     destroy() {}
  #|   }
  #|   class GPUAdapter {
  #|     constructor() {
  #|       this.features = new Set(["bgra8unorm-storage"]);
  #|       this.limits = { maxBindGroups: 4 };
  #|       this.info = { vendor: "mock", architecture: "mock", device: "mock", description: "mock", isFallbackAdapter: false, subgroupMinSize: 4, subgroupMaxSize: 32 };
  #|     }
  #|     requestDevice(desc = {}) { return Promise.resolve(new GPUDevice(desc.label ?? "")); }
  #|   }
  #|   class GPU {
  #|     requestAdapter(opts = {}) {
  #|       if (opts && opts.featureLevel === "missing") return Promise.resolve(null);
  #|       return Promise.resolve(new GPUAdapter());
  #|     }
  #|     getPreferredCanvasFormat() { return "bgra8unorm"; }
  #|   }
  #|   class GPUCanvasContext {
  #|     constructor(canvas) { this.canvas = canvas; this._config = null; }
  #|     configure(cfg) { this._config = cfg; }
  #|     unconfigure() { this._config = null; }
  #|     getConfiguration() { return this._config; }
  #|     getCurrentTexture() {
  #|       return new GPUTexture({
  #|         size: { width: this.canvas.width, height: this.canvas.height, depthOrArrayLayers: 1 },
  #|         format: (this._config && this._config.format) || "bgra8unorm",
  #|         usage: (this._config && this._config.usage) || 0x10,
  #|       });
  #|     }
  #|   }
  #|   class HTMLCanvasElement {
  #|     constructor() { this.width = 640; this.height = 480; this._wgpu = new GPUCanvasContext(this); }
  #|     getContext(id) { return id === "webgpu" ? this._wgpu : null; }
  #|   }
  #|   class OffscreenCanvas {
  #|     constructor(w, h) { this.width = w; this.height = h; this._wgpu = new GPUCanvasContext(this); }
  #|     getContext(id) { return id === "webgpu" ? this._wgpu : null; }
  #|   }
  #|
  #|   globalThis.GPU = GPU;
  #|   globalThis.GPUAdapter = GPUAdapter;
  #|   globalThis.GPUDevice = GPUDevice;
  #|   globalThis.GPUQueue = GPUQueue;
  #|   globalThis.GPUBuffer = GPUBuffer;
  #|   globalThis.GPUTexture = GPUTexture;
  #|   globalThis.GPUTextureView = GPUTextureView;
  #|   globalThis.GPUSampler = GPUSampler;
  #|   globalThis.GPUShaderModule = GPUShaderModule;
  #|   globalThis.GPUBindGroupLayout = GPUBindGroupLayout;
  #|   globalThis.GPUBindGroup = GPUBindGroup;
  #|   globalThis.GPUPipelineLayout = GPUPipelineLayout;
  #|   globalThis.GPURenderPipeline = GPURenderPipeline;
  #|   globalThis.GPUComputePipeline = GPUComputePipeline;
  #|   globalThis.GPUCommandEncoder = GPUCommandEncoder;
  #|   globalThis.GPURenderPassEncoder = GPURenderPassEncoder;
  #|   globalThis.GPUComputePassEncoder = GPUComputePassEncoder;
  #|   globalThis.GPUCommandBuffer = GPUCommandBuffer;
  #|   globalThis.GPUCanvasContext = GPUCanvasContext;
  #|   globalThis.GPUError = GPUError;
  #|   globalThis.GPUValidationError = GPUValidationError;
  #|   globalThis.GPUOutOfMemoryError = GPUOutOfMemoryError;
  #|   globalThis.GPUInternalError = GPUInternalError;
  #|   globalThis.GPUUncapturedErrorEvent = GPUUncapturedErrorEvent;
  #|   globalThis.GPUBufferUsage = { MAP_READ: 1, MAP_WRITE: 2, COPY_SRC: 4, COPY_DST: 8, INDEX: 16, VERTEX: 32, UNIFORM: 64, STORAGE: 128, INDIRECT: 256, QUERY_RESOLVE: 512 };
  #|   globalThis.GPUTextureUsage = { COPY_SRC: 1, COPY_DST: 2, TEXTURE_BINDING: 4, STORAGE_BINDING: 8, RENDER_ATTACHMENT: 16, TRANSIENT_ATTACHMENT: 32 };
  #|   globalThis.GPUShaderStage = { VERTEX: 1, FRAGMENT: 2, COMPUTE: 4 };
  #|   globalThis.GPUMapMode = { READ: 1, WRITE: 2 };
  #|   globalThis.GPUColorWrite = { RED: 1, GREEN: 2, BLUE: 4, ALPHA: 8, ALL: 15 };
  #|   globalThis.HTMLCanvasElement = HTMLCanvasElement;
  #|   globalThis.OffscreenCanvas = OffscreenCanvas;
  #|   Object.defineProperty(globalThis, "navigator", {
  #|     configurable: true,
  #|     writable: true,
  #|     value: { gpu: new GPU() },
  #|   });
  #| }

///|
extern "js" fn uninstall_fake_webgpu() -> Unit =
  #| () => {
  #|   const { saved, had } = globalThis.__orig_webgpu || { saved: {}, had: {} };
  #|   for (const k of Object.keys(had)) {
  #|     if (!had[k]) {
  #|       delete globalThis[k];
  #|     } else if (k === "navigator") {
  #|       Object.defineProperty(globalThis, "navigator", {
  #|         configurable: true,
  #|         writable: true,
  #|         value: saved[k],
  #|       });
  #|     } else {
  #|       globalThis[k] = saved[k];
  #|     }
  #|   }
  #|   delete globalThis.__orig_webgpu;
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
    let e2 = try {
      ignore(@WebGPU.current_gpu())
      panic()
    } catch {
      e => e
    }
    assert_true(e2.is_unavailable())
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

///|
async test "WebGPU adapter/device acquisition, render pipeline, and canvas surface" {
  install_fake_webgpu()
  let gpu = match @WebGPU.current_gpu() {
    Some(g) => g
    None => fail("expected navigator.gpu")
  }
  let nav : @Navigator.Navigator = @JsRuntime.from_any(
    @JsRuntime.global_this().get_prop("navigator"),
  )
  assert_true(@WebGPU.navigator_gpu(nav) is Some(_))
  assert_eq(gpu.get_preferred_canvas_format(), @WebGPU.GPUTextureFormat::Bgra8unorm)
  assert_true(
    gpu.request_adapter_opt(feature_level="missing") is None,
  )
  let adapter = match
    gpu.request_adapter_opt(
      power_preference=@WebGPU.GPUPowerPreference::HighPerformance,
    ) {
    Some(a) => a
    None => fail("expected GPUAdapter")
  }
  let device = adapter.request_device_typed(
    label="main-device",
    required_features=[@WebGPU.GPUFeatureName::Bgra8unormStorage],
    required_limits=[("maxBindGroups", 4.0)],
    default_queue_label="main-queue",
  )
  assert_eq(device.label(), "main-device")
  device.push_error_scope(@WebGPU.GPUErrorFilter::Validation)
  assert_true(device.pop_error_scope_opt() is None)
  let uncaptured_msg : Ref[String] = { val: "" }
  let err_sub = device.on_uncaptured_error(fn(err_opt) {
    match err_opt {
      Some(err) => uncaptured_msg.val = err.message()
      None => ()
    }
  })
  let val_err = @WebGPU.GPUValidationError::new("boom")
  let ev = @WebGPU.GPUUncapturedErrorEvent::new(
    "uncapturederror",
    error=val_err.as_gpu_error(),
  )
  ignore(device.dispatch_event(ev.as_event()))
  err_sub.cancel()
  assert_eq(uncaptured_msg.val, "boom")
  // Configure HTMLCanvasElement & OffscreenCanvas WebGPU contexts
  let canvas = @Canvas.HTMLCanvasElement::new()
  let ctx = match @WebGPU.get_context_webgpu(canvas) {
    Some(c) => c
    None => fail("expected webgpu context")
  }
  ctx.configure_typed(
    @WebGPU.GPUCanvasConfiguration::new(
      device~,
      format=gpu.get_preferred_canvas_format(),
      usage=@WebGPU.TEXTURE_USAGE_RENDER_ATTACHMENT |
        @WebGPU.TEXTURE_USAGE_COPY_SRC,
      alpha_mode=@WebGPU.GPUCanvasAlphaMode::Premultiplied,
    ),
  )
  let off = @Canvas.OffscreenCanvas::new(128, 64)
  assert_true(@WebGPU.get_offscreen_context_webgpu(off) is Some(_))
  // Resources & render pipeline
  let vbuf = device.create_buffer_init(
    label="verts",
    usage=@WebGPU.BUFFER_USAGE_VERTEX | @WebGPU.BUFFER_USAGE_COPY_DST,
    data=Bytes::from_array([b'\x01', b'\x02', b'\x03', b'\x04', b'\x05'][:]),
  )
  assert_eq(vbuf.size(), 8.0)
  let tex = device.create_texture_2d(
    label="albedo",
    width=4,
    height=4,
    format=@WebGPU.GPUTextureFormat::Rgba8unorm,
    usage=@WebGPU.TEXTURE_USAGE_TEXTURE_BINDING | @WebGPU.TEXTURE_USAGE_COPY_DST,
  )
  assert_eq(tex.width(), 4)
  assert_eq(tex.height(), 4)
  let sampler = device.create_sampler(
    label="linear",
    mag_filter=@WebGPU.GPUFilterMode::Linear,
    min_filter=@WebGPU.GPUFilterMode::Linear,
  )
  let shader = device.create_shader_module(
    label="shader🚀",
    code="@vertex fn vs() -> @builtin(position) vec4<f32> { return vec4(0.0); }",
  )
  assert_eq(shader.label(), "shader🚀")
  let bgl = device.create_bind_group_layout_typed(
    label="bgl",
    entries=[
      @WebGPU.GPUBindGroupLayoutEntry::buffer(
        binding=0,
        visibility=@WebGPU.SHADER_STAGE_VERTEX,
        type_="uniform",
      ),
      @WebGPU.GPUBindGroupLayoutEntry::sampler(
        binding=1,
        visibility=@WebGPU.SHADER_STAGE_FRAGMENT,
      ),
      @WebGPU.GPUBindGroupLayoutEntry::texture(
        binding=2,
        visibility=@WebGPU.SHADER_STAGE_FRAGMENT,
      ),
    ],
  )
  let ubuf = device.create_buffer(
    size=16.0,
    usage=@WebGPU.BUFFER_USAGE_UNIFORM | @WebGPU.BUFFER_USAGE_COPY_DST,
  )
  let bg = device.create_bind_group_typed(
    layout=bgl,
    entries=[
      @WebGPU.GPUBindGroupEntry::buffer(binding=0, buffer=ubuf),
      @WebGPU.GPUBindGroupEntry::sampler(binding=1, sampler~),
      @WebGPU.GPUBindGroupEntry::texture_view(
        binding=2,
        view=tex.create_view(),
      ),
    ],
  )
  let pl = device.create_pipeline_layout(bind_group_layouts=[bgl])
  let vertex = @WebGPU.GPUVertexState::new(
    shader~,
    entry_point="vs",
    buffers=[
      @WebGPU.GPUVertexBufferLayout::new(
        array_stride=12,
        attributes=[
          @WebGPU.GPUVertexAttribute::new(
            format="float32x3",
            offset=0,
            shader_location=0,
          ),
        ],
      ),
    ],
  )
  let fragment = @WebGPU.GPUFragmentState::new(
    shader~,
    entry_point="fs",
    targets=[
      Some(
        @WebGPU.GPUColorTargetState::new(
          format=@WebGPU.GPUTextureFormat::Bgra8unorm,
          blend=@WebGPU.GPUBlendState::alpha_blending(),
          write_mask=@WebGPU.COLOR_WRITE_ALL,
        ),
      ),
    ],
  )
  let pipeline = device.create_render_pipeline_typed(
    label="tri",
    layout=@WebGPU.GPUPipelineLayoutMode::Explicit(pl),
    vertex~,
    primitive=@WebGPU.GPUPrimitiveState::new(
      topology=@WebGPU.GPUPrimitiveTopology::TriangleList,
      cull_mode=@WebGPU.GPUCullMode::Back,
    ),
    fragment~,
  )
  let queue = device.queue()
  queue.write_buffer_bytes(
    ubuf,
    0.0,
    Bytes::from_array([b'\xaa', b'\xbb', b'\xcc', b'\xdd'][:]),
  )
  let tex_pixels = Bytes::make(64, b'\xff')
  queue.write_texture_bytes(
    texture=tex,
    data=tex_pixels,
    width=4,
    height=4,
    bytes_per_row=16,
    rows_per_image=4,
  )
  let encoder = device.create_command_encoder(label="frame")
  let pass = encoder.begin_render_pass_typed(
    label="main-pass",
    color_attachments=[
      Some(
        @WebGPU.GPURenderPassColorAttachment::new(
          view=ctx.current_texture_view(),
          clear_value=@WebGPU.GPUColor::new(0.1, 0.2, 0.3, 1.0),
          load_op=@WebGPU.GPULoadOp::Clear,
          store_op=@WebGPU.GPUStoreOp::Store,
        ),
      ),
    ],
  )
  pass.set_pipeline(pipeline)
  pass.set_bind_group(0, bg)
  pass.set_vertex_buffer(0, vbuf)
  pass.set_viewport(0.0, 0.0, 640.0, 480.0, 0.0, 1.0)
  pass.set_scissor_rect(0, 0, 640, 480)
  pass.set_blend_constant_color(@WebGPU.GPUColor::new(1.0, 1.0, 1.0, 1.0))
  pass.draw(3)
  pass.end()
  let cmd = encoder.finish()
  queue.submit_one(cmd)
  queue.on_submitted_work_done()
  uninstall_fake_webgpu()
}

///|
async test "WebGPU compute pipeline, mapped range Bytes survival, and bounds validation" {
  install_fake_webgpu()
  let gpu = @WebGPU.current_gpu().unwrap()
  let adapter = gpu.request_adapter_opt().unwrap()
  let device = adapter.request_device_typed()
  let queue = device.queue()
  let shader = device.create_shader_module(
    code="@compute @workgroup_size(1) fn main() {}",
  )
  let comp = device.create_compute_pipeline_async_typed(
    label="compute",
    shader~,
    entry_point="main",
  )
  let src = device.create_buffer(
    size=8.0,
    usage=@WebGPU.BUFFER_USAGE_STORAGE |
      @WebGPU.BUFFER_USAGE_COPY_SRC |
      @WebGPU.BUFFER_USAGE_COPY_DST,
    mapped_at_creation=true,
  )
  let payload = Bytes::from_array([
    b'\x10', b'\x20', b'\x30', b'\x40', b'\x50', b'\x60', b'\x70', b'\x80',
  ][:])
  src.write_mapped_range(payload)
  let snap = src.get_mapped_range_bytes()
  src.unmap()
  // Copied Bytes must stay intact even after unmap() detaches the backing ArrayBuffer
  assert_eq(snap, payload)
  let dst = device.create_buffer(
    size=8.0,
    usage=@WebGPU.BUFFER_USAGE_MAP_READ | @WebGPU.BUFFER_USAGE_COPY_DST,
  )
  let enc = device.create_command_encoder()
  let cpass = enc.begin_compute_pass(label="cpass")
  cpass.set_pipeline(comp)
  cpass.dispatch_workgroups(4, workgroup_count_y=2)
  cpass.end()
  enc.copy_buffer_to_buffer(src, dst, size=8.0)
  queue.submit_one(enc.finish())
  let readback = dst.read_mapped_bytes()
  assert_eq(readback, payload)
  assert_eq(dst.map_state(), @WebGPU.GPUBufferMapState::Unmapped)
  // Bounds checks raise RangeError
  let bad_wb = try {
    queue.write_buffer_bytes(src, -1.0, payload)
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_wb)
  let bad_wt = try {
    let tex = device.create_texture_2d(
      width=2,
      height=2,
      format=@WebGPU.GPUTextureFormat::Rgba8unorm,
      usage=@WebGPU.TEXTURE_USAGE_COPY_DST,
    )
    queue.write_texture_bytes(
      texture=tex,
      data=payload,
      width=0,
      height=2,
      bytes_per_row=8,
    )
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_wt)
  uninstall_fake_webgpu()
}

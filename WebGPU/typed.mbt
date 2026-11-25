///|
/// - **Overlay**: builder-values
pub const BUFFER_USAGE_MAP_READ : Int = 0x0001

///|
pub const BUFFER_USAGE_MAP_WRITE : Int = 0x0002

///|
pub const BUFFER_USAGE_COPY_SRC : Int = 0x0004

///|
pub const BUFFER_USAGE_COPY_DST : Int = 0x0008

///|
pub const BUFFER_USAGE_INDEX : Int = 0x0010

///|
pub const BUFFER_USAGE_VERTEX : Int = 0x0020

///|
pub const BUFFER_USAGE_UNIFORM : Int = 0x0040

///|
pub const BUFFER_USAGE_STORAGE : Int = 0x0080

///|
pub const BUFFER_USAGE_INDIRECT : Int = 0x0100

///|
pub const BUFFER_USAGE_QUERY_RESOLVE : Int = 0x0200

///|
pub const TEXTURE_USAGE_COPY_SRC : Int = 0x01

///|
pub const TEXTURE_USAGE_COPY_DST : Int = 0x02

///|
pub const TEXTURE_USAGE_TEXTURE_BINDING : Int = 0x04

///|
pub const TEXTURE_USAGE_STORAGE_BINDING : Int = 0x08

///|
pub const TEXTURE_USAGE_RENDER_ATTACHMENT : Int = 0x10

///|
pub const SHADER_STAGE_VERTEX : Int = 0x1

///|
pub const SHADER_STAGE_FRAGMENT : Int = 0x2

///|
pub const SHADER_STAGE_COMPUTE : Int = 0x4

///|
pub const MAP_MODE_READ : Int = 0x0001

///|
pub const MAP_MODE_WRITE : Int = 0x0002

///|
pub const COLOR_WRITE_RED : Int = 0x1

///|
pub const COLOR_WRITE_GREEN : Int = 0x2

///|
pub const COLOR_WRITE_BLUE : Int = 0x4

///|
pub const COLOR_WRITE_ALPHA : Int = 0x8

///|
pub const COLOR_WRITE_ALL : Int = 0xF

///|
/// Read `navigator.gpu`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/gpu
pub fn navigator_gpu(nav : @Navigator.Navigator) -> GPU? raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.identity_option(nav.as_any()["gpu"])
}

///|
/// Read `globalThis.navigator?.gpu` safely as `GPU?`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/gpu
pub fn current_gpu() -> GPU? raise @JsRuntime.JsError {
  require_available()
  let nav = @JsRuntime.global_this().get_prop("navigator")
  @JsRuntime.identity_option(nav.get_prop("gpu"))
}

///|
/// Obtain a typed `GPUCanvasContext` from an `HTMLCanvasElement`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/HTMLCanvasElement/getContext
pub fn get_context_webgpu(
  canvas : @Canvas.HTMLCanvasElement,
) -> GPUCanvasContext? raise @JsRuntime.JsError {
  require_available()
  match canvas.get_context("webgpu") {
    Some(ctx) => GPUCanvasContext::cast(ctx)
    None => None
  }
}

///|
/// Obtain a typed `GPUCanvasContext` from an `OffscreenCanvas`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OffscreenCanvas/getContext
pub fn get_offscreen_context_webgpu(
  canvas : @Canvas.OffscreenCanvas,
) -> GPUCanvasContext? raise @JsRuntime.JsError {
  require_available()
  match canvas.get_context(@Canvas.OffscreenRenderingContextId::Webgpu) {
    Some(ctx) => GPUCanvasContext::cast(ctx)
    None => None
  }
}

///|
/// Request a `GPUAdapter`, safely mapping a JS `null` result to `None`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPU/requestAdapter
pub async fn GPU::request_adapter_opt(
  self : GPU,
  power_preference? : GPUPowerPreference,
  force_fallback_adapter? : Bool,
  feature_level? : String,
  xr_compatible? : Bool,
) -> GPUAdapter? raise @JsRuntime.JsError {
  let opts = @JsRuntime.new_object()
  let mut has_opts = false
  if power_preference is Some(pp) {
    opts.set_prop("powerPreference", @JsRuntime.any(pp.to_string()))
    has_opts = true
  }
  if force_fallback_adapter is Some(fb) {
    opts.set_prop("forceFallbackAdapter", @JsRuntime.any(fb))
    has_opts = true
  }
  if feature_level is Some(fl) {
    opts.set_prop("featureLevel", @JsRuntime.any(fl))
    has_opts = true
  }
  if xr_compatible is Some(xr) {
    opts.set_prop("xrCompatible", @JsRuntime.any(xr))
    has_opts = true
  }
  let args : Array[@JsRuntime.Any] = if has_opts { [opts] } else { [] }
  let promise : @JsRuntime.Promise[@JsRuntime.Any] = @JsRuntime.from_any(
    self.as_any().call_method("requestAdapter", args),
  )
  @JsRuntime.identity_option(promise.wait())
}

///|
/// Request a `GPUDevice` with typed `required_limits` key/value pairs and queue label.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUAdapter/requestDevice
pub async fn GPUAdapter::request_device_typed(
  self : GPUAdapter,
  label? : String,
  required_features? : ArrayView[GPUFeatureName],
  required_limits? : ArrayView[(String, Double)],
  default_queue_label? : String,
) -> GPUDevice raise @JsRuntime.JsError {
  let limits_opt : @JsRuntime.Any? = match required_limits {
    None => None
    Some(pairs) => {
      let obj = @JsRuntime.new_object()
      for p in pairs {
        obj.set_prop(p.0, @JsRuntime.any(p.1))
      }
      Some(obj)
    }
  }
  let queue_opt : @JsRuntime.Any? = match default_queue_label {
    None => None
    Some(ql) => Some(@JsRuntime.from_entries([("label", @JsRuntime.any(ql))]))
  }
  self.request_device(
    label?=label,
    required_features?=required_features,
    required_limits?=limits_opt,
    default_queue?=queue_opt,
  )
}

///|
/// Pop an error scope on `GPUDevice`, returning `None` when no error was captured.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/popErrorScope
pub async fn GPUDevice::pop_error_scope_opt(
  self : GPUDevice,
) -> GPUError? raise @JsRuntime.JsError {
  let promise : @JsRuntime.Promise[@JsRuntime.Any] = @JsRuntime.from_any(
    self.as_any().call_method("popErrorScope", []),
  )
  @JsRuntime.identity_option(promise.wait())
}

///|
/// Subscribe to `uncapturederror` events on this `GPUDevice`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/uncapturederror_event
pub fn GPUDevice::on_uncaptured_error(
  self : GPUDevice,
  handler : (GPUError?) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("uncapturederror", fn(ev) {
    let err : GPUError? = @JsRuntime.identity_option(
      ev.as_any().get_prop("error"),
    )
    handler(err)
  })
}

///|
/// RGBA color value (`GPUColorDict`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPURenderPassEncoder
#derive(Eq)
pub(all) struct GPUColor {
  r : Double
  g : Double
  b : Double
  a : Double
}

///|
pub extend GPUColor with Eq::{equal, not_equal}

///|
pub fn GPUColor::new(r : Double, g : Double, b : Double, a : Double) -> GPUColor {
  { r, g, b, a }
}

///|
pub fn GPUColor::to_js_any(self : GPUColor) -> @JsRuntime.Any {
  @JsRuntime.from_entries([
    ("r", @JsRuntime.any(self.r)),
    ("g", @JsRuntime.any(self.g)),
    ("b", @JsRuntime.any(self.b)),
    ("a", @JsRuntime.any(self.a)),
  ])
}

///|
/// 3D extent (`GPUExtent3DDict`) used for textures and copy commands.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createTexture
#derive(Eq)
pub(all) struct GPUExtent3D {
  width : Int
  height : Int
  depth_or_array_layers : Int
}

///|
pub extend GPUExtent3D with Eq::{equal, not_equal}

///|
pub fn GPUExtent3D::new(
  width~ : Int,
  height? : Int = 1,
  depth_or_array_layers? : Int = 1,
) -> GPUExtent3D {
  { width, height, depth_or_array_layers }
}

///|
pub fn GPUExtent3D::to_js_any(self : GPUExtent3D) -> @JsRuntime.Any {
  @JsRuntime.from_entries([
    ("width", @JsRuntime.any(self.width)),
    ("height", @JsRuntime.any(self.height)),
    ("depthOrArrayLayers", @JsRuntime.any(self.depth_or_array_layers)),
  ])
}

///|
/// 3D origin (`GPUOrigin3DDict`) for texture transfers.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUQueue/writeTexture
#derive(Eq)
pub(all) struct GPUOrigin3D {
  x : Int
  y : Int
  z : Int
}

///|
pub extend GPUOrigin3D with Eq::{equal, not_equal}

///|
pub fn GPUOrigin3D::new(x? : Int = 0, y? : Int = 0, z? : Int = 0) -> GPUOrigin3D {
  { x, y, z }
}

///|
pub fn GPUOrigin3D::to_js_any(self : GPUOrigin3D) -> @JsRuntime.Any {
  @JsRuntime.from_entries([
    ("x", @JsRuntime.any(self.x)),
    ("y", @JsRuntime.any(self.y)),
    ("z", @JsRuntime.any(self.z)),
  ])
}

///|
/// Typed configuration dictionary for `GPUCanvasContext::configure_typed`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCanvasContext/configure
pub(all) struct GPUCanvasConfiguration {
  device : GPUDevice
  format : GPUTextureFormat
  usage : Int?
  view_formats : ArrayView[GPUTextureFormat]?
  color_space : @Canvas.PredefinedColorSpace?
  tone_mapping_mode : String?
  alpha_mode : GPUCanvasAlphaMode?
}

///|
pub fn GPUCanvasConfiguration::new(
  device~ : GPUDevice,
  format~ : GPUTextureFormat,
  usage? : Int,
  view_formats? : ArrayView[GPUTextureFormat],
  color_space? : @Canvas.PredefinedColorSpace,
  tone_mapping_mode? : String,
  alpha_mode? : GPUCanvasAlphaMode,
) -> GPUCanvasConfiguration {
  {
    device,
    format,
    usage,
    view_formats,
    color_space,
    tone_mapping_mode,
    alpha_mode,
  }
}

///|
/// Configure this `GPUCanvasContext` from a typed `GPUCanvasConfiguration`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCanvasContext/configure
pub fn GPUCanvasContext::configure_typed(
  self : GPUCanvasContext,
  config : GPUCanvasConfiguration,
) -> Unit raise @JsRuntime.JsError {
  let tone_mapping : @JsRuntime.Any? = match config.tone_mapping_mode {
    None => None
    Some(mode) => Some(@JsRuntime.from_entries([("mode", @JsRuntime.any(mode))]))
  }
  self.configure(
    device=config.device,
    format=config.format,
    usage?=config.usage,
    view_formats?=config.view_formats,
    color_space?=config.color_space,
    tone_mapping?=tone_mapping,
    alpha_mode?=config.alpha_mode,
  )
}

///|
/// Acquire the current swap-chain texture and immediately create its default `GPUTextureView`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCanvasContext/getCurrentTexture
pub fn GPUCanvasContext::current_texture_view(
  self : GPUCanvasContext,
) -> GPUTextureView raise @JsRuntime.JsError {
  self.get_current_texture().create_view()
}

///|
/// Create a `GPUBuffer` initialized with `data`, rounding size up to a 4-byte
/// WebGPU alignment boundary and automatically unmapping after upload.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createBuffer
pub fn GPUDevice::create_buffer_init(
  self : GPUDevice,
  label? : String,
  usage~ : Int,
  data~ : Bytes,
) -> GPUBuffer raise @JsRuntime.JsError {
  let len = data.length()
  let aligned = if len == 0 { 0 } else { (len + 3) / 4 * 4 }
  let buf = self.create_buffer(
    label?=label,
    size=aligned.to_double(),
    usage~,
    mapped_at_creation=true,
  )
  if len > 0 {
    let mapped = buf.get_mapped_range(offset=0.0, size=aligned.to_double())
    let limit = if mapped.length() < len { mapped.length() } else { len }
    for i in 0..<limit {
      mapped[i] = data[i]
    }
  }
  buf.unmap()
  buf
}

///|
/// Create a 2D (or 2D-array) `GPUTexture` with validated positive dimensions.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createTexture
pub fn GPUDevice::create_texture_2d(
  self : GPUDevice,
  label? : String,
  width~ : Int,
  height~ : Int,
  depth_or_array_layers? : Int = 1,
  mip_level_count? : Int,
  sample_count? : Int,
  dimension? : GPUTextureDimension,
  format~ : GPUTextureFormat,
  usage~ : Int,
  view_formats? : ArrayView[GPUTextureFormat],
) -> GPUTexture raise @JsRuntime.JsError {
  if width <= 0 || height <= 0 || depth_or_array_layers <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "Texture dimensions must be positive",
    )
  }
  let size = GPUExtent3D::new(width~, height~, depth_or_array_layers~).to_js_any()
  self.create_texture(
    label?=label,
    size~,
    mip_level_count?=mip_level_count,
    sample_count?=sample_count,
    dimension?=dimension,
    format~,
    usage~,
    view_formats?=view_formats,
  )
}

///|
/// Typed entry for `GPUDevice::create_bind_group_layout_typed`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createBindGroupLayout
pub struct GPUBindGroupLayoutEntry {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUBindGroupLayoutEntry::as_any(
  self : GPUBindGroupLayoutEntry,
) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUBindGroupLayoutEntry::buffer(
  binding~ : Int,
  visibility~ : Int,
  type_? : String,
  has_dynamic_offset? : Bool,
  min_binding_size? : Int,
) -> GPUBindGroupLayoutEntry {
  let buf = @JsRuntime.new_object()
  if type_ is Some(t) {
    buf.set_prop("type", @JsRuntime.any(t))
  }
  if has_dynamic_offset is Some(d) {
    buf.set_prop("hasDynamicOffset", @JsRuntime.any(d))
  }
  if min_binding_size is Some(m) {
    buf.set_prop("minBindingSize", @JsRuntime.any(m))
  }
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("visibility", @JsRuntime.any(visibility)),
      ("buffer", buf),
    ]),
  }
}

///|
pub fn GPUBindGroupLayoutEntry::sampler(
  binding~ : Int,
  visibility~ : Int,
  type_? : String,
) -> GPUBindGroupLayoutEntry {
  let smp = @JsRuntime.new_object()
  if type_ is Some(t) {
    smp.set_prop("type", @JsRuntime.any(t))
  }
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("visibility", @JsRuntime.any(visibility)),
      ("sampler", smp),
    ]),
  }
}

///|
pub fn GPUBindGroupLayoutEntry::texture(
  binding~ : Int,
  visibility~ : Int,
  sample_type? : String,
  view_dimension? : String,
  multisampled? : Bool,
) -> GPUBindGroupLayoutEntry {
  let tex = @JsRuntime.new_object()
  if sample_type is Some(st) {
    tex.set_prop("sampleType", @JsRuntime.any(st))
  }
  if view_dimension is Some(vd) {
    tex.set_prop("viewDimension", @JsRuntime.any(vd))
  }
  if multisampled is Some(ms) {
    tex.set_prop("multisampled", @JsRuntime.any(ms))
  }
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("visibility", @JsRuntime.any(visibility)),
      ("texture", tex),
    ]),
  }
}

///|
pub fn GPUBindGroupLayoutEntry::storage_texture(
  binding~ : Int,
  visibility~ : Int,
  access? : String,
  format~ : String,
  view_dimension? : String,
) -> GPUBindGroupLayoutEntry {
  let st = @JsRuntime.from_entries([("format", @JsRuntime.any(format))])
  if access is Some(a) {
    st.set_prop("access", @JsRuntime.any(a))
  }
  if view_dimension is Some(vd) {
    st.set_prop("viewDimension", @JsRuntime.any(vd))
  }
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("visibility", @JsRuntime.any(visibility)),
      ("storageTexture", st),
    ]),
  }
}

///|
/// Create a `GPUBindGroupLayout` from typed `GPUBindGroupLayoutEntry` values.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createBindGroupLayout
pub fn GPUDevice::create_bind_group_layout_typed(
  self : GPUDevice,
  label? : String,
  entries~ : ArrayView[GPUBindGroupLayoutEntry],
) -> GPUBindGroupLayout raise @JsRuntime.JsError {
  let raw_entries = Array(capacity=entries.length())
  for e in entries {
    raw_entries.push(e.as_any())
  }
  self.create_bind_group_layout(label?=label, entries=raw_entries)
}

///|
/// Typed entry for `GPUDevice::create_bind_group_typed`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createBindGroup
pub struct GPUBindGroupEntry {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUBindGroupEntry::as_any(self : GPUBindGroupEntry) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUBindGroupEntry::buffer(
  binding~ : Int,
  buffer~ : GPUBuffer,
  offset? : Int,
  size? : Int,
) -> GPUBindGroupEntry {
  let res = @JsRuntime.from_entries([("buffer", buffer.as_any())])
  if offset is Some(o) {
    res.set_prop("offset", @JsRuntime.any(o))
  }
  if size is Some(s) {
    res.set_prop("size", @JsRuntime.any(s))
  }
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("resource", res),
    ]),
  }
}

///|
pub fn GPUBindGroupEntry::sampler(
  binding~ : Int,
  sampler~ : GPUSampler,
) -> GPUBindGroupEntry {
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("resource", sampler.as_any()),
    ]),
  }
}

///|
pub fn GPUBindGroupEntry::texture_view(
  binding~ : Int,
  view~ : GPUTextureView,
) -> GPUBindGroupEntry {
  {
    raw: @JsRuntime.from_entries([
      ("binding", @JsRuntime.any(binding)),
      ("resource", view.as_any()),
    ]),
  }
}

///|
/// Create a `GPUBindGroup` from typed `GPUBindGroupEntry` values.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createBindGroup
pub fn GPUDevice::create_bind_group_typed(
  self : GPUDevice,
  label? : String,
  layout~ : GPUBindGroupLayout,
  entries~ : ArrayView[GPUBindGroupEntry],
) -> GPUBindGroup raise @JsRuntime.JsError {
  let raw_entries = Array(capacity=entries.length())
  for e in entries {
    raw_entries.push(e.as_any())
  }
  self.create_bind_group(label?=label, layout~, entries=raw_entries)
}

///|
/// Pipeline layout selection (`"auto"` or explicit `GPUPipelineLayout`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub(all) enum GPUPipelineLayoutMode {
  Auto
  Explicit(GPUPipelineLayout)
}

///|
pub fn GPUPipelineLayoutMode::to_js_any(
  self : GPUPipelineLayoutMode,
) -> @JsRuntime.Any {
  match self {
    Auto => @JsRuntime.any("auto")
    Explicit(layout) => layout.as_any()
  }
}

///|
fn constants_to_js_any(
  constants : ArrayView[(String, Double)],
) -> @JsRuntime.Any {
  let obj = @JsRuntime.new_object()
  for kv in constants {
    obj.set_prop(kv.0, @JsRuntime.any(kv.1))
  }
  obj
}

///|
/// Vertex attribute descriptor (`GPUVertexAttribute`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUVertexAttribute {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUVertexAttribute::as_any(self : GPUVertexAttribute) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUVertexAttribute::new(
  format~ : String,
  offset~ : Int,
  shader_location~ : Int,
) -> GPUVertexAttribute {
  {
    raw: @JsRuntime.from_entries([
      ("format", @JsRuntime.any(format)),
      ("offset", @JsRuntime.any(offset)),
      ("shaderLocation", @JsRuntime.any(shader_location)),
    ]),
  }
}

///|
/// Vertex buffer layout descriptor (`GPUVertexBufferLayout`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUVertexBufferLayout {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUVertexBufferLayout::as_any(
  self : GPUVertexBufferLayout,
) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUVertexBufferLayout::new(
  array_stride~ : Int,
  step_mode? : String,
  attributes~ : ArrayView[GPUVertexAttribute],
) -> GPUVertexBufferLayout {
  let attrs = FixedArray::makei(attributes.length(), fn(i) {
    attributes[i].as_any()
  })
  let obj = @JsRuntime.from_entries([
    ("arrayStride", @JsRuntime.any(array_stride)),
    ("attributes", @JsRuntime.any(attrs)),
  ])
  if step_mode is Some(sm) {
    obj.set_prop("stepMode", @JsRuntime.any(sm))
  }
  { raw: obj }
}

///|
/// Vertex stage state (`GPUVertexState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUVertexState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUVertexState::as_any(self : GPUVertexState) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUVertexState::new(
  shader~ : GPUShaderModule,
  entry_point? : String,
  buffers? : ArrayView[GPUVertexBufferLayout],
  constants? : ArrayView[(String, Double)],
) -> GPUVertexState {
  let obj = @JsRuntime.from_entries([("module", shader.as_any())])
  if entry_point is Some(ep) {
    obj.set_prop("entryPoint", @JsRuntime.any(ep))
  }
  if buffers is Some(bs) {
    let raw_bs = FixedArray::makei(bs.length(), fn(i) { bs[i].as_any() })
    obj.set_prop("buffers", @JsRuntime.any(raw_bs))
  }
  if constants is Some(cs) {
    obj.set_prop("constants", constants_to_js_any(cs))
  }
  { raw: obj }
}

///|
/// Blend component (`GPUBlendComponent`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUBlendComponent {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUBlendComponent::as_any(self : GPUBlendComponent) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUBlendComponent::new(
  operation? : String,
  src_factor? : String,
  dst_factor? : String,
) -> GPUBlendComponent {
  let obj = @JsRuntime.new_object()
  if operation is Some(op) {
    obj.set_prop("operation", @JsRuntime.any(op))
  }
  if src_factor is Some(sf) {
    obj.set_prop("srcFactor", @JsRuntime.any(sf))
  }
  if dst_factor is Some(df) {
    obj.set_prop("dstFactor", @JsRuntime.any(df))
  }
  { raw: obj }
}

///|
/// Blend state (`GPUBlendState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUBlendState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUBlendState::as_any(self : GPUBlendState) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUBlendState::new(
  color~ : GPUBlendComponent,
  alpha~ : GPUBlendComponent,
) -> GPUBlendState {
  {
    raw: @JsRuntime.from_entries([
      ("color", color.as_any()),
      ("alpha", alpha.as_any()),
    ]),
  }
}

///|
/// Standard non-premultiplied alpha blending preset.
pub fn GPUBlendState::alpha_blending() -> GPUBlendState {
  GPUBlendState::new(
    color=GPUBlendComponent::new(
      operation="add",
      src_factor="src-alpha",
      dst_factor="one-minus-src-alpha",
    ),
    alpha=GPUBlendComponent::new(
      operation="add",
      src_factor="one",
      dst_factor="one-minus-src-alpha",
    ),
  )
}

///|
/// Standard premultiplied alpha blending preset.
pub fn GPUBlendState::premultiplied_alpha() -> GPUBlendState {
  GPUBlendState::new(
    color=GPUBlendComponent::new(
      operation="add",
      src_factor="one",
      dst_factor="one-minus-src-alpha",
    ),
    alpha=GPUBlendComponent::new(
      operation="add",
      src_factor="one",
      dst_factor="one-minus-src-alpha",
    ),
  )
}

///|
/// Color target descriptor (`GPUColorTargetState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUColorTargetState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUColorTargetState::as_any(self : GPUColorTargetState) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUColorTargetState::new(
  format~ : GPUTextureFormat,
  blend? : GPUBlendState,
  write_mask? : Int,
) -> GPUColorTargetState {
  let obj = @JsRuntime.from_entries([
    ("format", @JsRuntime.any(format.to_string())),
  ])
  if blend is Some(b) {
    obj.set_prop("blend", b.as_any())
  }
  if write_mask is Some(wm) {
    obj.set_prop("writeMask", @JsRuntime.any(wm))
  }
  { raw: obj }
}

///|
/// Fragment stage state (`GPUFragmentState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUFragmentState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUFragmentState::as_any(self : GPUFragmentState) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUFragmentState::new(
  shader~ : GPUShaderModule,
  entry_point? : String,
  targets~ : ArrayView[GPUColorTargetState?],
  constants? : ArrayView[(String, Double)],
) -> GPUFragmentState {
  let raw_targets = FixedArray::makei(targets.length(), fn(i) {
    match targets[i] {
      Some(t) => t.as_any()
      None => @JsRuntime.null()
    }
  })
  let obj = @JsRuntime.from_entries([
    ("module", shader.as_any()),
    ("targets", @JsRuntime.any(raw_targets)),
  ])
  if entry_point is Some(ep) {
    obj.set_prop("entryPoint", @JsRuntime.any(ep))
  }
  if constants is Some(cs) {
    obj.set_prop("constants", constants_to_js_any(cs))
  }
  { raw: obj }
}

///|
/// Primitive assembly state (`GPUPrimitiveState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUPrimitiveState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUPrimitiveState::as_any(self : GPUPrimitiveState) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUPrimitiveState::new(
  topology? : GPUPrimitiveTopology,
  strip_index_format? : GPUIndexFormat,
  front_face? : GPUFrontFace,
  cull_mode? : GPUCullMode,
  unclipped_depth? : Bool,
) -> GPUPrimitiveState {
  let obj = @JsRuntime.new_object()
  if topology is Some(t) {
    obj.set_prop("topology", @JsRuntime.any(t.to_string()))
  }
  if strip_index_format is Some(sif) {
    obj.set_prop("stripIndexFormat", @JsRuntime.any(sif.to_string()))
  }
  if front_face is Some(ff) {
    obj.set_prop("frontFace", @JsRuntime.any(ff.to_string()))
  }
  if cull_mode is Some(cm) {
    obj.set_prop("cullMode", @JsRuntime.any(cm.to_string()))
  }
  if unclipped_depth is Some(ud) {
    obj.set_prop("unclippedDepth", @JsRuntime.any(ud))
  }
  { raw: obj }
}

///|
/// Depth-stencil pipeline state (`GPUDepthStencilState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUDepthStencilState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUDepthStencilState::as_any(
  self : GPUDepthStencilState,
) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUDepthStencilState::new(
  format~ : GPUTextureFormat,
  depth_write_enabled? : Bool,
  depth_compare? : GPUCompareFunction,
  depth_bias? : Int,
  depth_bias_slope_scale? : Double,
  depth_bias_clamp? : Double,
) -> GPUDepthStencilState {
  let obj = @JsRuntime.from_entries([
    ("format", @JsRuntime.any(format.to_string())),
  ])
  if depth_write_enabled is Some(dwe) {
    obj.set_prop("depthWriteEnabled", @JsRuntime.any(dwe))
  }
  if depth_compare is Some(dc) {
    obj.set_prop("depthCompare", @JsRuntime.any(dc.to_string()))
  }
  if depth_bias is Some(db) {
    obj.set_prop("depthBias", @JsRuntime.any(db))
  }
  if depth_bias_slope_scale is Some(dbs) {
    obj.set_prop("depthBiasSlopeScale", @JsRuntime.any(dbs))
  }
  if depth_bias_clamp is Some(dbc) {
    obj.set_prop("depthBiasClamp", @JsRuntime.any(dbc))
  }
  { raw: obj }
}

///|
/// Multisampling state (`GPUMultisampleState`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub struct GPUMultisampleState {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPUMultisampleState::as_any(self : GPUMultisampleState) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPUMultisampleState::new(
  count? : Int,
  mask? : Int,
  alpha_to_coverage_enabled? : Bool,
) -> GPUMultisampleState {
  let obj = @JsRuntime.new_object()
  if count is Some(c) {
    obj.set_prop("count", @JsRuntime.any(c))
  }
  if mask is Some(m) {
    obj.set_prop("mask", @JsRuntime.any(m))
  }
  if alpha_to_coverage_enabled is Some(a) {
    obj.set_prop("alphaToCoverageEnabled", @JsRuntime.any(a))
  }
  { raw: obj }
}

///|
/// Create a `GPURenderPipeline` from typed state descriptors.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipeline
pub fn GPUDevice::create_render_pipeline_typed(
  self : GPUDevice,
  label? : String,
  layout? : GPUPipelineLayoutMode = Auto,
  vertex~ : GPUVertexState,
  primitive? : GPUPrimitiveState,
  depth_stencil? : GPUDepthStencilState,
  multisample? : GPUMultisampleState,
  fragment? : GPUFragmentState,
) -> GPURenderPipeline raise @JsRuntime.JsError {
  self.create_render_pipeline(
    label?=label,
    layout=layout.to_js_any(),
    vertex=vertex.as_any(),
    primitive?=primitive.map(fn(p) { p.as_any() }),
    depth_stencil?=depth_stencil.map(fn(d) { d.as_any() }),
    multisample?=multisample.map(fn(m) { m.as_any() }),
    fragment?=fragment.map(fn(f) { f.as_any() }),
  )
}

///|
/// Create a `GPURenderPipeline` asynchronously from typed state descriptors.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createRenderPipelineAsync
pub async fn GPUDevice::create_render_pipeline_async_typed(
  self : GPUDevice,
  label? : String,
  layout? : GPUPipelineLayoutMode = Auto,
  vertex~ : GPUVertexState,
  primitive? : GPUPrimitiveState,
  depth_stencil? : GPUDepthStencilState,
  multisample? : GPUMultisampleState,
  fragment? : GPUFragmentState,
) -> GPURenderPipeline raise @JsRuntime.JsError {
  self.create_render_pipeline_async(
    label?=label,
    layout=layout.to_js_any(),
    vertex=vertex.as_any(),
    primitive?=primitive.map(fn(p) { p.as_any() }),
    depth_stencil?=depth_stencil.map(fn(d) { d.as_any() }),
    multisample?=multisample.map(fn(m) { m.as_any() }),
    fragment?=fragment.map(fn(f) { f.as_any() }),
  )
}

///|
fn build_compute_stage(
  shader : GPUShaderModule,
  entry_point : String?,
  constants : ArrayView[(String, Double)]?,
) -> @JsRuntime.Any {
  let obj = @JsRuntime.from_entries([("module", shader.as_any())])
  if entry_point is Some(ep) {
    obj.set_prop("entryPoint", @JsRuntime.any(ep))
  }
  if constants is Some(cs) {
    obj.set_prop("constants", constants_to_js_any(cs))
  }
  obj
}

///|
/// Create a `GPUComputePipeline` from typed compute stage options.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createComputePipeline
pub fn GPUDevice::create_compute_pipeline_typed(
  self : GPUDevice,
  label? : String,
  layout? : GPUPipelineLayoutMode = Auto,
  shader~ : GPUShaderModule,
  entry_point? : String,
  constants? : ArrayView[(String, Double)],
) -> GPUComputePipeline raise @JsRuntime.JsError {
  let compute = build_compute_stage(shader, entry_point, constants)
  self.create_compute_pipeline(
    label?=label,
    layout=layout.to_js_any(),
    compute~,
  )
}

///|
/// Create a `GPUComputePipeline` asynchronously from typed compute stage options.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUDevice/createComputePipelineAsync
pub async fn GPUDevice::create_compute_pipeline_async_typed(
  self : GPUDevice,
  label? : String,
  layout? : GPUPipelineLayoutMode = Auto,
  shader~ : GPUShaderModule,
  entry_point? : String,
  constants? : ArrayView[(String, Double)],
) -> GPUComputePipeline raise @JsRuntime.JsError {
  let compute = build_compute_stage(shader, entry_point, constants)
  self.create_compute_pipeline_async(
    label?=label,
    layout=layout.to_js_any(),
    compute~,
  )
}

///|
/// Color attachment descriptor (`GPURenderPassColorAttachment`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCommandEncoder/beginRenderPass
pub struct GPURenderPassColorAttachment {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPURenderPassColorAttachment::as_any(
  self : GPURenderPassColorAttachment,
) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPURenderPassColorAttachment::new(
  view~ : GPUTextureView,
  resolve_target? : GPUTextureView,
  clear_value? : GPUColor,
  load_op~ : GPULoadOp,
  store_op~ : GPUStoreOp,
  depth_slice? : Int,
) -> GPURenderPassColorAttachment {
  let obj = @JsRuntime.from_entries([
    ("view", view.as_any()),
    ("loadOp", @JsRuntime.any(load_op.to_string())),
    ("storeOp", @JsRuntime.any(store_op.to_string())),
  ])
  if resolve_target is Some(rt) {
    obj.set_prop("resolveTarget", rt.as_any())
  }
  if clear_value is Some(cv) {
    obj.set_prop("clearValue", cv.to_js_any())
  }
  if depth_slice is Some(ds) {
    obj.set_prop("depthSlice", @JsRuntime.any(ds))
  }
  { raw: obj }
}

///|
/// Depth-stencil attachment descriptor (`GPURenderPassDepthStencilAttachment`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCommandEncoder/beginRenderPass
pub struct GPURenderPassDepthStencilAttachment {
  priv raw : @JsRuntime.Any
}

///|
pub fn GPURenderPassDepthStencilAttachment::as_any(
  self : GPURenderPassDepthStencilAttachment,
) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn GPURenderPassDepthStencilAttachment::new(
  view~ : GPUTextureView,
  depth_clear_value? : Double,
  depth_load_op? : GPULoadOp,
  depth_store_op? : GPUStoreOp,
  depth_read_only? : Bool,
  stencil_clear_value? : Int,
  stencil_load_op? : GPULoadOp,
  stencil_store_op? : GPUStoreOp,
  stencil_read_only? : Bool,
) -> GPURenderPassDepthStencilAttachment {
  let obj = @JsRuntime.from_entries([("view", view.as_any())])
  if depth_clear_value is Some(v) {
    obj.set_prop("depthClearValue", @JsRuntime.any(v))
  }
  if depth_load_op is Some(op) {
    obj.set_prop("depthLoadOp", @JsRuntime.any(op.to_string()))
  }
  if depth_store_op is Some(op) {
    obj.set_prop("depthStoreOp", @JsRuntime.any(op.to_string()))
  }
  if depth_read_only is Some(ro) {
    obj.set_prop("depthReadOnly", @JsRuntime.any(ro))
  }
  if stencil_clear_value is Some(v) {
    obj.set_prop("stencilClearValue", @JsRuntime.any(v))
  }
  if stencil_load_op is Some(op) {
    obj.set_prop("stencilLoadOp", @JsRuntime.any(op.to_string()))
  }
  if stencil_store_op is Some(op) {
    obj.set_prop("stencilStoreOp", @JsRuntime.any(op.to_string()))
  }
  if stencil_read_only is Some(ro) {
    obj.set_prop("stencilReadOnly", @JsRuntime.any(ro))
  }
  { raw: obj }
}

///|
/// Begin a render pass with typed color and optional depth-stencil attachments.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCommandEncoder/beginRenderPass
pub fn GPUCommandEncoder::begin_render_pass_typed(
  self : GPUCommandEncoder,
  label? : String,
  color_attachments~ : ArrayView[GPURenderPassColorAttachment?],
  depth_stencil_attachment? : GPURenderPassDepthStencilAttachment,
  max_draw_count? : Double,
) -> GPURenderPassEncoder raise @JsRuntime.JsError {
  let raw_colors : Array[@JsRuntime.Any?] = Array(
    capacity=color_attachments.length(),
  )
  for ca in color_attachments {
    match ca {
      Some(c) => raw_colors.push(Some(c.as_any()))
      None => raw_colors.push(None)
    }
  }
  self.begin_render_pass(
    label?=label,
    color_attachments=raw_colors,
    depth_stencil_attachment?=depth_stencil_attachment.map(fn(d) { d.as_any() }),
    max_draw_count?=max_draw_count,
  )
}

///|
/// Encode a buffer-to-texture copy using typed `GPUExtent3D` and optional `GPUOrigin3D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCommandEncoder/copyBufferToTexture
pub fn GPUCommandEncoder::copy_buffer_to_texture_typed(
  self : GPUCommandEncoder,
  buffer~ : GPUBuffer,
  offset? : Double,
  bytes_per_row? : Int,
  rows_per_image? : Int,
  texture~ : GPUTexture,
  mip_level? : Int,
  origin? : GPUOrigin3D,
  aspect? : GPUTextureAspect,
  copy_size~ : GPUExtent3D,
) -> Unit raise @JsRuntime.JsError {
  self.copy_buffer_to_texture(
    offset?=offset,
    bytes_per_row?=bytes_per_row,
    rows_per_image?=rows_per_image,
    buffer~,
    texture~,
    mip_level?=mip_level,
    origin?=origin.map(fn(o) { o.to_js_any() }),
    aspect?=aspect,
    copy_size.to_js_any(),
  )
}

///|
/// Encode a texture-to-buffer copy using typed `GPUExtent3D` and optional `GPUOrigin3D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCommandEncoder/copyTextureToBuffer
pub fn GPUCommandEncoder::copy_texture_to_buffer_typed(
  self : GPUCommandEncoder,
  texture~ : GPUTexture,
  mip_level? : Int,
  origin? : GPUOrigin3D,
  aspect? : GPUTextureAspect,
  buffer~ : GPUBuffer,
  offset? : Double,
  bytes_per_row? : Int,
  rows_per_image? : Int,
  copy_size~ : GPUExtent3D,
) -> Unit raise @JsRuntime.JsError {
  self.copy_texture_to_buffer(
    texture~,
    mip_level?=mip_level,
    origin?=origin.map(fn(o) { o.to_js_any() }),
    aspect?=aspect,
    offset?=offset,
    bytes_per_row?=bytes_per_row,
    rows_per_image?=rows_per_image,
    buffer~,
    copy_size.to_js_any(),
  )
}

///|
/// Encode a texture-to-texture copy using typed `GPUExtent3D` and optional `GPUOrigin3D`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUCommandEncoder/copyTextureToTexture
pub fn GPUCommandEncoder::copy_texture_to_texture_typed(
  self : GPUCommandEncoder,
  source~ : GPUTexture,
  source_mip_level? : Int,
  source_origin? : GPUOrigin3D,
  source_aspect? : GPUTextureAspect,
  destination~ : GPUTexture,
  destination_mip_level? : Int,
  destination_origin? : GPUOrigin3D,
  destination_aspect? : GPUTextureAspect,
  copy_size~ : GPUExtent3D,
) -> Unit raise @JsRuntime.JsError {
  self.copy_texture_to_texture(
    texture=source,
    mip_level?=source_mip_level,
    origin?=source_origin.map(fn(o) { o.to_js_any() }),
    aspect?=source_aspect,
    destination_texture=destination,
    destination_mip_level?=destination_mip_level,
    destination_origin?=destination_origin.map(fn(o) { o.to_js_any() }),
    destination_aspect?=destination_aspect,
    copy_size.to_js_any(),
  )
}

///|
/// Set the blend constant color from a typed `GPUColor`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPURenderPassEncoder/setBlendConstant
pub fn GPURenderPassEncoder::set_blend_constant_color(
  self : GPURenderPassEncoder,
  color : GPUColor,
) -> Unit raise @JsRuntime.JsError {
  self.set_blend_constant(color.to_js_any())
}

///|
/// Copy a mapped `GPUBuffer` range into an immutable MoonBit `Bytes` value
/// that remains valid after `unmap()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUBuffer/getMappedRange
pub fn GPUBuffer::get_mapped_range_bytes(
  self : GPUBuffer,
  offset? : Int,
  size? : Int,
) -> Bytes raise @JsRuntime.JsError {
  let mapped = self.get_mapped_range(
    offset?=offset.map(fn(v) { v.to_double() }),
    size?=size.map(fn(v) { v.to_double() }),
  )
  @JsRuntime.bytes_from_fixed_array(mapped)
}

///|
/// Write `data` into the mapped range of this `GPUBuffer` at `[offset, offset + size)`.
/// Raises `JsError` (`RangeError`) on invalid offsets or lengths exceeding the mapped range.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUBuffer/getMappedRange
pub fn GPUBuffer::write_mapped_range(
  self : GPUBuffer,
  data : Bytes,
  offset? : Int,
  size? : Int,
) -> Unit raise @JsRuntime.JsError {
  if offset is Some(o) && o < 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "Mapped range offset must be non-negative",
    )
  }
  let n = match size {
    Some(s) => {
      if s < 0 || s > data.length() {
        raise @JsRuntime.JsError::new(
          "RangeError",
          "Mapped range write size (\{s}) out of bounds for data length \{data.length()}",
        )
      }
      s
    }
    None => data.length()
  }
  let mapped = self.get_mapped_range(
    offset?=offset.map(fn(v) { v.to_double() }),
    size?=size.map(fn(v) { v.to_double() }),
  )
  if n > mapped.length() {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "Mapped range write size (\{n}) exceeds mapped length (\{mapped.length()})",
    )
  }
  for i in 0..<n {
    mapped[i] = data[i]
  }
}

///|
/// Map this `GPUBuffer` for reading (`MAP_MODE_READ`), copy `[offset, offset + size)`
/// into an immutable `Bytes`, and unmap the buffer cleanly.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUBuffer/mapAsync
pub async fn GPUBuffer::read_mapped_bytes(
  self : GPUBuffer,
  offset? : Int,
  size? : Int,
) -> Bytes raise @JsRuntime.JsError {
  self.map_async(
    MAP_MODE_READ,
    offset?=offset.map(fn(v) { v.to_double() }),
    size?=size.map(fn(v) { v.to_double() }),
  )
  errdefer {
    self.unmap() catch {
      _ => ()
    }
  }
  let out = self.get_mapped_range_bytes(offset?=offset, size?=size)
  self.unmap()
  out
}

///|
/// Submit a single `GPUCommandBuffer` to this queue.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUQueue/submit
pub fn GPUQueue::submit_one(
  self : GPUQueue,
  command_buffer : GPUCommandBuffer,
) -> Unit raise @JsRuntime.JsError {
  self.submit([command_buffer])
}

///|
/// Write `Bytes` into `buffer` at `buffer_offset`, validating bounds before calling
/// `GPUQueue.prototype.writeBuffer()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUQueue/writeBuffer
pub fn GPUQueue::write_buffer_bytes(
  self : GPUQueue,
  buffer : GPUBuffer,
  buffer_offset : Double,
  data : Bytes,
  data_offset? : Int,
  size? : Int,
) -> Unit raise @JsRuntime.JsError {
  if buffer_offset < 0.0 || buffer_offset.is_nan() {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "buffer_offset must be non-negative",
    )
  }
  let off = match data_offset {
    Some(o) => {
      if o < 0 || o > data.length() {
        raise @JsRuntime.JsError::new(
          "RangeError",
          "data_offset (\{o}) out of bounds for data length \{data.length()}",
        )
      }
      o
    }
    None => 0
  }
  if size is Some(s) {
    if s < 0 || off.to_int64() + s.to_int64() > data.length().to_int64() {
      raise @JsRuntime.JsError::new(
        "RangeError",
        "write_buffer_bytes slice (\{off} + \{s}) exceeds data length \{data.length()}",
      )
    }
  }
  self.write_buffer(
    buffer,
    buffer_offset,
    data,
    data_offset?=data_offset.map(fn(v) { v.to_double() }),
    size?=size.map(fn(v) { v.to_double() }),
  )
}

///|
/// Write raw pixel/texel `Bytes` into `texture` via `GPUQueue.prototype.writeTexture()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/GPUQueue/writeTexture
pub fn GPUQueue::write_texture_bytes(
  self : GPUQueue,
  texture~ : GPUTexture,
  data~ : Bytes,
  width~ : Int,
  height~ : Int,
  depth_or_array_layers? : Int = 1,
  bytes_per_row~ : Int,
  rows_per_image? : Int,
  data_offset? : Int,
  mip_level? : Int,
  origin? : GPUOrigin3D,
  aspect? : GPUTextureAspect,
) -> Unit raise @JsRuntime.JsError {
  if width <= 0 || height <= 0 || depth_or_array_layers <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "write_texture_bytes dimensions must be positive",
    )
  }
  if bytes_per_row <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "bytes_per_row must be positive",
    )
  }
  if data_offset is Some(o) && (o < 0 || o > data.length()) {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "data_offset (\{o}) out of bounds for data length \{data.length()}",
    )
  }
  let size = GPUExtent3D::new(width~, height~, depth_or_array_layers~).to_js_any()
  self.write_texture(
    texture~,
    mip_level?=mip_level,
    origin?=origin.map(fn(o) { o.to_js_any() }),
    aspect?=aspect,
    data,
    offset?=data_offset.map(fn(v) { v.to_double() }),
    bytes_per_row~,
    rows_per_image?=rows_per_image,
    size,
  )
}

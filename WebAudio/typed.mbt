///|
fn read_finite_double(obj : @JsRuntime.Any, key : String) -> Double {
  let v = obj.get_prop(key)
  if @JsRuntime.js_typeof(v) == "number" {
    let d : Double = v.cast()
    if d - d == 0.0 {
      d
    } else {
      0.0
    }
  } else {
    0.0
  }
}

///|
fn read_finite_double_opt(obj : @JsRuntime.Any, key : String) -> Double? {
  let v = obj.get_prop(key)
  if @JsRuntime.js_typeof(v) == "number" {
    let d : Double = v.cast()
    if d - d == 0.0 {
      Some(d)
    } else {
      None
    }
  } else {
    None
  }
}

///|
fn new_float32_array(
  len : Int,
) -> @ArrayBuffer.Float32Array raise @JsRuntime.JsError {
  if len < 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "Float32Array length must be non-negative",
    )
  }
  @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      let cls = @JsRuntime.global_this()["Float32Array"]
      @JsRuntime.js_new(cls, [@JsRuntime.any(len)])
    }),
  )
}

///|
fn float32_array_from_doubles(
  src : FixedArray[Double],
) -> @ArrayBuffer.Float32Array raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      let cls = @JsRuntime.global_this()["Float32Array"]
      @JsRuntime.js_new(cls, [@JsRuntime.any(src)])
    }),
  )
}

///|
fn float32_array_from_floats(
  src : FixedArray[Float],
) -> @ArrayBuffer.Float32Array raise @JsRuntime.JsError {
  let len = src.length()
  let arr = new_float32_array(len)
  let raw = arr.as_any()
  for i in 0..<len {
    raw.set(i.to_string(), @JsRuntime.any(src[i].to_double()))
  }
  arr
}

///|
fn js_array_length(raw : @JsRuntime.Any) -> Int {
  let len_any = raw.get_prop("length")
  if @JsRuntime.js_typeof(len_any) == "number" {
    let n : Int = len_any.cast()
    if n > 0 {
      n
    } else {
      0
    }
  } else {
    0
  }
}

///|
fn copy_f32_to_doubles(raw : @JsRuntime.Any, dst : FixedArray[Double]) -> Unit {
  let src_len = js_array_length(raw)
  let n = if src_len < dst.length() { src_len } else { dst.length() }
  for i in 0..<n {
    let v : Double = raw.get_index(i).cast()
    dst[i] = v
  }
}

///|
fn copy_f32_to_floats(raw : @JsRuntime.Any, dst : FixedArray[Float]) -> Unit {
  let src_len = js_array_length(raw)
  let n = if src_len < dst.length() { src_len } else { dst.length() }
  for i in 0..<n {
    let v : Double = raw.get_index(i).cast()
    dst[i] = Float::from_double(v)
  }
}

///|
fn read_f32_as_doubles(raw : @JsRuntime.Any) -> FixedArray[Double] {
  let n = js_array_length(raw)
  FixedArray::makei(n, fn(i) { raw.get_index(i).cast() })
}

///|
fn read_f32_as_floats(raw : @JsRuntime.Any) -> FixedArray[Float] {
  let n = js_array_length(raw)
  FixedArray::makei(n, fn(i) { Float::from_double(raw.get_index(i).cast()) })
}

///|
/// Playback state of an `AudioContext` / `BaseAudioContext` / `OfflineAudioContext`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/state
#derive(Eq)
pub(all) enum AudioContextState {
  Suspended
  Running
  Closed
  Interrupted
  Unknown(String)
}

///|
pub extend AudioContextState with Eq::{equal, not_equal}

///|
pub fn AudioContextState::from_string(state : String) -> AudioContextState {
  match state {
    "suspended" => Suspended
    "running" => Running
    "closed" => Closed
    "interrupted" => Interrupted
    other => Unknown(other)
  }
}

///|
pub fn AudioContextState::to_string(self : AudioContextState) -> String {
  match self {
    Suspended => "suspended"
    Running => "running"
    Closed => "closed"
    Interrupted => "interrupted"
    Unknown(s) => s
  }
}

///|
/// Latency category or custom seconds hint for `AudioContextOptions`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/AudioContext
#derive(Eq)
pub(all) enum AudioContextLatencyHint {
  Interactive
  Balanced
  Playback
  Seconds(Double)
}

///|
pub extend AudioContextLatencyHint with Eq::{equal, not_equal}

///|
pub fn AudioContextLatencyHint::to_js_any(
  self : AudioContextLatencyHint,
) -> @JsRuntime.Any {
  match self {
    Interactive => @JsRuntime.any("interactive")
    Balanced => @JsRuntime.any("balanced")
    Playback => @JsRuntime.any("playback")
    Seconds(s) => @JsRuntime.any(s)
  }
}

///|
/// Typed options dictionary for `AudioContext::new_with_options`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/AudioContext
#derive(Eq)
pub(all) struct AudioContextOptions {
  latency_hint : AudioContextLatencyHint?
  sample_rate : Double?
  sink_id : String?
  render_size_hint : String?
}

///|
pub extend AudioContextOptions with Eq::{equal, not_equal}

///|
pub fn AudioContextOptions::new(
  latency_hint? : AudioContextLatencyHint,
  sample_rate? : Double,
  sink_id? : String,
  render_size_hint? : String,
) -> AudioContextOptions {
  { latency_hint, sample_rate, sink_id, render_size_hint }
}

///|
/// Typed options dictionary for `OfflineAudioContext::new_with_options`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OfflineAudioContext/OfflineAudioContext
#derive(Eq)
pub(all) struct OfflineAudioContextOptions {
  number_of_channels : Int
  length : Int
  sample_rate : Double
}

///|
pub extend OfflineAudioContextOptions with Eq::{equal, not_equal}

///|
pub fn OfflineAudioContextOptions::new(
  number_of_channels? : Int = 1,
  length~ : Int,
  sample_rate~ : Double,
) -> OfflineAudioContextOptions {
  { number_of_channels, length, sample_rate }
}

///|
/// Output timestamp snapshot returned by `AudioContext::output_timestamp()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/getOutputTimestamp
#derive(Eq)
pub(all) struct AudioTimestamp {
  context_time : Double
  performance_time : Double
}

///|
pub extend AudioTimestamp with Eq::{equal, not_equal}

///|
/// Waveform type of an `OscillatorNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OscillatorNode/type
#derive(Eq)
pub(all) enum OscillatorType {
  Sine
  Square
  Sawtooth
  Triangle
  Custom
}

///|
pub extend OscillatorType with Eq::{equal, not_equal}

///|
pub fn OscillatorType::from_string(kind : String) -> OscillatorType? {
  match kind {
    "sine" => Some(Sine)
    "square" => Some(Square)
    "sawtooth" => Some(Sawtooth)
    "triangle" => Some(Triangle)
    "custom" => Some(Custom)
    _ => None
  }
}

///|
pub fn OscillatorType::to_string(self : OscillatorType) -> String {
  match self {
    Sine => "sine"
    Square => "square"
    Sawtooth => "sawtooth"
    Triangle => "triangle"
    Custom => "custom"
  }
}

///|
/// Filter algorithm of a `BiquadFilterNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BiquadFilterNode/type
#derive(Eq)
pub(all) enum BiquadFilterType {
  Lowpass
  Highpass
  Bandpass
  Lowshelf
  Highshelf
  Peaking
  Notch
  Allpass
}

///|
pub extend BiquadFilterType with Eq::{equal, not_equal}

///|
pub fn BiquadFilterType::from_string(kind : String) -> BiquadFilterType? {
  match kind {
    "lowpass" => Some(Lowpass)
    "highpass" => Some(Highpass)
    "bandpass" => Some(Bandpass)
    "lowshelf" => Some(Lowshelf)
    "highshelf" => Some(Highshelf)
    "peaking" => Some(Peaking)
    "notch" => Some(Notch)
    "allpass" => Some(Allpass)
    _ => None
  }
}

///|
pub fn BiquadFilterType::to_string(self : BiquadFilterType) -> String {
  match self {
    Lowpass => "lowpass"
    Highpass => "highpass"
    Bandpass => "bandpass"
    Lowshelf => "lowshelf"
    Highshelf => "highshelf"
    Peaking => "peaking"
    Notch => "notch"
    Allpass => "allpass"
  }
}

///|
/// Automation rate of an `AudioParam`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioParam/automationRate
#derive(Eq)
pub(all) enum AutomationRate {
  ARate
  KRate
}

///|
pub extend AutomationRate with Eq::{equal, not_equal}

///|
pub fn AutomationRate::from_string(rate : String) -> AutomationRate? {
  match rate {
    "a-rate" => Some(ARate)
    "k-rate" => Some(KRate)
    _ => None
  }
}

///|
pub fn AutomationRate::to_string(self : AutomationRate) -> String {
  match self {
    ARate => "a-rate"
    KRate => "k-rate"
  }
}

///|
/// Create an `AudioContext` from a typed `AudioContextOptions` dictionary.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/AudioContext
pub fn AudioContext::new_with_options(
  options : AudioContextOptions,
) -> AudioContext raise @JsRuntime.JsError {
  require_available()
  let latency_hint = match options.latency_hint {
    Some(h) => Some(h.to_js_any())
    None => None
  }
  let sink_id = match options.sink_id {
    Some(s) => Some(@JsRuntime.any(s))
    None => None
  }
  let render_size_hint = match options.render_size_hint {
    Some(r) => Some(@JsRuntime.any(r))
    None => None
  }
  AudioContext::new(
    latency_hint?=latency_hint,
    sample_rate?=options.sample_rate,
    sink_id?=sink_id,
    render_size_hint?=render_size_hint,
  )
}

///|
/// Read `state` as a typed `AudioContextState`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/state
pub fn BaseAudioContext::state_enum(
  self : BaseAudioContext,
) -> AudioContextState {
  AudioContextState::from_string(self.state())
}

///|
/// Read `state` as a typed `AudioContextState`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/state
pub fn AudioContext::state_enum(self : AudioContext) -> AudioContextState {
  AudioContextState::from_string(self.state())
}

///|
/// Read `state` as a typed `AudioContextState`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/state
pub fn OfflineAudioContext::state_enum(
  self : OfflineAudioContext,
) -> AudioContextState {
  AudioContextState::from_string(self.state())
}

///|
/// Read `baseLatency` safely as `Double?` (`None` if missing or non-finite).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/baseLatency
pub fn AudioContext::base_latency_opt(self : AudioContext) -> Double? {
  read_finite_double_opt(self.as_any(), "baseLatency")
}

///|
/// Read `outputLatency` safely as `Double?` (`None` if missing or non-finite).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/outputLatency
pub fn AudioContext::output_latency_opt(self : AudioContext) -> Double? {
  read_finite_double_opt(self.as_any(), "outputLatency")
}

///|
/// Read `getOutputTimestamp()` as a typed `AudioTimestamp`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/getOutputTimestamp
pub fn AudioContext::output_timestamp(
  self : AudioContext,
) -> AudioTimestamp raise @JsRuntime.JsError {
  let raw = self.get_output_timestamp()
  {
    context_time: read_finite_double(raw, "contextTime"),
    performance_time: read_finite_double(raw, "performanceTime"),
  }
}

///|
/// Set the audio output device by device ID string (`setSinkId(sinkId)`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/setSinkId
pub async fn AudioContext::set_sink_id_string(
  self : AudioContext,
  sink_id : String,
) -> Unit raise @JsRuntime.JsError {
  self.set_sink_id(@JsRuntime.any(sink_id))
}

///|
/// Route audio output to a silent/null sink (`setSinkId({ type: "none" })`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioContext/setSinkId
pub async fn AudioContext::set_sink_id_none(
  self : AudioContext,
) -> Unit raise @JsRuntime.JsError {
  let opts = @JsRuntime.from_entries([("type", @JsRuntime.any("none"))])
  self.set_sink_id(opts)
}

///|
fn decode_audio_bytes_promise(
  ctx : @JsRuntime.Any,
  audio_data : Bytes,
) -> @JsRuntime.Promise[AudioBuffer] raise @JsRuntime.JsError {
  let ab = @JsRuntime.bytes_to_array_buffer(audio_data)
  @JsRuntime.from_any(ctx.call_method("decodeAudioData", [ab]))
}

///|
fn decode_audio_ab_promise(
  ctx : @JsRuntime.Any,
  audio_data : @ArrayBuffer.ArrayBuffer,
) -> @JsRuntime.Promise[AudioBuffer] raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    ctx.call_method("decodeAudioData", [audio_data.as_any()]),
  )
}

///|
/// Safely decode encoded audio `Bytes` by copying into a fresh JS `ArrayBuffer`
/// before calling `decodeAudioData`, keeping the MoonBit `Bytes` immutable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/decodeAudioData
pub async fn BaseAudioContext::decode_audio_bytes(
  self : BaseAudioContext,
  audio_data : Bytes,
) -> AudioBuffer raise @JsRuntime.JsError {
  decode_audio_bytes_promise(self.as_any(), audio_data).wait()
}

///|
/// Safely decode encoded audio `Bytes` by copying into a fresh JS `ArrayBuffer`
/// before calling `decodeAudioData`, keeping the MoonBit `Bytes` immutable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/decodeAudioData
pub async fn AudioContext::decode_audio_bytes(
  self : AudioContext,
  audio_data : Bytes,
) -> AudioBuffer raise @JsRuntime.JsError {
  decode_audio_bytes_promise(self.as_any(), audio_data).wait()
}

///|
/// Safely decode encoded audio `Bytes` by copying into a fresh JS `ArrayBuffer`
/// before calling `decodeAudioData`, keeping the MoonBit `Bytes` immutable.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/decodeAudioData
pub async fn OfflineAudioContext::decode_audio_bytes(
  self : OfflineAudioContext,
  audio_data : Bytes,
) -> AudioBuffer raise @JsRuntime.JsError {
  decode_audio_bytes_promise(self.as_any(), audio_data).wait()
}

///|
/// Decode an `@ArrayBuffer.ArrayBuffer` via `decodeAudioData()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/decodeAudioData
pub async fn BaseAudioContext::decode_audio_array_buffer(
  self : BaseAudioContext,
  audio_data : @ArrayBuffer.ArrayBuffer,
) -> AudioBuffer raise @JsRuntime.JsError {
  decode_audio_ab_promise(self.as_any(), audio_data).wait()
}

///|
/// Decode an `@ArrayBuffer.ArrayBuffer` via `decodeAudioData()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/decodeAudioData
pub async fn AudioContext::decode_audio_array_buffer(
  self : AudioContext,
  audio_data : @ArrayBuffer.ArrayBuffer,
) -> AudioBuffer raise @JsRuntime.JsError {
  decode_audio_ab_promise(self.as_any(), audio_data).wait()
}

///|
/// Decode an `@ArrayBuffer.ArrayBuffer` via `decodeAudioData()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/decodeAudioData
pub async fn OfflineAudioContext::decode_audio_array_buffer(
  self : OfflineAudioContext,
  audio_data : @ArrayBuffer.ArrayBuffer,
) -> AudioBuffer raise @JsRuntime.JsError {
  decode_audio_ab_promise(self.as_any(), audio_data).wait()
}

///|
fn validate_offline_params(
  number_of_channels : Int,
  length : Int,
  sample_rate : Double,
) -> Unit raise @JsRuntime.JsError {
  if number_of_channels <= 0 ||
    length <= 0 ||
    sample_rate <= 0.0 ||
    sample_rate - sample_rate != 0.0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "OfflineAudioContext parameters must be positive",
    )
  }
}

///|
/// Create an `OfflineAudioContext` with validated positional parameters.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OfflineAudioContext/OfflineAudioContext
pub fn OfflineAudioContext::create(
  number_of_channels : Int,
  length : Int,
  sample_rate : Double,
) -> OfflineAudioContext raise @JsRuntime.JsError {
  require_available()
  validate_offline_params(number_of_channels, length, sample_rate)
  OfflineAudioContext::from_int(number_of_channels, length, sample_rate)
}

///|
/// Create an `OfflineAudioContext` from a typed `OfflineAudioContextOptions`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OfflineAudioContext/OfflineAudioContext
pub fn OfflineAudioContext::new_with_options(
  options : OfflineAudioContextOptions,
) -> OfflineAudioContext raise @JsRuntime.JsError {
  require_available()
  validate_offline_params(
    options.number_of_channels,
    options.length,
    options.sample_rate,
  )
  OfflineAudioContext::new(
    number_of_channels=options.number_of_channels,
    length=options.length,
    sample_rate=options.sample_rate,
  )
}

///|
/// Start offline rendering and return the raw `@JsRuntime.Promise[AudioBuffer]`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OfflineAudioContext/startRendering
pub fn OfflineAudioContext::start_rendering_promise(
  self : OfflineAudioContext,
  chunk_size? : Int,
) -> @JsRuntime.Promise[AudioBuffer] raise @JsRuntime.JsError {
  let args : Array[@JsRuntime.Any] = match chunk_size {
    Some(cs) => [@JsRuntime.any(cs)]
    None => []
  }
  @JsRuntime.from_any(self.as_any().call_method("startRendering", args))
}

///|
/// Subscribe to `statechange` events on this `BaseAudioContext`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/statechange_event
pub fn BaseAudioContext::on_state_change(
  self : BaseAudioContext,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("statechange", handler)
}

///|
/// Subscribe to `statechange` events on this `AudioContext`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/statechange_event
pub fn AudioContext::on_state_change(
  self : AudioContext,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("statechange", handler)
}

///|
/// Subscribe to `statechange` events on this `OfflineAudioContext`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/statechange_event
pub fn OfflineAudioContext::on_state_change(
  self : OfflineAudioContext,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("statechange", handler)
}

///|
/// Subscribe to `complete` events on this `OfflineAudioContext`, extracting
/// `event.renderedBuffer` safely as `AudioBuffer?`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OfflineAudioContext/complete_event
pub fn OfflineAudioContext::on_complete(
  self : OfflineAudioContext,
  handler : (AudioBuffer?) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("complete", fn(ev) {
    let buf : AudioBuffer? = @JsRuntime.identity_option(
      ev.as_any().get_prop("renderedBuffer"),
    )
    handler(buf)
  })
}

///|
/// Subscribe to `ended` events on this `AudioScheduledSourceNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioScheduledSourceNode/ended_event
pub fn AudioScheduledSourceNode::on_ended(
  self : AudioScheduledSourceNode,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("ended", handler)
}

///|
/// Subscribe to `ended` events on this `AudioBufferSourceNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioScheduledSourceNode/ended_event
pub fn AudioBufferSourceNode::on_ended(
  self : AudioBufferSourceNode,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("ended", handler)
}

///|
/// Subscribe to `ended` events on this `OscillatorNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioScheduledSourceNode/ended_event
pub fn OscillatorNode::on_ended(
  self : OscillatorNode,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("ended", handler)
}

///|
/// Connect any `IsAudioNode` source to any `IsAudioNode` destination and
/// return `dst` with its concrete type preserved for fluent chaining.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioNode/connect
pub fn[Src : IsAudioNode, Dst : IsAudioNode] connect_nodes(
  src : Src,
  dst : Dst,
  output? : Int,
  input? : Int,
) -> Dst raise @JsRuntime.JsError {
  ignore(src.as_audio_node().connect(dst.as_audio_node(), output?, input?))
  dst
}

///|
/// Connect any `IsAudioNode` source to an `AudioParam`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioNode/connect
pub fn[Src : IsAudioNode] connect_param(
  src : Src,
  dst : AudioParam,
  output? : Int,
) -> Unit raise @JsRuntime.JsError {
  src.as_audio_node().connect_audio_param(dst, output?)
}

///|
/// Connect this `AudioNode` to any `IsAudioNode` destination, returning `dst`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioNode/connect
pub fn[T : IsAudioNode] AudioNode::connect_to(
  self : AudioNode,
  dst : T,
  output? : Int,
  input? : Int,
) -> T raise @JsRuntime.JsError {
  ignore(self.connect(dst.as_audio_node(), output?, input?))
  dst
}

///|
/// Disconnect this `AudioNode` from a specific `IsAudioNode` destination.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioNode/disconnect
pub fn[T : IsAudioNode] AudioNode::disconnect_from(
  self : AudioNode,
  dst : T,
) -> Unit raise @JsRuntime.JsError {
  self.disconnect_audio_node(dst.as_audio_node())
}

///|
/// Read the waveform type of this `OscillatorNode` as `OscillatorType?`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OscillatorNode/type
pub fn OscillatorNode::oscillator_type(
  self : OscillatorNode,
) -> OscillatorType? {
  OscillatorType::from_string(self.type_())
}

///|
/// Set the waveform type of this `OscillatorNode` from a typed `OscillatorType`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OscillatorNode/type
pub fn OscillatorNode::set_oscillator_type(
  self : OscillatorNode,
  kind : OscillatorType,
) -> Unit {
  self.set_type_(kind.to_string())
}

///|
/// Read the filter algorithm of this `BiquadFilterNode` as `BiquadFilterType?`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BiquadFilterNode/type
pub fn BiquadFilterNode::filter_type(
  self : BiquadFilterNode,
) -> BiquadFilterType? {
  BiquadFilterType::from_string(self.type_())
}

///|
/// Set the filter algorithm of this `BiquadFilterNode` from `BiquadFilterType`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BiquadFilterNode/type
pub fn BiquadFilterNode::set_filter_type(
  self : BiquadFilterNode,
  kind : BiquadFilterType,
) -> Unit {
  self.set_type_(kind.to_string())
}

///|
/// Compute the filter's frequency response using typed `Float32Array` buffers.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BiquadFilterNode/getFrequencyResponse
pub fn BiquadFilterNode::get_frequency_response_f32(
  self : BiquadFilterNode,
  frequency_hz : @ArrayBuffer.Float32Array,
  mag_response : @ArrayBuffer.Float32Array,
  phase_response : @ArrayBuffer.Float32Array,
) -> Unit raise @JsRuntime.JsError {
  self.get_frequency_response(
    frequency_hz.as_any(),
    mag_response.as_any(),
    phase_response.as_any(),
  )
}

///|
/// Compute the filter's frequency response into `mag_response` and `phase_response`.
/// Raises `JsError` (`RangeError`) when array lengths do not match.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BiquadFilterNode/getFrequencyResponse
pub fn BiquadFilterNode::get_frequency_response_doubles(
  self : BiquadFilterNode,
  frequency_hz : FixedArray[Double],
  mag_response : FixedArray[Double],
  phase_response : FixedArray[Double],
) -> Unit raise @JsRuntime.JsError {
  let n = frequency_hz.length()
  if mag_response.length() != n || phase_response.length() != n {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "get_frequency_response_doubles requires equal-length arrays",
    )
  }
  let freq_f32 = float32_array_from_doubles(frequency_hz)
  let mag_f32 = new_float32_array(n)
  let phase_f32 = new_float32_array(n)
  self.get_frequency_response_f32(freq_f32, mag_f32, phase_f32)
  copy_f32_to_doubles(mag_f32.as_any(), mag_response)
  copy_f32_to_doubles(phase_f32.as_any(), phase_response)
}

///|
/// Read `automationRate` as `AutomationRate?`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioParam/automationRate
pub fn AudioParam::automation_rate_enum(self : AudioParam) -> AutomationRate? {
  AutomationRate::from_string(self.automation_rate())
}

///|
/// Set `automationRate` from a typed `AutomationRate`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioParam/automationRate
pub fn AudioParam::set_automation_rate_enum(
  self : AudioParam,
  rate : AutomationRate,
) -> Unit {
  self.set_automation_rate(rate.to_string())
}

///|
/// Schedule a value curve from a `@ArrayBuffer.Float32Array`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioParam/setValueCurveAtTime
pub fn AudioParam::set_value_curve_f32(
  self : AudioParam,
  values : @ArrayBuffer.Float32Array,
  start_time : Double,
  duration : Double,
) -> AudioParam raise @JsRuntime.JsError {
  @JsRuntime.from_any(
    self.as_any().call_method("setValueCurveAtTime", [
      values.as_any(),
      @JsRuntime.any(start_time),
      @JsRuntime.any(duration),
    ]),
  )
}

///|
/// Schedule a value curve from `FixedArray[Float]`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioParam/setValueCurveAtTime
pub fn AudioParam::set_value_curve_floats(
  self : AudioParam,
  values : FixedArray[Float],
  start_time : Double,
  duration : Double,
) -> AudioParam raise @JsRuntime.JsError {
  let f32 = float32_array_from_floats(values)
  self.set_value_curve_f32(f32, start_time, duration)
}

///|
/// Set or clear (`None` -> `null`) the `AudioBuffer` on an `AudioBufferSourceNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBufferSourceNode/buffer
pub fn AudioBufferSourceNode::set_buffer_opt(
  self : AudioBufferSourceNode,
  buffer : AudioBuffer?,
) -> Unit {
  self.as_any().set_prop("buffer", @JsRuntime.from_option(buffer))
}

///|
/// Idiomatic alias for `AudioBufferSourceNode::loop_`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBufferSourceNode/loop
pub fn AudioBufferSourceNode::is_looping(self : AudioBufferSourceNode) -> Bool {
  self.loop_()
}

///|
/// Idiomatic alias for `AudioBufferSourceNode::set_loop_`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBufferSourceNode/loop
pub fn AudioBufferSourceNode::set_looping(
  self : AudioBufferSourceNode,
  enabled : Bool,
) -> Unit {
  self.set_loop_(enabled)
}

///|
/// Configure looping and optional loop bounds (`loopStart` / `loopEnd`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBufferSourceNode/loop
pub fn AudioBufferSourceNode::configure_loop(
  self : AudioBufferSourceNode,
  enabled : Bool,
  start? : Double,
  end? : Double,
) -> Unit {
  self.set_loop_(enabled)
  if start is Some(s) {
    self.set_loop_start(s)
  }
  if end is Some(e) {
    self.set_loop_end(e)
  }
}

///|
/// Set or clear (`None` -> `null`) the impulse-response `AudioBuffer` on a `ConvolverNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ConvolverNode/buffer
pub fn ConvolverNode::set_buffer_opt(
  self : ConvolverNode,
  buffer : AudioBuffer?,
) -> Unit {
  self.as_any().set_prop("buffer", @JsRuntime.from_option(buffer))
}

///|
/// Typed `getChannelData(channel)` returning `@ArrayBuffer.Float32Array`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/getChannelData
pub fn AudioBuffer::get_channel_float32(
  self : AudioBuffer,
  channel : Int,
) -> @ArrayBuffer.Float32Array raise @JsRuntime.JsError {
  @JsRuntime.from_any(self.get_channel_data(channel).as_any())
}

///|
/// Typed `copyFromChannel` writing directly into an `@ArrayBuffer.Float32Array`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/copyFromChannel
pub fn AudioBuffer::copy_from_channel_float32(
  self : AudioBuffer,
  destination : @ArrayBuffer.Float32Array,
  channel_number : Int,
  buffer_offset? : Int,
) -> Unit raise @JsRuntime.JsError {
  self.copy_from_channel(
    destination.as_any(),
    channel_number,
    buffer_offset?,
  )
}

///|
/// Typed `copyToChannel` reading directly from an `@ArrayBuffer.Float32Array`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/copyToChannel
pub fn AudioBuffer::copy_to_channel_float32(
  self : AudioBuffer,
  source : @ArrayBuffer.Float32Array,
  channel_number : Int,
  buffer_offset? : Int,
) -> Unit raise @JsRuntime.JsError {
  self.copy_to_channel(source.as_any(), channel_number, buffer_offset?)
}

///|
/// Read a channel's samples into a new `FixedArray[Double]`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/getChannelData
pub fn AudioBuffer::get_channel_doubles(
  self : AudioBuffer,
  channel : Int,
) -> FixedArray[Double] raise @JsRuntime.JsError {
  read_f32_as_doubles(self.get_channel_data(channel))
}

///|
/// Copy samples from `channel_number` into `destination` (`FixedArray[Double]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/copyFromChannel
pub fn AudioBuffer::copy_from_channel_doubles(
  self : AudioBuffer,
  destination : FixedArray[Double],
  channel_number : Int,
  buffer_offset? : Int,
) -> Unit raise @JsRuntime.JsError {
  let tmp = new_float32_array(destination.length())
  self.copy_from_channel_float32(tmp, channel_number, buffer_offset?)
  copy_f32_to_doubles(tmp.as_any(), destination)
}

///|
/// Copy samples from `source` (`FixedArray[Double]`) into `channel_number`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/copyToChannel
pub fn AudioBuffer::copy_to_channel_doubles(
  self : AudioBuffer,
  source : FixedArray[Double],
  channel_number : Int,
  buffer_offset? : Int,
) -> Unit raise @JsRuntime.JsError {
  let tmp = float32_array_from_doubles(source)
  self.copy_to_channel_float32(tmp, channel_number, buffer_offset?)
}

///|
/// Read a channel's samples into a new `FixedArray[Float]`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/getChannelData
pub fn AudioBuffer::get_channel_floats(
  self : AudioBuffer,
  channel : Int,
) -> FixedArray[Float] raise @JsRuntime.JsError {
  read_f32_as_floats(self.get_channel_data(channel))
}

///|
/// Copy samples from `channel_number` into `destination` (`FixedArray[Float]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/copyFromChannel
pub fn AudioBuffer::copy_from_channel_floats(
  self : AudioBuffer,
  destination : FixedArray[Float],
  channel_number : Int,
  buffer_offset? : Int,
) -> Unit raise @JsRuntime.JsError {
  let tmp = new_float32_array(destination.length())
  self.copy_from_channel_float32(tmp, channel_number, buffer_offset?)
  copy_f32_to_floats(tmp.as_any(), destination)
}

///|
/// Copy samples from `source` (`FixedArray[Float]`) into `channel_number`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioBuffer/copyToChannel
pub fn AudioBuffer::copy_to_channel_floats(
  self : AudioBuffer,
  source : FixedArray[Float],
  channel_number : Int,
  buffer_offset? : Int,
) -> Unit raise @JsRuntime.JsError {
  let tmp = float32_array_from_floats(source)
  self.copy_to_channel_float32(tmp, channel_number, buffer_offset?)
}

///|
/// Typed `getFloatFrequencyData` writing directly into an `@ArrayBuffer.Float32Array`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatFrequencyData
pub fn AnalyserNode::get_float_frequency_data_f32(
  self : AnalyserNode,
  array : @ArrayBuffer.Float32Array,
) -> Unit raise @JsRuntime.JsError {
  self.get_float_frequency_data(array.as_any())
}

///|
/// Typed `getFloatTimeDomainData` writing directly into an `@ArrayBuffer.Float32Array`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatTimeDomainData
pub fn AnalyserNode::get_float_time_domain_data_f32(
  self : AnalyserNode,
  array : @ArrayBuffer.Float32Array,
) -> Unit raise @JsRuntime.JsError {
  self.get_float_time_domain_data(array.as_any())
}

///|
/// Read frequency data into `destination` (`FixedArray[Double]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatFrequencyData
pub fn AnalyserNode::get_float_frequency_data_doubles(
  self : AnalyserNode,
  destination : FixedArray[Double],
) -> Unit raise @JsRuntime.JsError {
  let tmp = new_float32_array(destination.length())
  self.get_float_frequency_data_f32(tmp)
  copy_f32_to_doubles(tmp.as_any(), destination)
}

///|
/// Read time-domain data into `destination` (`FixedArray[Double]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatTimeDomainData
pub fn AnalyserNode::get_float_time_domain_data_doubles(
  self : AnalyserNode,
  destination : FixedArray[Double],
) -> Unit raise @JsRuntime.JsError {
  let tmp = new_float32_array(destination.length())
  self.get_float_time_domain_data_f32(tmp)
  copy_f32_to_doubles(tmp.as_any(), destination)
}

///|
/// Read frequency data into `destination` (`FixedArray[Float]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatFrequencyData
pub fn AnalyserNode::get_float_frequency_data_floats(
  self : AnalyserNode,
  destination : FixedArray[Float],
) -> Unit raise @JsRuntime.JsError {
  let tmp = new_float32_array(destination.length())
  self.get_float_frequency_data_f32(tmp)
  copy_f32_to_floats(tmp.as_any(), destination)
}

///|
/// Read time-domain data into `destination` (`FixedArray[Float]`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatTimeDomainData
pub fn AnalyserNode::get_float_time_domain_data_floats(
  self : AnalyserNode,
  destination : FixedArray[Float],
) -> Unit raise @JsRuntime.JsError {
  let tmp = new_float32_array(destination.length())
  self.get_float_time_domain_data_f32(tmp)
  copy_f32_to_floats(tmp.as_any(), destination)
}

///|
/// Allocate a `FixedArray[Byte]` sized to `frequency_bin_count()` and populate
/// it with `getByteFrequencyData`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getByteFrequencyData
pub fn AnalyserNode::read_byte_frequency_data(
  self : AnalyserNode,
) -> FixedArray[Byte] raise @JsRuntime.JsError {
  let n = self.frequency_bin_count()
  let bins = FixedArray::make(if n > 0 { n } else { 0 }, b'\x00')
  self.get_byte_frequency_data(bins)
  bins
}

///|
/// Allocate a `FixedArray[Byte]` sized to `fft_size()` and populate it with
/// `getByteTimeDomainData`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getByteTimeDomainData
pub fn AnalyserNode::read_byte_time_domain_data(
  self : AnalyserNode,
) -> FixedArray[Byte] raise @JsRuntime.JsError {
  let n = self.fft_size()
  let samples = FixedArray::make(if n > 0 { n } else { 0 }, b'\x00')
  self.get_byte_time_domain_data(samples)
  samples
}

///|
/// Allocate a `FixedArray[Double]` sized to `frequency_bin_count()` and populate
/// it with `getFloatFrequencyData`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatFrequencyData
pub fn AnalyserNode::read_float_frequency_data(
  self : AnalyserNode,
) -> FixedArray[Double] raise @JsRuntime.JsError {
  let n = self.frequency_bin_count()
  let bins = FixedArray::make(if n > 0 { n } else { 0 }, 0.0)
  self.get_float_frequency_data_doubles(bins)
  bins
}

///|
/// Allocate a `FixedArray[Double]` sized to `fft_size()` and populate it with
/// `getFloatTimeDomainData`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AnalyserNode/getFloatTimeDomainData
pub fn AnalyserNode::read_float_time_domain_data(
  self : AnalyserNode,
) -> FixedArray[Double] raise @JsRuntime.JsError {
  let n = self.fft_size()
  let samples = FixedArray::make(if n > 0 { n } else { 0 }, 0.0)
  self.get_float_time_domain_data_doubles(samples)
  samples
}

///|
fn cast_global_instance(ctor_name : String, value : @JsRuntime.Any) -> Bool {
  let ctor = @JsRuntime.global_this().get_prop(ctor_name)
  @JsRuntime.js_typeof(ctor) == "function" &&
  @JsRuntime.js_instanceof(value, ctor)
}

///|
fn construct_global(
  ctor_name : String,
  args : FixedArray[@JsRuntime.Any],
) -> @JsRuntime.Any raise @JsRuntime.JsError {
  let ctor = @JsRuntime.global_this().get_prop(ctor_name)
  if @JsRuntime.js_typeof(ctor) != "function" {
    raise @JsRuntime.JsError::new(
      "NotSupportedError",
      "\{ctor_name} is not available on this JavaScript host",
    )
  }
  @JsRuntime.try_sync(fn() { @JsRuntime.js_new(ctor, args) })
}

///|
/// Spatialization panning algorithm of a `PannerNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PannerNode/panningModel
#derive(Eq)
pub(all) enum PanningModelType {
  EqualPower
  Hrtf
}

///|
pub extend PanningModelType with Eq::{equal, not_equal}

///|
pub fn PanningModelType::from_string(model : String) -> PanningModelType? {
  match model {
    "equalpower" => Some(EqualPower)
    "HRTF" => Some(Hrtf)
    _ => None
  }
}

///|
pub fn PanningModelType::to_string(self : PanningModelType) -> String {
  match self {
    EqualPower => "equalpower"
    Hrtf => "HRTF"
  }
}

///|
/// Distance attenuation algorithm of a `PannerNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PannerNode/distanceModel
#derive(Eq)
pub(all) enum DistanceModelType {
  Linear
  Inverse
  Exponential
}

///|
pub extend DistanceModelType with Eq::{equal, not_equal}

///|
pub fn DistanceModelType::from_string(model : String) -> DistanceModelType? {
  match model {
    "linear" => Some(Linear)
    "inverse" => Some(Inverse)
    "exponential" => Some(Exponential)
    _ => None
  }
}

///|
pub fn DistanceModelType::to_string(self : DistanceModelType) -> String {
  match self {
    Linear => "linear"
    Inverse => "inverse"
    Exponential => "exponential"
  }
}

///|
/// Opaque handle to a JavaScript `PannerNode` (3D spatialization).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PannerNode
#external
pub type PannerNode

///|
pub fn PannerNode::as_any(self : PannerNode) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for PannerNode with as_any(self : PannerNode) {
  self.as_any()
}

///|
pub fn PannerNode::as_audio_node(self : PannerNode) -> AudioNode = "%identity"

///|
pub impl IsAudioNode for PannerNode with as_audio_node(self : PannerNode) {
  @JsRuntime.from_any(self.as_any())
}

///|
pub fn PannerNode::as_event_target(self : PannerNode) -> @Event.EventTarget = "%identity"

///|
pub fn[S : @JsRuntime.JsValue] PannerNode::cast(value : S) -> PannerNode? {
  let raw = value.as_any()
  if cast_global_instance("PannerNode", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Create a `PannerNode` (`new PannerNode(context, options?)`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PannerNode/PannerNode
pub fn PannerNode::new(
  context : BaseAudioContext,
  panning_model? : PanningModelType,
  distance_model? : DistanceModelType,
  position_x? : Double,
  position_y? : Double,
  position_z? : Double,
  orientation_x? : Double,
  orientation_y? : Double,
  orientation_z? : Double,
  ref_distance? : Double,
  max_distance? : Double,
  rolloff_factor? : Double,
  cone_inner_angle? : Double,
  cone_outer_angle? : Double,
  cone_outer_gain? : Double,
) -> PannerNode raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  let mut has_opts = false
  if panning_model is Some(pm) {
    opts.set_prop("panningModel", @JsRuntime.any(pm.to_string()))
    has_opts = true
  }
  if distance_model is Some(dm) {
    opts.set_prop("distanceModel", @JsRuntime.any(dm.to_string()))
    has_opts = true
  }
  if position_x is Some(v) {
    opts.set_prop("positionX", @JsRuntime.any(v))
    has_opts = true
  }
  if position_y is Some(v) {
    opts.set_prop("positionY", @JsRuntime.any(v))
    has_opts = true
  }
  if position_z is Some(v) {
    opts.set_prop("positionZ", @JsRuntime.any(v))
    has_opts = true
  }
  if orientation_x is Some(v) {
    opts.set_prop("orientationX", @JsRuntime.any(v))
    has_opts = true
  }
  if orientation_y is Some(v) {
    opts.set_prop("orientationY", @JsRuntime.any(v))
    has_opts = true
  }
  if orientation_z is Some(v) {
    opts.set_prop("orientationZ", @JsRuntime.any(v))
    has_opts = true
  }
  if ref_distance is Some(v) {
    opts.set_prop("refDistance", @JsRuntime.any(v))
    has_opts = true
  }
  if max_distance is Some(v) {
    opts.set_prop("maxDistance", @JsRuntime.any(v))
    has_opts = true
  }
  if rolloff_factor is Some(v) {
    opts.set_prop("rolloffFactor", @JsRuntime.any(v))
    has_opts = true
  }
  if cone_inner_angle is Some(v) {
    opts.set_prop("coneInnerAngle", @JsRuntime.any(v))
    has_opts = true
  }
  if cone_outer_angle is Some(v) {
    opts.set_prop("coneOuterAngle", @JsRuntime.any(v))
    has_opts = true
  }
  if cone_outer_gain is Some(v) {
    opts.set_prop("coneOuterGain", @JsRuntime.any(v))
    has_opts = true
  }
  let raw = if has_opts {
    construct_global("PannerNode", [context.as_any(), opts])
  } else {
    construct_global("PannerNode", [context.as_any()])
  }
  @JsRuntime.from_any(raw)
}

///|
/// Calls `BaseAudioContext.prototype.createPanner()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPanner
pub fn BaseAudioContext::create_panner(
  self : BaseAudioContext,
) -> PannerNode raise @JsRuntime.JsError {
  @JsRuntime.from_any(self.as_any().call_method("createPanner", []))
}

///|
/// Calls `AudioContext.prototype.createPanner()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPanner
pub fn AudioContext::create_panner(
  self : AudioContext,
) -> PannerNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_panner()
}

///|
/// Calls `OfflineAudioContext.prototype.createPanner()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPanner
pub fn OfflineAudioContext::create_panner(
  self : OfflineAudioContext,
) -> PannerNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_panner()
}

///|
pub fn PannerNode::panning_model(self : PannerNode) -> PanningModelType? {
  match @JsRuntime.identity_option(self.as_any().get_prop("panningModel")) {
    Some(s) => PanningModelType::from_string(s)
    None => None
  }
}

///|
pub fn PannerNode::set_panning_model(
  self : PannerNode,
  model : PanningModelType,
) -> Unit {
  self.as_any().set_prop("panningModel", @JsRuntime.any(model.to_string()))
}

///|
pub fn PannerNode::distance_model(self : PannerNode) -> DistanceModelType? {
  match @JsRuntime.identity_option(self.as_any().get_prop("distanceModel")) {
    Some(s) => DistanceModelType::from_string(s)
    None => None
  }
}

///|
pub fn PannerNode::set_distance_model(
  self : PannerNode,
  model : DistanceModelType,
) -> Unit {
  self.as_any().set_prop("distanceModel", @JsRuntime.any(model.to_string()))
}

///|
pub fn PannerNode::position_x(self : PannerNode) -> AudioParam {
  @JsRuntime.from_any(self.as_any().get_prop("positionX"))
}

///|
pub fn PannerNode::position_y(self : PannerNode) -> AudioParam {
  @JsRuntime.from_any(self.as_any().get_prop("positionY"))
}

///|
pub fn PannerNode::position_z(self : PannerNode) -> AudioParam {
  @JsRuntime.from_any(self.as_any().get_prop("positionZ"))
}

///|
pub fn PannerNode::orientation_x(self : PannerNode) -> AudioParam {
  @JsRuntime.from_any(self.as_any().get_prop("orientationX"))
}

///|
pub fn PannerNode::orientation_y(self : PannerNode) -> AudioParam {
  @JsRuntime.from_any(self.as_any().get_prop("orientationY"))
}

///|
pub fn PannerNode::orientation_z(self : PannerNode) -> AudioParam {
  @JsRuntime.from_any(self.as_any().get_prop("orientationZ"))
}

///|
pub fn PannerNode::ref_distance(self : PannerNode) -> Double {
  read_finite_double(self.as_any(), "refDistance")
}

///|
pub fn PannerNode::set_ref_distance(self : PannerNode, value : Double) -> Unit {
  self.as_any().set_prop("refDistance", @JsRuntime.any(value))
}

///|
pub fn PannerNode::max_distance(self : PannerNode) -> Double {
  read_finite_double(self.as_any(), "maxDistance")
}

///|
pub fn PannerNode::set_max_distance(self : PannerNode, value : Double) -> Unit {
  self.as_any().set_prop("maxDistance", @JsRuntime.any(value))
}

///|
pub fn PannerNode::rolloff_factor(self : PannerNode) -> Double {
  read_finite_double(self.as_any(), "rolloffFactor")
}

///|
pub fn PannerNode::set_rolloff_factor(
  self : PannerNode,
  value : Double,
) -> Unit {
  self.as_any().set_prop("rolloffFactor", @JsRuntime.any(value))
}

///|
pub fn PannerNode::cone_inner_angle(self : PannerNode) -> Double {
  read_finite_double(self.as_any(), "coneInnerAngle")
}

///|
pub fn PannerNode::set_cone_inner_angle(
  self : PannerNode,
  value : Double,
) -> Unit {
  self.as_any().set_prop("coneInnerAngle", @JsRuntime.any(value))
}

///|
pub fn PannerNode::cone_outer_angle(self : PannerNode) -> Double {
  read_finite_double(self.as_any(), "coneOuterAngle")
}

///|
pub fn PannerNode::set_cone_outer_angle(
  self : PannerNode,
  value : Double,
) -> Unit {
  self.as_any().set_prop("coneOuterAngle", @JsRuntime.any(value))
}

///|
pub fn PannerNode::cone_outer_gain(self : PannerNode) -> Double {
  read_finite_double(self.as_any(), "coneOuterGain")
}

///|
pub fn PannerNode::set_cone_outer_gain(
  self : PannerNode,
  value : Double,
) -> Unit {
  self.as_any().set_prop("coneOuterGain", @JsRuntime.any(value))
}

///|
pub fn PannerNode::set_position(
  self : PannerNode,
  x : Double,
  y : Double,
  z : Double,
) -> Unit raise @JsRuntime.JsError {
  ignore(
    self.as_any().call_method("setPosition", [
      @JsRuntime.any(x),
      @JsRuntime.any(y),
      @JsRuntime.any(z),
    ]),
  )
}

///|
pub fn PannerNode::set_orientation(
  self : PannerNode,
  x : Double,
  y : Double,
  z : Double,
) -> Unit raise @JsRuntime.JsError {
  ignore(
    self.as_any().call_method("setOrientation", [
      @JsRuntime.any(x),
      @JsRuntime.any(y),
      @JsRuntime.any(z),
    ]),
  )
}

///|
/// Opaque handle to a JavaScript `PeriodicWave`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PeriodicWave
#external
pub type PeriodicWave

///|
pub fn PeriodicWave::as_any(self : PeriodicWave) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for PeriodicWave with as_any(self : PeriodicWave) {
  self.as_any()
}

///|
pub fn[S : @JsRuntime.JsValue] PeriodicWave::cast(value : S) -> PeriodicWave? {
  let raw = value.as_any()
  if cast_global_instance("PeriodicWave", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Create a `PeriodicWave` (`new PeriodicWave(context, options?)`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PeriodicWave/PeriodicWave
pub fn PeriodicWave::new(
  context : BaseAudioContext,
  real? : FixedArray[Double],
  imag? : FixedArray[Double],
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  let mut has_opts = false
  if real is Some(r) {
    opts.set_prop("real", float32_array_from_doubles(r).as_any())
    has_opts = true
  }
  if imag is Some(im) {
    opts.set_prop("imag", float32_array_from_doubles(im).as_any())
    has_opts = true
  }
  if disable_normalization is Some(dn) {
    opts.set_prop("disableNormalization", @JsRuntime.any(dn))
    has_opts = true
  }
  let raw = if has_opts {
    construct_global("PeriodicWave", [context.as_any(), opts])
  } else {
    construct_global("PeriodicWave", [context.as_any()])
  }
  @JsRuntime.from_any(raw)
}

///|
/// Create a `PeriodicWave` from `Float32Array` Fourier coefficients.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/PeriodicWave/PeriodicWave
pub fn PeriodicWave::from_f32(
  context : BaseAudioContext,
  real? : @ArrayBuffer.Float32Array,
  imag? : @ArrayBuffer.Float32Array,
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  let mut has_opts = false
  if real is Some(r) {
    opts.set_prop("real", r.as_any())
    has_opts = true
  }
  if imag is Some(im) {
    opts.set_prop("imag", im.as_any())
    has_opts = true
  }
  if disable_normalization is Some(dn) {
    opts.set_prop("disableNormalization", @JsRuntime.any(dn))
    has_opts = true
  }
  let raw = if has_opts {
    construct_global("PeriodicWave", [context.as_any(), opts])
  } else {
    construct_global("PeriodicWave", [context.as_any()])
  }
  @JsRuntime.from_any(raw)
}

///|
/// Calls `BaseAudioContext.prototype.createPeriodicWave(real, imag, constraints?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPeriodicWave
pub fn BaseAudioContext::create_periodic_wave_f32(
  self : BaseAudioContext,
  real : @ArrayBuffer.Float32Array,
  imag : @ArrayBuffer.Float32Array,
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  let args : Array[@JsRuntime.Any] = match disable_normalization {
    Some(dn) => [
      real.as_any(),
      imag.as_any(),
      @JsRuntime.from_entries([("disableNormalization", @JsRuntime.any(dn))]),
    ]
    None => [real.as_any(), imag.as_any()]
  }
  @JsRuntime.from_any(self.as_any().call_method("createPeriodicWave", args))
}

///|
/// Calls `BaseAudioContext.prototype.createPeriodicWave(real, imag, constraints?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPeriodicWave
pub fn BaseAudioContext::create_periodic_wave(
  self : BaseAudioContext,
  real : FixedArray[Double],
  imag : FixedArray[Double],
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  let real_f32 = float32_array_from_doubles(real)
  let imag_f32 = float32_array_from_doubles(imag)
  self.create_periodic_wave_f32(
    real_f32,
    imag_f32,
    disable_normalization?=disable_normalization,
  )
}

///|
/// Calls `AudioContext.prototype.createPeriodicWave(real, imag, constraints?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPeriodicWave
pub fn AudioContext::create_periodic_wave(
  self : AudioContext,
  real : FixedArray[Double],
  imag : FixedArray[Double],
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  self.as_base_audio_context().create_periodic_wave(
    real,
    imag,
    disable_normalization?=disable_normalization,
  )
}

///|
/// Calls `AudioContext.prototype.createPeriodicWave(real, imag, constraints?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPeriodicWave
pub fn AudioContext::create_periodic_wave_f32(
  self : AudioContext,
  real : @ArrayBuffer.Float32Array,
  imag : @ArrayBuffer.Float32Array,
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  self.as_base_audio_context().create_periodic_wave_f32(
    real,
    imag,
    disable_normalization?=disable_normalization,
  )
}

///|
/// Calls `OfflineAudioContext.prototype.createPeriodicWave(real, imag, constraints?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPeriodicWave
pub fn OfflineAudioContext::create_periodic_wave(
  self : OfflineAudioContext,
  real : FixedArray[Double],
  imag : FixedArray[Double],
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  self.as_base_audio_context().create_periodic_wave(
    real,
    imag,
    disable_normalization?=disable_normalization,
  )
}

///|
/// Calls `OfflineAudioContext.prototype.createPeriodicWave(real, imag, constraints?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createPeriodicWave
pub fn OfflineAudioContext::create_periodic_wave_f32(
  self : OfflineAudioContext,
  real : @ArrayBuffer.Float32Array,
  imag : @ArrayBuffer.Float32Array,
  disable_normalization? : Bool,
) -> PeriodicWave raise @JsRuntime.JsError {
  self.as_base_audio_context().create_periodic_wave_f32(
    real,
    imag,
    disable_normalization?=disable_normalization,
  )
}

///|
/// Calls `OscillatorNode.prototype.setPeriodicWave(periodicWave)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/OscillatorNode/setPeriodicWave
pub fn OscillatorNode::set_periodic_wave(
  self : OscillatorNode,
  periodic_wave : PeriodicWave,
) -> Unit raise @JsRuntime.JsError {
  ignore(
    self.as_any().call_method("setPeriodicWave", [periodic_wave.as_any()]),
  )
}

///|
/// Opaque handle to a JavaScript `ChannelSplitterNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ChannelSplitterNode
#external
pub type ChannelSplitterNode

///|
pub fn ChannelSplitterNode::as_any(
  self : ChannelSplitterNode,
) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for ChannelSplitterNode with as_any(
  self : ChannelSplitterNode,
) {
  self.as_any()
}

///|
pub fn ChannelSplitterNode::as_audio_node(
  self : ChannelSplitterNode,
) -> AudioNode = "%identity"

///|
pub impl IsAudioNode for ChannelSplitterNode with as_audio_node(
  self : ChannelSplitterNode,
) {
  @JsRuntime.from_any(self.as_any())
}

///|
pub fn ChannelSplitterNode::as_event_target(
  self : ChannelSplitterNode,
) -> @Event.EventTarget = "%identity"

///|
pub fn[S : @JsRuntime.JsValue] ChannelSplitterNode::cast(
  value : S,
) -> ChannelSplitterNode? {
  let raw = value.as_any()
  if cast_global_instance("ChannelSplitterNode", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Create a `ChannelSplitterNode` (`new ChannelSplitterNode(context, { numberOfOutputs })`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ChannelSplitterNode/ChannelSplitterNode
pub fn ChannelSplitterNode::new(
  context : BaseAudioContext,
  number_of_outputs? : Int,
) -> ChannelSplitterNode raise @JsRuntime.JsError {
  require_available()
  if number_of_outputs is Some(n) && n <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "ChannelSplitterNode number_of_outputs must be positive",
    )
  }
  let raw = match number_of_outputs {
    Some(n) =>
      construct_global("ChannelSplitterNode", [
        context.as_any(),
        @JsRuntime.from_entries([("numberOfOutputs", @JsRuntime.any(n))]),
      ])
    None => construct_global("ChannelSplitterNode", [context.as_any()])
  }
  @JsRuntime.from_any(raw)
}

///|
/// Calls `BaseAudioContext.prototype.createChannelSplitter(numberOfOutputs?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createChannelSplitter
pub fn BaseAudioContext::create_channel_splitter(
  self : BaseAudioContext,
  number_of_outputs? : Int,
) -> ChannelSplitterNode raise @JsRuntime.JsError {
  if number_of_outputs is Some(n) && n <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "create_channel_splitter number_of_outputs must be positive",
    )
  }
  let args : Array[@JsRuntime.Any] = match number_of_outputs {
    Some(n) => [@JsRuntime.any(n)]
    None => []
  }
  @JsRuntime.from_any(self.as_any().call_method("createChannelSplitter", args))
}

///|
/// Calls `AudioContext.prototype.createChannelSplitter(numberOfOutputs?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createChannelSplitter
pub fn AudioContext::create_channel_splitter(
  self : AudioContext,
  number_of_outputs? : Int,
) -> ChannelSplitterNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_channel_splitter(
    number_of_outputs?=number_of_outputs,
  )
}

///|
/// Calls `OfflineAudioContext.prototype.createChannelSplitter(numberOfOutputs?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createChannelSplitter
pub fn OfflineAudioContext::create_channel_splitter(
  self : OfflineAudioContext,
  number_of_outputs? : Int,
) -> ChannelSplitterNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_channel_splitter(
    number_of_outputs?=number_of_outputs,
  )
}

///|
pub fn ChannelSplitterNode::number_of_outputs(self : ChannelSplitterNode) -> Int {
  self.as_audio_node().number_of_outputs()
}

///|
/// Opaque handle to a JavaScript `ChannelMergerNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ChannelMergerNode
#external
pub type ChannelMergerNode

///|
pub fn ChannelMergerNode::as_any(self : ChannelMergerNode) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for ChannelMergerNode with as_any(
  self : ChannelMergerNode,
) {
  self.as_any()
}

///|
pub fn ChannelMergerNode::as_audio_node(self : ChannelMergerNode) -> AudioNode = "%identity"

///|
pub impl IsAudioNode for ChannelMergerNode with as_audio_node(
  self : ChannelMergerNode,
) {
  @JsRuntime.from_any(self.as_any())
}

///|
pub fn ChannelMergerNode::as_event_target(
  self : ChannelMergerNode,
) -> @Event.EventTarget = "%identity"

///|
pub fn[S : @JsRuntime.JsValue] ChannelMergerNode::cast(
  value : S,
) -> ChannelMergerNode? {
  let raw = value.as_any()
  if cast_global_instance("ChannelMergerNode", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Create a `ChannelMergerNode` (`new ChannelMergerNode(context, { numberOfInputs })`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ChannelMergerNode/ChannelMergerNode
pub fn ChannelMergerNode::new(
  context : BaseAudioContext,
  number_of_inputs? : Int,
) -> ChannelMergerNode raise @JsRuntime.JsError {
  require_available()
  if number_of_inputs is Some(n) && n <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "ChannelMergerNode number_of_inputs must be positive",
    )
  }
  let raw = match number_of_inputs {
    Some(n) =>
      construct_global("ChannelMergerNode", [
        context.as_any(),
        @JsRuntime.from_entries([("numberOfInputs", @JsRuntime.any(n))]),
      ])
    None => construct_global("ChannelMergerNode", [context.as_any()])
  }
  @JsRuntime.from_any(raw)
}

///|
/// Calls `BaseAudioContext.prototype.createChannelMerger(numberOfInputs?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createChannelMerger
pub fn BaseAudioContext::create_channel_merger(
  self : BaseAudioContext,
  number_of_inputs? : Int,
) -> ChannelMergerNode raise @JsRuntime.JsError {
  if number_of_inputs is Some(n) && n <= 0 {
    raise @JsRuntime.JsError::new(
      "RangeError",
      "create_channel_merger number_of_inputs must be positive",
    )
  }
  let args : Array[@JsRuntime.Any] = match number_of_inputs {
    Some(n) => [@JsRuntime.any(n)]
    None => []
  }
  @JsRuntime.from_any(self.as_any().call_method("createChannelMerger", args))
}

///|
/// Calls `AudioContext.prototype.createChannelMerger(numberOfInputs?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createChannelMerger
pub fn AudioContext::create_channel_merger(
  self : AudioContext,
  number_of_inputs? : Int,
) -> ChannelMergerNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_channel_merger(
    number_of_inputs?=number_of_inputs,
  )
}

///|
/// Calls `OfflineAudioContext.prototype.createChannelMerger(numberOfInputs?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createChannelMerger
pub fn OfflineAudioContext::create_channel_merger(
  self : OfflineAudioContext,
  number_of_inputs? : Int,
) -> ChannelMergerNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_channel_merger(
    number_of_inputs?=number_of_inputs,
  )
}

///|
pub fn ChannelMergerNode::number_of_inputs(self : ChannelMergerNode) -> Int {
  self.as_audio_node().number_of_inputs()
}

///|
/// Oversampling mode of a `WaveShaperNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WaveShaperNode/oversample
#derive(Eq)
pub(all) enum OverSampleType {
  None_
  TwoX
  FourX
}

///|
pub extend OverSampleType with Eq::{equal, not_equal}

///|
pub fn OverSampleType::from_string(mode : String) -> OverSampleType? {
  match mode {
    "none" => Some(None_)
    "2x" => Some(TwoX)
    "4x" => Some(FourX)
    _ => None
  }
}

///|
pub fn OverSampleType::to_string(self : OverSampleType) -> String {
  match self {
    None_ => "none"
    TwoX => "2x"
    FourX => "4x"
  }
}

///|
/// Opaque handle to a JavaScript `WaveShaperNode` (non-linear distortion).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WaveShaperNode
#external
pub type WaveShaperNode

///|
pub fn WaveShaperNode::as_any(self : WaveShaperNode) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for WaveShaperNode with as_any(
  self : WaveShaperNode,
) {
  self.as_any()
}

///|
pub fn WaveShaperNode::as_audio_node(self : WaveShaperNode) -> AudioNode = "%identity"

///|
pub impl IsAudioNode for WaveShaperNode with as_audio_node(
  self : WaveShaperNode,
) {
  @JsRuntime.from_any(self.as_any())
}

///|
pub fn WaveShaperNode::as_event_target(
  self : WaveShaperNode,
) -> @Event.EventTarget = "%identity"

///|
pub fn[S : @JsRuntime.JsValue] WaveShaperNode::cast(
  value : S,
) -> WaveShaperNode? {
  let raw = value.as_any()
  if cast_global_instance("WaveShaperNode", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Create a `WaveShaperNode` (`new WaveShaperNode(context, options?)`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WaveShaperNode/WaveShaperNode
pub fn WaveShaperNode::new(
  context : BaseAudioContext,
  curve? : FixedArray[Double],
  oversample? : OverSampleType,
) -> WaveShaperNode raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  let mut has_opts = false
  if curve is Some(c) {
    opts.set_prop("curve", float32_array_from_doubles(c).as_any())
    has_opts = true
  }
  if oversample is Some(os) {
    opts.set_prop("oversample", @JsRuntime.any(os.to_string()))
    has_opts = true
  }
  let raw = if has_opts {
    construct_global("WaveShaperNode", [context.as_any(), opts])
  } else {
    construct_global("WaveShaperNode", [context.as_any()])
  }
  @JsRuntime.from_any(raw)
}

///|
/// Calls `BaseAudioContext.prototype.createWaveShaper()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createWaveShaper
pub fn BaseAudioContext::create_wave_shaper(
  self : BaseAudioContext,
) -> WaveShaperNode raise @JsRuntime.JsError {
  @JsRuntime.from_any(self.as_any().call_method("createWaveShaper", []))
}

///|
/// Calls `AudioContext.prototype.createWaveShaper()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createWaveShaper
pub fn AudioContext::create_wave_shaper(
  self : AudioContext,
) -> WaveShaperNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_wave_shaper()
}

///|
/// Calls `OfflineAudioContext.prototype.createWaveShaper()`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/createWaveShaper
pub fn OfflineAudioContext::create_wave_shaper(
  self : OfflineAudioContext,
) -> WaveShaperNode raise @JsRuntime.JsError {
  self.as_base_audio_context().create_wave_shaper()
}

///|
pub fn WaveShaperNode::curve_f32(
  self : WaveShaperNode,
) -> @ArrayBuffer.Float32Array? {
  @JsRuntime.identity_option(self.as_any().get_prop("curve"))
}

///|
pub fn WaveShaperNode::set_curve_f32(
  self : WaveShaperNode,
  curve : @ArrayBuffer.Float32Array?,
) -> Unit {
  self.as_any().set_prop("curve", @JsRuntime.from_option(curve))
}

///|
pub fn WaveShaperNode::curve_doubles(
  self : WaveShaperNode,
) -> FixedArray[Double]? {
  match self.curve_f32() {
    Some(f32) => Some(read_f32_as_doubles(f32.as_any()))
    None => None
  }
}

///|
pub fn WaveShaperNode::set_curve_doubles(
  self : WaveShaperNode,
  curve : FixedArray[Double]?,
) -> Unit raise @JsRuntime.JsError {
  match curve {
    Some(arr) => self.set_curve_f32(Some(float32_array_from_doubles(arr)))
    None => self.set_curve_f32(None)
  }
}

///|
pub fn WaveShaperNode::set_curve_floats(
  self : WaveShaperNode,
  curve : FixedArray[Float]?,
) -> Unit raise @JsRuntime.JsError {
  match curve {
    Some(arr) => self.set_curve_f32(Some(float32_array_from_floats(arr)))
    None => self.set_curve_f32(None)
  }
}

///|
pub fn WaveShaperNode::oversample(self : WaveShaperNode) -> OverSampleType? {
  match @JsRuntime.identity_option(self.as_any().get_prop("oversample")) {
    Some(s) => OverSampleType::from_string(s)
    None => None
  }
}

///|
pub fn WaveShaperNode::set_oversample(
  self : WaveShaperNode,
  mode : OverSampleType,
) -> Unit {
  self.as_any().set_prop("oversample", @JsRuntime.any(mode.to_string()))
}

///|
/// Opaque handle to a JavaScript `AudioWorklet`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioWorklet
#external
pub type AudioWorklet

///|
pub fn AudioWorklet::as_any(self : AudioWorklet) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for AudioWorklet with as_any(self : AudioWorklet) {
  self.as_any()
}

///|
pub fn[S : @JsRuntime.JsValue] AudioWorklet::cast(value : S) -> AudioWorklet? {
  let raw = value.as_any()
  if cast_global_instance("AudioWorklet", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Load and execute an AudioWorklet processor module (`addModule(moduleURL, options?)`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Worklet/addModule
pub async fn AudioWorklet::add_module(
  self : AudioWorklet,
  module_url : String,
  credentials? : String,
) -> Unit raise @JsRuntime.JsError {
  let args : Array[@JsRuntime.Any] = match credentials {
    Some(c) => [
      @JsRuntime.any(module_url),
      @JsRuntime.from_entries([("credentials", @JsRuntime.any(c))]),
    ]
    None => [@JsRuntime.any(module_url)]
  }
  let promise : @JsRuntime.Promise[Unit] = @JsRuntime.from_any(
    self.as_any().call_method("addModule", args),
  )
  promise.wait()
}

///|
/// Read the optional `MessagePort` attached to this `AudioWorklet` (newer Web Audio).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioWorklet
pub fn AudioWorklet::port(self : AudioWorklet) -> @Message.MessagePort? {
  @JsRuntime.identity_option(self.as_any().get_prop("port"))
}

///|
/// Read `BaseAudioContext.prototype.audioWorklet` safely (`None` in insecure contexts
/// or hosts without `AudioWorklet`).
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/audioWorklet
pub fn BaseAudioContext::audio_worklet(
  self : BaseAudioContext,
) -> AudioWorklet? {
  @JsRuntime.identity_option(self.as_any().get_prop("audioWorklet"))
}

///|
/// Read `AudioContext.prototype.audioWorklet` safely.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/audioWorklet
pub fn AudioContext::audio_worklet(self : AudioContext) -> AudioWorklet? {
  self.as_base_audio_context().audio_worklet()
}

///|
/// Read `OfflineAudioContext.prototype.audioWorklet` safely.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/BaseAudioContext/audioWorklet
pub fn OfflineAudioContext::audio_worklet(
  self : OfflineAudioContext,
) -> AudioWorklet? {
  self.as_base_audio_context().audio_worklet()
}

///|
/// Opaque handle to a JavaScript `AudioParamMap`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioParamMap
#external
pub type AudioParamMap

///|
pub fn AudioParamMap::as_any(self : AudioParamMap) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for AudioParamMap with as_any(self : AudioParamMap) {
  self.as_any()
}

///|
pub fn[S : @JsRuntime.JsValue] AudioParamMap::cast(value : S) -> AudioParamMap? {
  let raw = value.as_any()
  if cast_global_instance("AudioParamMap", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
pub fn AudioParamMap::get(
  self : AudioParamMap,
  name : String,
) -> AudioParam? raise @JsRuntime.JsError {
  @JsRuntime.identity_option(
    self.as_any().call_method("get", [@JsRuntime.any(name)]),
  )
}

///|
pub fn AudioParamMap::has(
  self : AudioParamMap,
  name : String,
) -> Bool raise @JsRuntime.JsError {
  self.as_any().call_method("has", [@JsRuntime.any(name)]).cast()
}

///|
pub fn AudioParamMap::size(self : AudioParamMap) -> Int {
  let s = self.as_any().get_prop("size")
  if @JsRuntime.js_typeof(s) == "number" {
    s.cast()
  } else {
    0
  }
}

///|
pub fn AudioParamMap::keys(
  self : AudioParamMap,
) -> Array[String] raise @JsRuntime.JsError {
  let iter = self.as_any().call_method("keys", [])
  let arr_cls = @JsRuntime.global_this().get_prop("Array")
  let fixed : FixedArray[String] = @JsRuntime.from_any(
    arr_cls.call_method("from", [iter]),
  )
  Array::from_fixed_array(fixed)
}

///|
/// Options dictionary for `AudioWorkletNode::new_with_options`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioWorkletNode/AudioWorkletNode
pub struct AudioWorkletNodeOptions {
  priv raw : @JsRuntime.Any
}

///|
pub fn AudioWorkletNodeOptions::as_any(
  self : AudioWorkletNodeOptions,
) -> @JsRuntime.Any {
  self.raw
}

///|
pub fn AudioWorkletNodeOptions::new(
  number_of_inputs? : Int,
  number_of_outputs? : Int,
  output_channel_count? : Array[Int],
  parameter_data? : Array[(String, Double)],
  processor_options? : @JsRuntime.Any,
  channel_count? : Int,
  channel_count_mode? : String,
  channel_interpretation? : String,
) -> AudioWorkletNodeOptions {
  let obj = @JsRuntime.new_object()
  if number_of_inputs is Some(n) {
    obj.set_prop("numberOfInputs", @JsRuntime.any(n))
  }
  if number_of_outputs is Some(n) {
    obj.set_prop("numberOfOutputs", @JsRuntime.any(n))
  }
  if output_channel_count is Some(counts) {
    obj.set_prop(
      "outputChannelCount",
      @JsRuntime.any(FixedArray::from_array(counts[:])),
    )
  }
  if parameter_data is Some(pairs) {
    let pd = @JsRuntime.new_object()
    for p in pairs {
      pd.set_prop(p.0, @JsRuntime.any(p.1))
    }
    obj.set_prop("parameterData", pd)
  }
  if processor_options is Some(po) {
    obj.set_prop("processorOptions", po)
  }
  if channel_count is Some(cc) {
    obj.set_prop("channelCount", @JsRuntime.any(cc))
  }
  if channel_count_mode is Some(ccm) {
    obj.set_prop("channelCountMode", @JsRuntime.any(ccm))
  }
  if channel_interpretation is Some(ci) {
    obj.set_prop("channelInterpretation", @JsRuntime.any(ci))
  }
  { raw: obj }
}

///|
/// Opaque handle to a JavaScript `AudioWorkletNode`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioWorkletNode
#external
pub type AudioWorkletNode

///|
pub fn AudioWorkletNode::as_any(self : AudioWorkletNode) -> @JsRuntime.Any = "%identity"

///|
pub impl @JsRuntime.JsValue for AudioWorkletNode with as_any(
  self : AudioWorkletNode,
) {
  self.as_any()
}

///|
pub fn AudioWorkletNode::as_audio_node(self : AudioWorkletNode) -> AudioNode = "%identity"

///|
pub impl IsAudioNode for AudioWorkletNode with as_audio_node(
  self : AudioWorkletNode,
) {
  @JsRuntime.from_any(self.as_any())
}

///|
pub fn AudioWorkletNode::as_event_target(
  self : AudioWorkletNode,
) -> @Event.EventTarget = "%identity"

///|
pub fn[S : @JsRuntime.JsValue] AudioWorkletNode::cast(
  value : S,
) -> AudioWorkletNode? {
  let raw = value.as_any()
  if cast_global_instance("AudioWorkletNode", raw) {
    Some(@JsRuntime.from_any(raw))
  } else {
    None
  }
}

///|
/// Create an `AudioWorkletNode` (`new AudioWorkletNode(context, name, options?)`).
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioWorkletNode/AudioWorkletNode
pub fn AudioWorkletNode::new(
  context : BaseAudioContext,
  name : String,
  number_of_inputs? : Int,
  number_of_outputs? : Int,
  output_channel_count? : Array[Int],
  parameter_data? : Array[(String, Double)],
  processor_options? : @JsRuntime.Any,
) -> AudioWorkletNode raise @JsRuntime.JsError {
  require_available()
  let opts = AudioWorkletNodeOptions::new(
    number_of_inputs?=number_of_inputs,
    number_of_outputs?=number_of_outputs,
    output_channel_count?=output_channel_count,
    parameter_data?=parameter_data,
    processor_options?=processor_options,
  )
  @JsRuntime.from_any(
    construct_global("AudioWorkletNode", [
      context.as_any(),
      @JsRuntime.any(name),
      opts.as_any(),
    ]),
  )
}

///|
/// Create an `AudioWorkletNode` from a typed `AudioWorkletNodeOptions`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/AudioWorkletNode/AudioWorkletNode
pub fn AudioWorkletNode::new_with_options(
  context : BaseAudioContext,
  name : String,
  options : AudioWorkletNodeOptions,
) -> AudioWorkletNode raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.from_any(
    construct_global("AudioWorkletNode", [
      context.as_any(),
      @JsRuntime.any(name),
      options.as_any(),
    ]),
  )
}

///|
pub fn AudioWorkletNode::parameters(self : AudioWorkletNode) -> AudioParamMap {
  @JsRuntime.from_any(self.as_any().get_prop("parameters"))
}

///|
pub fn AudioWorkletNode::port(self : AudioWorkletNode) -> @Message.MessagePort {
  @JsRuntime.from_any(self.as_any().get_prop("port"))
}

///|
pub fn AudioWorkletNode::onprocessorerror(
  self : AudioWorkletNode,
) -> @JsRuntime.Any? {
  @JsRuntime.identity_option(self.as_any().get_prop("onprocessorerror"))
}

///|
pub fn AudioWorkletNode::set_onprocessorerror(
  self : AudioWorkletNode,
  value : @JsRuntime.Any,
) -> Unit {
  self.as_any().set_prop("onprocessorerror", value)
}

///|
pub fn AudioWorkletNode::on_processor_error(
  self : AudioWorkletNode,
  handler : (@Event.Event) -> Unit,
) -> @JsRuntime.Subscription {
  self.as_event_target().on("processorerror", handler)
}

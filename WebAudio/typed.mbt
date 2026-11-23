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

///|
extern "js" fn install_fake_webaudio() -> Unit =
  #| () => {
  #|   const keys = [
  #|     "BaseAudioContext", "AudioContext", "OfflineAudioContext", "AudioNode",
  #|     "AudioScheduledSourceNode", "AudioDestinationNode", "AudioParam",
  #|     "AudioBuffer", "AudioBufferSourceNode", "GainNode", "OscillatorNode",
  #|     "BiquadFilterNode", "AnalyserNode", "DynamicsCompressorNode",
  #|     "DelayNode", "StereoPannerNode", "ConvolverNode", "AudioListener",
  #|     "PannerNode", "PeriodicWave", "ChannelSplitterNode", "ChannelMergerNode",
  #|     "WaveShaperNode", "AudioWorklet", "AudioParamMap", "AudioWorkletNode",
  #|   ];
  #|   const saved = {};
  #|   for (const k of keys) saved[k] = globalThis[k];
  #|   globalThis.__orig_webaudio = saved;
  #|
  #|   class MockEventTarget {
  #|     constructor() { this._listeners = new Map(); }
  #|     addEventListener(type, cb, opts) {
  #|       if (typeof cb !== "function") return;
  #|       let arr = this._listeners.get(type);
  #|       if (!arr) { arr = []; this._listeners.set(type, arr); }
  #|       const entry = { cb, once: !!(opts && opts.once) };
  #|       arr.push(entry);
  #|       if (opts && opts.signal && typeof opts.signal.addEventListener === "function") {
  #|         if (opts.signal.aborted) {
  #|           this.removeEventListener(type, cb);
  #|         } else {
  #|           opts.signal.addEventListener("abort", () => this.removeEventListener(type, cb), { once: true });
  #|         }
  #|       }
  #|     }
  #|     removeEventListener(type, cb) {
  #|       const arr = this._listeners.get(type);
  #|       if (!arr) return;
  #|       this._listeners.set(type, arr.filter((e) => e.cb !== cb));
  #|     }
  #|     dispatchEvent(ev) {
  #|       const arr = (this._listeners.get(ev.type) || []).slice();
  #|       for (const entry of arr) {
  #|         if (entry.once) this.removeEventListener(ev.type, entry.cb);
  #|         entry.cb(ev);
  #|       }
  #|       const prop = this["on" + ev.type];
  #|       if (typeof prop === "function") prop.call(this, ev);
  #|       return true;
  #|     }
  #|   }
  #|
  #|   class AudioParam {
  #|     constructor(defVal = 0, minVal = -3.4e38, maxVal = 3.4e38) {
  #|       this.value = defVal;
  #|       this.defaultValue = defVal;
  #|       this.minValue = minVal;
  #|       this.maxValue = maxVal;
  #|       this.automationRate = "a-rate";
  #|       this._events = [];
  #|     }
  #|     setValueAtTime(value, startTime) {
  #|       this._events.push({ op: "setValueAtTime", value, time: startTime });
  #|       this.value = value;
  #|       return this;
  #|     }
  #|     linearRampToValueAtTime(value, endTime) {
  #|       this._events.push({ op: "linearRampToValueAtTime", value, time: endTime });
  #|       return this;
  #|     }
  #|     exponentialRampToValueAtTime(value, endTime) {
  #|       this._events.push({ op: "exponentialRampToValueAtTime", value, time: endTime });
  #|       return this;
  #|     }
  #|     setTargetAtTime(target, startTime, timeConstant) {
  #|       this._events.push({ op: "setTargetAtTime", value: target, time: startTime, timeConstant });
  #|       return this;
  #|     }
  #|     setValueCurveAtTime(values, startTime, duration) {
  #|       if (!values || typeof values.length !== "number" || values.length < 2) {
  #|         throw new TypeError("setValueCurveAtTime requires >= 2 values");
  #|       }
  #|       this._events.push({ op: "setValueCurveAtTime", values: Array.from(values), time: startTime, duration });
  #|       return this;
  #|     }
  #|     cancelScheduledValues(cancelTime) {
  #|       this._events = this._events.filter((e) => e.time < cancelTime);
  #|       this._events.push({ op: "cancelScheduledValues", time: cancelTime });
  #|       return this;
  #|     }
  #|     cancelAndHoldAtTime(cancelTime) {
  #|       this._events.push({ op: "cancelAndHoldAtTime", time: cancelTime });
  #|       return this;
  #|     }
  #|     _valueAt(t) {
  #|       let v = this.defaultValue;
  #|       let prevT = 0;
  #|       let prevV = this.defaultValue;
  #|       for (const e of this._events) {
  #|         if (e.op === "setValueAtTime" && e.time <= t) {
  #|           v = e.value;
  #|           prevT = e.time;
  #|           prevV = e.value;
  #|         } else if (e.op === "linearRampToValueAtTime") {
  #|           if (t >= e.time) {
  #|             v = e.value;
  #|             prevT = e.time;
  #|             prevV = e.value;
  #|           } else if (t > prevT && e.time > prevT) {
  #|             const alpha = (t - prevT) / (e.time - prevT);
  #|             v = prevV + (e.value - prevV) * alpha;
  #|           }
  #|         }
  #|       }
  #|       return v;
  #|     }
  #|   }
  #|
  #|   class AudioBuffer {
  #|     constructor(opts) {
  #|       const ch = opts.numberOfChannels ?? 1;
  #|       const len = opts.length;
  #|       const sr = opts.sampleRate;
  #|       if (!(ch > 0 && len > 0 && sr > 0)) throw new RangeError("invalid AudioBuffer");
  #|       this.numberOfChannels = ch;
  #|       this.length = len;
  #|       this.sampleRate = sr;
  #|       this.duration = len / sr;
  #|       this._channels = Array.from({ length: ch }, () => new Float32Array(len));
  #|     }
  #|     getChannelData(channel) {
  #|       if (channel < 0 || channel >= this.numberOfChannels) throw new RangeError("bad channel");
  #|       return this._channels[channel];
  #|     }
  #|     copyFromChannel(dst, channelNumber, bufferOffset = 0) {
  #|       if (!(dst instanceof Float32Array)) throw new TypeError("expected Float32Array");
  #|       const src = this.getChannelData(channelNumber);
  #|       for (let i = 0; i < dst.length && bufferOffset + i < src.length; i++) {
  #|         dst[i] = src[bufferOffset + i];
  #|       }
  #|     }
  #|     copyToChannel(src, channelNumber, bufferOffset = 0) {
  #|       if (!(src instanceof Float32Array)) throw new TypeError("expected Float32Array");
  #|       const dst = this.getChannelData(channelNumber);
  #|       for (let i = 0; i < src.length && bufferOffset + i < dst.length; i++) {
  #|         dst[bufferOffset + i] = src[i];
  #|       }
  #|     }
  #|   }
  #|
  #|   class AudioNode extends MockEventTarget {
  #|     constructor(context, inputs = 1, outputs = 1) {
  #|       super();
  #|       this.context = context;
  #|       this.numberOfInputs = inputs;
  #|       this.numberOfOutputs = outputs;
  #|       this.channelCount = 2;
  #|       this.channelCountMode = "max";
  #|       this.channelInterpretation = "speakers";
  #|       this._connections = [];
  #|     }
  #|     connect(dest, output = 0, input = 0) {
  #|       this._connections.push({ dest, output, input });
  #|       if (dest instanceof AudioNode) {
  #|         dest._inputs = dest._inputs || [];
  #|         dest._inputs.push(this);
  #|         return dest;
  #|       }
  #|       return undefined;
  #|     }
  #|     disconnect(dest) {
  #|       if (dest === undefined) {
  #|         this._connections = [];
  #|       } else {
  #|         this._connections = this._connections.filter((c) => c.dest !== dest);
  #|       }
  #|     }
  #|   }
  #|
  #|   class AudioDestinationNode extends AudioNode {
  #|     constructor(ctx, ch = 2) { super(ctx, 1, 0); this.maxChannelCount = ch; }
  #|   }
  #|
  #|   class AudioScheduledSourceNode extends AudioNode {
  #|     constructor(ctx) { super(ctx, 0, 1); this.onended = null; this._startedAt = null; this._stoppedAt = null; }
  #|     start(when = 0) { this._startedAt = when; }
  #|     stop(when = 0) { this._stoppedAt = when; }
  #|   }
  #|
  #|   class AudioBufferSourceNode extends AudioScheduledSourceNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx);
  #|       this.buffer = opts.buffer ?? null;
  #|       this.playbackRate = new AudioParam(opts.playbackRate ?? 1);
  #|       this.detune = new AudioParam(opts.detune ?? 0);
  #|       this.loop = !!opts.loop;
  #|       this.loopStart = opts.loopStart ?? 0;
  #|       this.loopEnd = opts.loopEnd ?? 0;
  #|     }
  #|     start(when = 0, offset = 0, duration) {
  #|       this._startedAt = when;
  #|       this._offset = offset;
  #|       this._duration = duration;
  #|     }
  #|   }
  #|
  #|   class OscillatorNode extends AudioScheduledSourceNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx);
  #|       this.type = opts.type ?? "sine";
  #|       this.frequency = new AudioParam(opts.frequency ?? 440);
  #|       this.detune = new AudioParam(opts.detune ?? 0);
  #|       this._periodicWave = null;
  #|     }
  #|     setPeriodicWave(pw) { this._periodicWave = pw; this.type = "custom"; }
  #|   }
  #|
  #|   class GainNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.gain = new AudioParam(opts.gain ?? 1);
  #|     }
  #|   }
  #|
  #|   class BiquadFilterNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.type = opts.type ?? "lowpass";
  #|       this.frequency = new AudioParam(opts.frequency ?? 350);
  #|       this.detune = new AudioParam(opts.detune ?? 0);
  #|       this.Q = new AudioParam(opts.Q ?? 1);
  #|       this.gain = new AudioParam(opts.gain ?? 0);
  #|     }
  #|     getFrequencyResponse(freqHz, mag, phase) {
  #|       if (!(freqHz instanceof Float32Array) || !(mag instanceof Float32Array) || !(phase instanceof Float32Array)) {
  #|         throw new TypeError("expected Float32Array arguments");
  #|       }
  #|       for (let i = 0; i < freqHz.length; i++) {
  #|         mag[i] = 0.5 + i * 0.25;
  #|         phase[i] = -0.125 * (i + 1);
  #|       }
  #|     }
  #|   }
  #|
  #|   class AnalyserNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.fftSize = opts.fftSize ?? 2048;
  #|       this.minDecibels = opts.minDecibels ?? -100;
  #|       this.maxDecibels = opts.maxDecibels ?? -30;
  #|       this.smoothingTimeConstant = opts.smoothingTimeConstant ?? 0.8;
  #|     }
  #|     get frequencyBinCount() { return this.fftSize >> 1; }
  #|     getByteFrequencyData(arr) { arr[0] = 123; arr[1] = 200; }
  #|     getByteTimeDomainData(arr) { arr[0] = 128; arr[1] = 250; }
  #|     getFloatFrequencyData(arr) {
  #|       if (!(arr instanceof Float32Array)) throw new TypeError("expected Float32Array");
  #|       if (arr.length > 0) arr[0] = -42.5;
  #|       if (arr.length > 1) arr[1] = -12.25;
  #|     }
  #|     getFloatTimeDomainData(arr) {
  #|       if (!(arr instanceof Float32Array)) throw new TypeError("expected Float32Array");
  #|       if (arr.length > 0) arr[0] = 0.25;
  #|       if (arr.length > 1) arr[1] = -0.75;
  #|     }
  #|   }
  #|
  #|   class DynamicsCompressorNode extends AudioNode {
  #|     constructor(ctx) {
  #|       super(ctx, 1, 1);
  #|       this.threshold = new AudioParam(-24);
  #|       this.knee = new AudioParam(30);
  #|       this.ratio = new AudioParam(12);
  #|       this.reduction = -3.0;
  #|       this.attack = new AudioParam(0.003);
  #|       this.release = new AudioParam(0.25);
  #|     }
  #|   }
  #|
  #|   class DelayNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.delayTime = new AudioParam(opts.delayTime ?? 0);
  #|     }
  #|   }
  #|
  #|   class StereoPannerNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.pan = new AudioParam(opts.pan ?? 0);
  #|     }
  #|   }
  #|
  #|   class ConvolverNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.buffer = opts.buffer ?? null;
  #|       this.normalize = !(opts.disableNormalization);
  #|     }
  #|   }
  #|
  #|   class AudioListener {
  #|     constructor() {
  #|       this.positionX = new AudioParam(0); this.positionY = new AudioParam(0); this.positionZ = new AudioParam(0);
  #|       this.forwardX = new AudioParam(0); this.forwardY = new AudioParam(0); this.forwardZ = new AudioParam(-1);
  #|       this.upX = new AudioParam(0); this.upY = new AudioParam(1); this.upZ = new AudioParam(0);
  #|     }
  #|     setPosition(x, y, z) { this.positionX.value = x; this.positionY.value = y; this.positionZ.value = z; }
  #|     setOrientation(x, y, z, ux, uy, uz) {
  #|       this.forwardX.value = x; this.forwardY.value = y; this.forwardZ.value = z;
  #|       this.upX.value = ux; this.upY.value = uy; this.upZ.value = uz;
  #|     }
  #|   }
  #|
  #|   class PannerNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.panningModel = opts.panningModel ?? "equalpower";
  #|       this.distanceModel = opts.distanceModel ?? "inverse";
  #|       this.positionX = new AudioParam(opts.positionX ?? 0);
  #|       this.positionY = new AudioParam(opts.positionY ?? 0);
  #|       this.positionZ = new AudioParam(opts.positionZ ?? 0);
  #|       this.orientationX = new AudioParam(opts.orientationX ?? 1);
  #|       this.orientationY = new AudioParam(opts.orientationY ?? 0);
  #|       this.orientationZ = new AudioParam(opts.orientationZ ?? 0);
  #|       this.refDistance = opts.refDistance ?? 1;
  #|       this.maxDistance = opts.maxDistance ?? 10000;
  #|       this.rolloffFactor = opts.rolloffFactor ?? 1;
  #|       this.coneInnerAngle = opts.coneInnerAngle ?? 360;
  #|       this.coneOuterAngle = opts.coneOuterAngle ?? 360;
  #|       this.coneOuterGain = opts.coneOuterGain ?? 0;
  #|     }
  #|     setPosition(x, y, z) { this.positionX.value = x; this.positionY.value = y; this.positionZ.value = z; }
  #|     setOrientation(x, y, z) { this.orientationX.value = x; this.orientationY.value = y; this.orientationZ.value = z; }
  #|   }
  #|
  #|   class PeriodicWave {
  #|     constructor(ctx, opts = {}) {
  #|       this.context = ctx;
  #|       this.real = opts.real ?? new Float32Array([0, 0]);
  #|       this.imag = opts.imag ?? new Float32Array([0, 1]);
  #|       this.disableNormalization = !!opts.disableNormalization;
  #|     }
  #|   }
  #|
  #|   class ChannelSplitterNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, opts.numberOfOutputs ?? 6);
  #|     }
  #|   }
  #|
  #|   class ChannelMergerNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, opts.numberOfInputs ?? 6, 1);
  #|     }
  #|   }
  #|
  #|   class WaveShaperNode extends AudioNode {
  #|     constructor(ctx, opts = {}) {
  #|       super(ctx, 1, 1);
  #|       this.curve = opts.curve ? new Float32Array(opts.curve) : null;
  #|       this.oversample = opts.oversample ?? "none";
  #|     }
  #|   }
  #|
  #|   class MockPort extends MockEventTarget {
  #|     constructor() { super(); this.posted = []; }
  #|     postMessage(msg) { this.posted.push(msg); }
  #|     start() {}
  #|     close() {}
  #|   }
  #|
  #|   class AudioWorklet {
  #|     constructor() { this.modules = []; this.port = new MockPort(); }
  #|     addModule(url, opts) { this.modules.push({ url, opts }); return Promise.resolve(); }
  #|   }
  #|
  #|   class AudioParamMap extends Map {}
  #|
  #|   class AudioWorkletNode extends AudioNode {
  #|     constructor(ctx, name, opts = {}) {
  #|       super(ctx, opts.numberOfInputs ?? 1, opts.numberOfOutputs ?? 1);
  #|       this.name = name;
  #|       this.options = opts;
  #|       const map = new AudioParamMap();
  #|       if (opts.parameterData) {
  #|         for (const [k, v] of Object.entries(opts.parameterData)) {
  #|           map.set(k, new AudioParam(v));
  #|         }
  #|       }
  #|       this.parameters = map;
  #|       this.port = new MockPort();
  #|       this.onprocessorerror = null;
  #|     }
  #|   }
  #|
  #|   class BaseAudioContext extends MockEventTarget {
  #|     constructor(sampleRate = 48000, channels = 2) {
  #|       super();
  #|       this.sampleRate = sampleRate;
  #|       this.currentTime = 0;
  #|       this.state = "running";
  #|       this.renderQuantumSize = 128;
  #|       this.onstatechange = null;
  #|       this.listener = new AudioListener();
  #|       this.destination = new AudioDestinationNode(this, channels);
  #|       this.audioWorklet = new AudioWorklet();
  #|       this._nodes = [];
  #|     }
  #|     createGain() { const n = new GainNode(this); this._nodes.push(n); return n; }
  #|     createOscillator() { const n = new OscillatorNode(this); this._nodes.push(n); return n; }
  #|     createBiquadFilter() { const n = new BiquadFilterNode(this); this._nodes.push(n); return n; }
  #|     createAnalyser() { const n = new AnalyserNode(this); this._nodes.push(n); return n; }
  #|     createDynamicsCompressor() { const n = new DynamicsCompressorNode(this); this._nodes.push(n); return n; }
  #|     createDelay(maxDelayTime = 1) { const n = new DelayNode(this, { maxDelayTime }); this._nodes.push(n); return n; }
  #|     createStereoPanner() { const n = new StereoPannerNode(this); this._nodes.push(n); return n; }
  #|     createConvolver() { const n = new ConvolverNode(this); this._nodes.push(n); return n; }
  #|     createPanner() { const n = new PannerNode(this); this._nodes.push(n); return n; }
  #|     createPeriodicWave(real, imag, constraints = {}) {
  #|       return new PeriodicWave(this, { real, imag, disableNormalization: constraints.disableNormalization });
  #|     }
  #|     createChannelSplitter(numberOfOutputs = 6) {
  #|       const n = new ChannelSplitterNode(this, { numberOfOutputs });
  #|       this._nodes.push(n);
  #|       return n;
  #|     }
  #|     createChannelMerger(numberOfInputs = 6) {
  #|       const n = new ChannelMergerNode(this, { numberOfInputs });
  #|       this._nodes.push(n);
  #|       return n;
  #|     }
  #|     createWaveShaper() {
  #|       const n = new WaveShaperNode(this);
  #|       this._nodes.push(n);
  #|       return n;
  #|     }
  #|     createBuffer(ch, len, sr) { return new AudioBuffer({ numberOfChannels: ch, length: len, sampleRate: sr }); }
  #|     createBufferSource() { const n = new AudioBufferSourceNode(this); this._nodes.push(n); return n; }
  #|     decodeAudioData(ab) {
  #|       if (!(ab instanceof ArrayBuffer)) {
  #|         return Promise.reject(new TypeError("decodeAudioData expects ArrayBuffer"));
  #|       }
  #|       const view = new Uint8Array(ab);
  #|       const len = Math.max(1, view.length);
  #|       const buf = new AudioBuffer({ numberOfChannels: 1, length: len, sampleRate: this.sampleRate });
  #|       const ch = buf.getChannelData(0);
  #|       for (let i = 0; i < view.length; i++) ch[i] = view[i] / 255;
  #|       return Promise.resolve(buf);
  #|     }
  #|   }
  #|
  #|   class AudioContext extends BaseAudioContext {
  #|     constructor(opts = {}) {
  #|       super(opts.sampleRate ?? 48000, 2);
  #|       this._options = opts;
  #|       this.baseLatency = 0.005;
  #|       this.outputLatency = 0.01;
  #|       this.sinkId = opts.sinkId ?? "";
  #|       this.onsinkchange = null;
  #|       this.onerror = null;
  #|     }
  #|     getOutputTimestamp() { return { contextTime: this.currentTime, performanceTime: 250.5 }; }
  #|     resume() { this.state = "running"; this.dispatchEvent({ type: "statechange" }); return Promise.resolve(); }
  #|     suspend() { this.state = "suspended"; this.dispatchEvent({ type: "statechange" }); return Promise.resolve(); }
  #|     close() { this.state = "closed"; this.dispatchEvent({ type: "statechange" }); return Promise.resolve(); }
  #|     setSinkId(sinkId) { this.sinkId = sinkId; this.dispatchEvent({ type: "sinkchange" }); return Promise.resolve(); }
  #|   }
  #|
  #|   class OfflineAudioContext extends BaseAudioContext {
  #|     constructor(a, b, c) {
  #|       let ch, len, sr;
  #|       if (typeof a === "object" && a !== null) {
  #|         ch = a.numberOfChannels ?? 1;
  #|         len = a.length;
  #|         sr = a.sampleRate;
  #|       } else {
  #|         ch = a; len = b; sr = c;
  #|       }
  #|       super(sr, ch);
  #|       this.length = len;
  #|       this.state = "suspended";
  #|       this.oncomplete = null;
  #|     }
  #|     startRendering(_chunkSize) {
  #|       const out = new AudioBuffer({
  #|         numberOfChannels: this.destination.maxChannelCount,
  #|         length: this.length,
  #|         sampleRate: this.sampleRate,
  #|       });
  #|       const ch0 = out.getChannelData(0);
  #|       const gainNode = this._nodes.find((n) => n instanceof GainNode);
  #|       const srcNode = this._nodes.find((n) => n instanceof AudioBufferSourceNode && n.buffer);
  #|       const oscNode = this._nodes.find((n) => n instanceof OscillatorNode);
  #|       for (let i = 0; i < this.length; i++) {
  #|         const t = i / this.sampleRate;
  #|         const g = gainNode ? gainNode.gain._valueAt(t) : 1.0;
  #|         let s = 0;
  #|         if (srcNode && srcNode.buffer) {
  #|           const sData = srcNode.buffer.getChannelData(0);
  #|           s = i < sData.length ? sData[i] : 0;
  #|         } else if (oscNode) {
  #|           s = 1.0;
  #|         }
  #|         ch0[i] = s * g;
  #|       }
  #|       this.state = "closed";
  #|       this.currentTime = this.length / this.sampleRate;
  #|       this.dispatchEvent({ type: "complete", renderedBuffer: out });
  #|       return Promise.resolve(out);
  #|     }
  #|     suspend(_t) { return Promise.resolve(); }
  #|     resume() { return Promise.resolve(); }
  #|     close() { this.state = "closed"; return Promise.resolve(); }
  #|   }
  #|
  #|   globalThis.BaseAudioContext = BaseAudioContext;
  #|   globalThis.AudioContext = AudioContext;
  #|   globalThis.OfflineAudioContext = OfflineAudioContext;
  #|   globalThis.AudioNode = AudioNode;
  #|   globalThis.AudioScheduledSourceNode = AudioScheduledSourceNode;
  #|   globalThis.AudioDestinationNode = AudioDestinationNode;
  #|   globalThis.AudioParam = AudioParam;
  #|   globalThis.AudioBuffer = AudioBuffer;
  #|   globalThis.AudioBufferSourceNode = AudioBufferSourceNode;
  #|   globalThis.GainNode = GainNode;
  #|   globalThis.OscillatorNode = OscillatorNode;
  #|   globalThis.BiquadFilterNode = BiquadFilterNode;
  #|   globalThis.AnalyserNode = AnalyserNode;
  #|   globalThis.DynamicsCompressorNode = DynamicsCompressorNode;
  #|   globalThis.DelayNode = DelayNode;
  #|   globalThis.StereoPannerNode = StereoPannerNode;
  #|   globalThis.ConvolverNode = ConvolverNode;
  #|   globalThis.AudioListener = AudioListener;
  #|   globalThis.PannerNode = PannerNode;
  #|   globalThis.PeriodicWave = PeriodicWave;
  #|   globalThis.ChannelSplitterNode = ChannelSplitterNode;
  #|   globalThis.ChannelMergerNode = ChannelMergerNode;
  #|   globalThis.WaveShaperNode = WaveShaperNode;
  #|   globalThis.AudioWorklet = AudioWorklet;
  #|   globalThis.AudioParamMap = AudioParamMap;
  #|   globalThis.AudioWorkletNode = AudioWorkletNode;
  #| }

///|
extern "js" fn uninstall_fake_webaudio() -> Unit =
  #| () => {
  #|   const saved = globalThis.__orig_webaudio || {};
  #|   for (const k of Object.keys(saved)) {
  #|     if (saved[k] === undefined) delete globalThis[k];
  #|     else globalThis[k] = saved[k];
  #|   }
  #|   delete globalThis.__orig_webaudio;
  #| }

///|
fn approx_eq(a : Double, b : Double, eps~ : Double = 0.0001) -> Bool {
  let diff = a - b
  diff >= -eps && diff <= eps
}

///|
test "WebAudio is_available guard and typed availability guards" {
  if !@WebAudio.is_available() {
    let e1 = try {
      ignore(@WebAudio.AudioContext::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e1.is_unavailable())
    let e2 = try {
      ignore(
        @WebAudio.AudioContext::new_with_options(
          @WebAudio.AudioContextOptions::new(sample_rate=44100.0),
        ),
      )
      panic()
    } catch {
      e => e
    }
    assert_true(e2.is_unavailable())
    let e3 = try {
      ignore(@WebAudio.OfflineAudioContext::create(1, 128, 48000.0))
      panic()
    } catch {
      e => e
    }
    assert_true(e3.is_unavailable())
  }
  install_fake_webaudio()
  assert_true(@WebAudio.is_available())
  let ctx = @WebAudio.AudioContext::new()
  let analyser = ctx.as_base_audio_context().create_analyser()
  let bins = FixedArray::make(4, b'\x00')
  analyser.get_byte_frequency_data(bins)
  assert_eq(bins[0], b'\x7b')
  assert_eq(bins[1], b'\xc8')
  uninstall_fake_webaudio()
}

///|
async test "WebAudio AudioContext lifecycle, sinkId, and state subscriptions" {
  install_fake_webaudio()
  let opts = @WebAudio.AudioContextOptions::new(
    latency_hint=@WebAudio.AudioContextLatencyHint::Interactive,
    sample_rate=44100.0,
    sink_id="default",
  )
  let ctx = @WebAudio.AudioContext::new_with_options(opts)
  assert_eq(ctx.sample_rate(), 44100.0)
  assert_true(ctx.state_enum() == @WebAudio.AudioContextState::Running)
  assert_eq(ctx.base_latency_opt(), Some(0.005))
  assert_eq(ctx.output_latency_opt(), Some(0.01))
  let ts = ctx.output_timestamp()
  assert_eq(ts.performance_time, 250.5)
  let mut state_changes = 0
  let sub = ctx.on_state_change(fn(_ev) { state_changes += 1 })
  ctx.suspend()
  assert_true(ctx.state_enum() == @WebAudio.AudioContextState::Suspended)
  ctx.resume_()
  assert_true(ctx.state_enum() == @WebAudio.AudioContextState::Running)
  sub.cancel()
  assert_false(sub.is_active())
  ctx.close()
  assert_true(ctx.state_enum() == @WebAudio.AudioContextState::Closed)
  assert_eq(state_changes, 2)
  ctx.set_sink_id_string("headphones")
  assert_eq(ctx.sink_id().cast(), "headphones")
  ctx.set_sink_id_none()
  assert_eq(ctx.sink_id()["type"].cast(), "none")
  uninstall_fake_webaudio()
}

///|
async test "WebAudio OfflineAudioContext graph, AudioParam scheduling, and decodeAudioBytes" {
  install_fake_webaudio()
  let bad_offline = try {
    ignore(@WebAudio.OfflineAudioContext::create(0, 128, 48000.0))
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_offline)
  let offline = @WebAudio.OfflineAudioContext::new_with_options(
    @WebAudio.OfflineAudioContextOptions::new(
      number_of_channels=1,
      length=8,
      sample_rate=8.0,
    ),
  )
  assert_true(offline.state_enum() == @WebAudio.AudioContextState::Suspended)
  let mut completed_len = 0
  let comp_sub = offline.on_complete(fn(buf_opt) {
    match buf_opt {
      Some(b) => completed_len = b.length()
      None => completed_len = -1
    }
  })
  // Build AudioBuffer from FixedArray[Double] and FixedArray[Float]
  let src_buf = offline.create_buffer(1, 8, 8.0)
  src_buf.copy_to_channel_doubles([1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0], 0)
  let src = offline.create_buffer_source()
  src.set_buffer_opt(Some(src_buf))
  src.configure_loop(true, start=0.0, end=1.0)
  assert_true(src.is_looping())
  assert_eq(src.loop_end(), 1.0)
  // Wire graph via IsAudioNode chaining: src -> gain -> biquad -> delay -> comp -> panner -> convolver -> destination
  let gain = offline.create_gain()
  let biquad = offline.create_biquad_filter()
  biquad.set_filter_type(@WebAudio.BiquadFilterType::Bandpass)
  assert_true(
    biquad.filter_type() == Some(@WebAudio.BiquadFilterType::Bandpass),
  )
  let delay = offline.create_delay(max_delay_time=2.0)
  let comp = offline.create_dynamics_compressor()
  let panner = offline.create_stereo_panner()
  let convolver = offline.create_convolver()
  convolver.set_buffer_opt(None)
  assert_true(convolver.buffer() is None)
  let osc = offline.create_oscillator()
  osc.set_oscillator_type(@WebAudio.OscillatorType::Sawtooth)
  assert_true(osc.oscillator_type() == Some(@WebAudio.OscillatorType::Sawtooth))
  @WebAudio.connect_param(osc, gain.gain())
  ignore(
    @WebAudio.connect_nodes(src, gain)
    |> @WebAudio.connect_nodes(biquad)
    |> @WebAudio.connect_nodes(delay)
    |> @WebAudio.connect_nodes(comp)
    |> @WebAudio.connect_nodes(panner)
    |> @WebAudio.connect_nodes(convolver)
    |> @WebAudio.connect_nodes(offline.destination()),
  )
  // Schedule AudioParam ramp from 0.0 at t=0.0 to 1.0 at t=1.0 (8 samples at 8 Hz -> sample 4 at t=0.5s is 0.5)
  let gp = gain.gain()
  gp.set_automation_rate_enum(@WebAudio.AutomationRate::KRate)
  assert_true(
    gp.automation_rate_enum() == Some(@WebAudio.AutomationRate::KRate),
  )
  ignore(
    gp
    .set_value_at_time(0.0, 0.0)
    .linear_ramp_to_value_at_time(1.0, 1.0)
    .exponential_ramp_to_value_at_time(0.5, 2.0)
    .set_target_at_time(0.25, 2.5, 0.1)
    .set_value_curve_floats(
      [Float::from_double(0.1), Float::from_double(0.9)],
      3.0,
      0.5,
    )
    .cancel_scheduled_values(2.0)
    .cancel_and_hold_at_time(1.5),
  )
  src.start(when=0.0, offset=0.0, duration=1.0)
  src.stop(when=1.0)
  let rendered = offline.start_rendering()
  comp_sub.cancel()
  assert_true(offline.state_enum() == @WebAudio.AudioContextState::Closed)
  assert_eq(completed_len, 8)
  let out_doubles = rendered.get_channel_doubles(0)
  assert_eq(out_doubles.length(), 8)
  assert_true(approx_eq(out_doubles[0], 0.0))
  assert_true(approx_eq(out_doubles[4], 0.5))
  // Also test decode_audio_bytes with immutable Bytes
  let encoded = Bytes::from_array([b'\x00', b'\xff', b'\x80', b'\x40'][:])
  let decoded = offline.decode_audio_bytes(encoded)
  assert_eq(decoded.length(), 4)
  let decoded_floats = decoded.get_channel_floats(0)
  assert_true(approx_eq(decoded_floats[1].to_double(), 1.0, eps=0.01))
  assert_eq(encoded[1], b'\xff')
  // Test BiquadFilterNode frequency response helpers
  let freqs : FixedArray[Double] = [100.0, 1000.0]
  let mags : FixedArray[Double] = [0.0, 0.0]
  let phases : FixedArray[Double] = [0.0, 0.0]
  biquad.get_frequency_response_doubles(freqs, mags, phases)
  assert_true(approx_eq(mags[0], 0.5))
  assert_true(approx_eq(mags[1], 0.75))
  assert_true(approx_eq(phases[0], -0.125))
  assert_true(approx_eq(phases[1], -0.25))
  uninstall_fake_webaudio()
}

///|
test "WebAudio AudioBuffer & AnalyserNode Float32Array/Double/Float helpers" {
  install_fake_webaudio()
  let ctx = @WebAudio.AudioContext::new()
  let buf = ctx.create_buffer(2, 4, 48000.0)
  let f32 = @ArrayBuffer.Float32Array::new(2)
  f32.as_any().set("0", @JsRuntime.any(0.25))
  f32.as_any().set("1", @JsRuntime.any(-0.5))
  buf.copy_to_channel_float32(f32, 1, buffer_offset=1)
  let read_f32 = @ArrayBuffer.Float32Array::new(2)
  buf.copy_from_channel_float32(read_f32, 1, buffer_offset=1)
  assert_true(approx_eq(read_f32.as_any().get_index(0).cast(), 0.25))
  assert_true(approx_eq(read_f32.as_any().get_index(1).cast(), -0.5))
  let dst_f : FixedArray[Float] = [
    Float::from_double(0.0),
    Float::from_double(0.0),
  ]
  buf.copy_from_channel_floats(dst_f, 1, buffer_offset=1)
  assert_true(approx_eq(dst_f[0].to_double(), 0.25))
  assert_true(approx_eq(dst_f[1].to_double(), -0.5))
  let dst_d : FixedArray[Double] = [0.0, 0.0]
  buf.copy_from_channel_doubles(dst_d, 1, buffer_offset=1)
  assert_true(approx_eq(dst_d[0], 0.25))
  let analyser = ctx.create_analyser()
  analyser.set_fft_size(8)
  assert_eq(analyser.frequency_bin_count(), 4)
  let bf = analyser.read_byte_frequency_data()
  assert_eq(bf.length(), 4)
  assert_eq(bf[0], b'\x7b')
  let bt = analyser.read_byte_time_domain_data()
  assert_eq(bt.length(), 8)
  assert_eq(bt[0], b'\x80')
  let ff = analyser.read_float_frequency_data()
  assert_eq(ff.length(), 4)
  assert_true(approx_eq(ff[0], -42.5))
  let ft = analyser.read_float_time_domain_data()
  assert_eq(ft.length(), 8)
  assert_true(approx_eq(ft[1], -0.75))
  let ff_floats = FixedArray::make(2, Float::from_double(0.0))
  analyser.get_float_frequency_data_floats(ff_floats)
  assert_true(approx_eq(ff_floats[1].to_double(), -12.25))
  let onended_count : Ref[Int32] = { val: 0, }
  let osc = ctx.create_oscillator()
  let ended_sub = osc.on_ended(fn(_e) { onended_count.val += 1 })
  osc.as_event_target().dispatch_event(@Event.Event::new("ended")) |> ignore
  ended_sub.cancel()
  assert_eq(onended_count.val, 1)
  uninstall_fake_webaudio()
}

///|
test "WebAudio PannerNode, PeriodicWave, ChannelSplitter/Merger, and WaveShaperNode" {
  install_fake_webaudio()
  let ctx = @WebAudio.AudioContext::new()
  let base = ctx.as_base_audio_context()
  // PannerNode 3D spatialization
  let panner = @WebAudio.PannerNode::new(
    base,
    panning_model=@WebAudio.PanningModelType::Hrtf,
    distance_model=@WebAudio.DistanceModelType::Exponential,
    position_x=1.5,
    ref_distance=2.0,
    max_distance=50.0,
    rolloff_factor=1.5,
  )
  assert_true(panner.panning_model() == Some(@WebAudio.PanningModelType::Hrtf))
  assert_true(
    panner.distance_model() == Some(@WebAudio.DistanceModelType::Exponential),
  )
  assert_true(approx_eq(panner.position_x().value(), 1.5))
  panner.set_position(2.0, 3.0, -4.0)
  panner.set_orientation(0.0, 0.0, -1.0)
  assert_true(approx_eq(panner.position_z().value(), -4.0))
  assert_true(approx_eq(panner.orientation_z().value(), -1.0))
  panner.set_cone_inner_angle(90.0)
  panner.set_cone_outer_angle(180.0)
  panner.set_cone_outer_gain(0.25)
  assert_eq(panner.cone_inner_angle(), 90.0)
  assert_eq(panner.cone_outer_angle(), 180.0)
  assert_eq(panner.cone_outer_gain(), 0.25)
  let panner2 = ctx.create_panner()
  panner2.set_panning_model(@WebAudio.PanningModelType::EqualPower)
  panner2.set_distance_model(@WebAudio.DistanceModelType::Linear)
  assert_true(
    panner2.panning_model() == Some(@WebAudio.PanningModelType::EqualPower),
  )
  // PeriodicWave + OscillatorNode::set_periodic_wave
  let wave = ctx.create_periodic_wave(
    [0.0, 0.5],
    [0.0, 1.0],
    disable_normalization=true,
  )
  assert_true(@WebAudio.PeriodicWave::cast(wave) is Some(_))
  let osc = ctx.create_oscillator()
  osc.set_periodic_wave(wave)
  assert_true(osc.oscillator_type() == Some(@WebAudio.OscillatorType::Custom))
  let wave2 = @WebAudio.PeriodicWave::new(base, real=[0.0, 0.25], imag=[
    0.0, 0.75,
  ])
  assert_true(@WebAudio.PeriodicWave::cast(wave2) is Some(_))
  // ChannelSplitterNode & ChannelMergerNode
  let splitter = ctx.create_channel_splitter(number_of_outputs=4)
  assert_eq(splitter.number_of_outputs(), 4)
  let merger = ctx.create_channel_merger(number_of_inputs=4)
  assert_eq(merger.number_of_inputs(), 4)
  ignore(@WebAudio.connect_nodes(splitter, merger, output=1, input=0))
  let bad_split = try {
    ignore(ctx.create_channel_splitter(number_of_outputs=0))
    false
  } catch {
    e => e.name() == "RangeError"
  }
  assert_true(bad_split)
  // WaveShaperNode
  let shaper = ctx.create_wave_shaper()
  assert_true(shaper.curve_doubles() is None)
  assert_true(shaper.oversample() == Some(@WebAudio.OverSampleType::None_))
  shaper.set_curve_doubles(Some([-1.0, 0.0, 1.0]))
  shaper.set_oversample(@WebAudio.OverSampleType::FourX)
  assert_true(shaper.oversample() == Some(@WebAudio.OverSampleType::FourX))
  let curve = shaper.curve_doubles().unwrap()
  assert_eq(curve.length(), 3)
  assert_true(approx_eq(curve[0], -1.0))
  shaper.set_curve_f32(None)
  assert_true(shaper.curve_f32() is None)
  let shaper2 = @WebAudio.WaveShaperNode::new(
    base,
    curve=[0.0, 0.5],
    oversample=@WebAudio.OverSampleType::TwoX,
  )
  assert_true(shaper2.oversample() == Some(@WebAudio.OverSampleType::TwoX))
  ignore(
    @WebAudio.connect_nodes(osc, shaper)
    |> @WebAudio.connect_nodes(panner)
    |> @WebAudio.connect_nodes(ctx.destination()),
  )
  uninstall_fake_webaudio()
}

///|
async test "WebAudio AudioWorklet and AudioWorkletNode" {
  install_fake_webaudio()
  let ctx = @WebAudio.AudioContext::new()
  let worklet = match ctx.audio_worklet() {
    Some(w) => w
    None => fail("expected audioWorklet")
  }
  assert_true(worklet.port() is Some(_))
  worklet.add_module(
    "https://example.com/proc-🎵.js",
    credentials="same-origin",
  )
  let mods = worklet.as_any().get_prop("modules")
  assert_eq(mods.get_prop("length").cast(), 1)
  assert_eq(
    mods.get_index(0).get_prop("url").cast(),
    "https://example.com/proc-🎵.js",
  )
  let node = @WebAudio.AudioWorkletNode::new(
    ctx.as_base_audio_context(),
    "gain-proc",
    number_of_inputs=1,
    number_of_outputs=1,
    output_channel_count=[2],
    parameter_data=[("gain", 0.5)],
  )
  let params = node.parameters()
  assert_eq(params.size(), 1)
  assert_true(params.has("gain"))
  assert_false(params.has("missing"))
  assert_true(params.get("missing") is None)
  match params.get("gain") {
    Some(p) => assert_true(approx_eq(p.value(), 0.5))
    None => fail("expected gain param")
  }
  assert_eq(params.keys(), ["gain"])
  node.port().post_message_with_options(@JsRuntime.any("ping"))
  assert_eq(node.port().as_any().get_prop("posted").get_index(0).cast(), "ping")
  let err_count : Ref[Int32] = { val: 0, }
  let err_sub = node.on_processor_error(fn(_ev) { err_count.val += 1 })
  node.as_event_target().dispatch_event(@Event.Event::new("processorerror"))
  |> ignore
  err_sub.cancel()
  assert_eq(err_count.val, 1)
  ignore(@WebAudio.connect_nodes(node, ctx.destination()))
  // Null-safety when audioWorklet is absent on a host
  ctx.as_any().set_prop("audioWorklet", @JsRuntime.null())
  assert_true(ctx.audio_worklet() is None)
  uninstall_fake_webaudio()
}

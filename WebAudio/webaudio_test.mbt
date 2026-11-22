///|
extern "js" fn install_fake_webaudio() -> Unit =
  #| () => {
  #|   globalThis.__orig_AudioContext = globalThis.AudioContext;
  #|   globalThis.__orig_AnalyserNode = globalThis.AnalyserNode;
  #|   globalThis.AudioContext = class AudioContext {
  #|     constructor() { this.sampleRate = 48000; }
  #|     createAnalyser() { return new AnalyserNode(this); }
  #|   };
  #|   globalThis.AnalyserNode = class AnalyserNode {
  #|     constructor(_ctx) { this.fftSize = 2048; }
  #|     getByteFrequencyData(arr) { arr[0] = 123; arr[1] = 200; }
  #|   };
  #| }

///|
extern "js" fn uninstall_fake_webaudio() -> Unit =
  #| () => {
  #|   if (globalThis.__orig_AudioContext === undefined) delete globalThis.AudioContext; else globalThis.AudioContext = globalThis.__orig_AudioContext;
  #|   if (globalThis.__orig_AnalyserNode === undefined) delete globalThis.AnalyserNode; else globalThis.AnalyserNode = globalThis.__orig_AnalyserNode;
  #|   delete globalThis.__orig_AudioContext;
  #|   delete globalThis.__orig_AnalyserNode;
  #| }

///|
test "WebAudio is_available guard and AnalyserNode FixedArray[Byte]" {
  if !@WebAudio.is_available() {
    let e = try {
      ignore(@WebAudio.AudioContext::new())
      panic()
    } catch {
      e => e
    }
    assert_true(e.is_unavailable())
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

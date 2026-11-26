///|
/// - **Overlay**: raii-async
/// Habit helper (API_CONSISTENCY.md D6/S5): `emitter.on(name, …)` with a
/// typed closure receiving the emitted arguments; `cancel()` calls
/// `emitter.off(name, listener)`. `once=true` uses `emitter.once`.
/// Docs: https://nodejs.org/api/events.html
pub fn EventEmitter::on_event(
  self : EventEmitter,
  name : String,
  handler : (Array[@JsRuntime.Any]) -> Unit,
  once~ : Bool = false,
) -> @JsRuntime.Subscription {
  let fired : Ref[Bool] = { val: false, }
  let listener = @JsRuntime.from_fn_rest(fn(args) {
    if once {
      fired.val = true
    }
    handler(args)
  })
  let raw = self.as_any()
  ignore(
    raw.call(if once { "once" } else { "on" }, [@JsRuntime.any(name), listener]),
  )
  let active : Ref[Bool] = { val: true, }
  @JsRuntime.Subscription::new(
    fn() {
      active.val = false
      ignore(raw.call("off", [@JsRuntime.any(name), listener]))
    },
    is_active=fn() { active.val && !fired.val },
  )
}

///|
/// Emit `event` with `args` (`emitter.emit(event, ...args)`).
/// Docs: https://nodejs.org/api/events.html
pub fn EventEmitter::emit_args(
  self : EventEmitter,
  event : String,
  args : ArrayView[@JsRuntime.Any],
) -> Bool raise @JsRuntime.JsError {
  let call_args : Array[@JsRuntime.Any] = [@JsRuntime.any(event)]
  for a in args {
    call_args.push(a)
  }
  @JsRuntime.try_sync(fn() {
    self.as_any().call("emit", FixedArray::from_array(call_args[:]))
  }).cast()
}

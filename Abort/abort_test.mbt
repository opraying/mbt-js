///|
fn returned_controller() -> @Abort.AbortController raise @JsRuntime.JsError {
  @Abort.AbortController::AbortController()
}

///|
fn returned_signal(controller : @Abort.AbortController) -> @Abort.AbortSignal {
  controller.signal()
}

///|
test "new controller signal is not aborted" {
  let signal = returned_signal(returned_controller())
  assert_false(signal.aborted())
}

///|
test "abort marks signal aborted" {
  let controller = returned_controller()
  controller.abort()
  assert_true(returned_signal(controller).aborted())
}

///|
test "AbortSignal.abort is already aborted" {
  let signal = @Abort.AbortSignal::abort()
  assert_true(signal.aborted())
}

///|
test "throw_if_aborted on aborted signal" {
  let live = returned_signal(returned_controller())
  live.throw_if_aborted()
  assert_false(live.aborted())
  let aborted = @Abort.AbortSignal::abort()
  assert_true(aborted.aborted())
  let threw = try {
    aborted.throw_if_aborted()
    false
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => {
      ignore(message)
      true
    }
  }
  assert_true(threw)
}

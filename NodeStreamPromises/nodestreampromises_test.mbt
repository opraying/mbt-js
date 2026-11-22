///|
async test "finished rejects a non-stream" {
  let threw = try {
    @NodeStreamPromises.finished(@JsRuntime.any(1))
    false
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => {
      ignore(message)
      true
    }
  }
  assert_true(threw)
}

///|
async test "pipeline rejects a non-stream" {
  let threw = try {
    @NodeStreamPromises.pipeline(@JsRuntime.any(1), @JsRuntime.any(2))
    false
  } catch {
    @JsRuntime.JsError::Thrown(message~, ..) => {
      ignore(message)
      true
    }
  }
  assert_true(threw)
}

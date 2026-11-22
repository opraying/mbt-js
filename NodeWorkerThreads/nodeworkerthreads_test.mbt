///|
test "is_main_thread on the test runner" {
  assert_eq(@NodeWorkerThreads.is_main_thread(), true)
  let _w : @NodeWorkerThreads.ThreadWorker? = None
  ignore(@NodeWorkerThreads.parent_port())
  ignore(@NodeWorkerThreads.worker_data())
  ignore(@NodeWorkerThreads.thread_id())
}

///|
test "eval worker terminate" {
  try {
    let w = @NodeWorkerThreads.ThreadWorker::ThreadWorker(
      "process.exit(0)",
      options=@JsRuntime.json_parse("{\"eval\":true}"),
    )
    w.unref()
    w.terminate()
  } catch {
    _ => ()
  }
}

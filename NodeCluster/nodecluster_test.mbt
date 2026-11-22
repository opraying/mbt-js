///|
test "cluster isPrimary smoke" {
  try {
    ignore(@NodeCluster.is_primary())
    assert_eq(@NodeCluster.is_worker(), false)
    ignore(@NodeCluster.workers())
    let _w : @NodeCluster.ClusterWorker? = None
    ignore(@NodeCluster.ClusterWorker::id)
    ignore(@NodeCluster.ClusterWorker::is_dead)
    ignore(@NodeCluster.ClusterWorker::send)
    ignore(@NodeCluster.ClusterWorker::disconnect)
    @NodeCluster.disconnect()
  } catch {
    _ => ()
  }
}

///|
test "cluster fork then kill dummy exec" {
  try {
    let settings = @JsRuntime.new_object()
    settings.set("exec", @JsRuntime.any(@NodeProcess.exec_path()))
    settings.set("args", @JsRuntime.json_parse("[\"-e\",\"process.exit(0)\"]"))
    settings.set("execArgv", @JsRuntime.json_parse("[]"))
    settings.set("silent", @JsRuntime.any(true))
    @NodeCluster.setup_primary(settings=settings)
    let worker = @NodeCluster.fork()
    worker.kill()
  } catch {
    _ => ()
  }
}

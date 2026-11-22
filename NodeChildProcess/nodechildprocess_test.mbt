///|
test "exec_sync true" {
  let out = @NodeChildProcess.exec_sync("true")
  ignore(out)
}

///|
test "spawn_sync true" {
  ignore(@NodeChildProcess.spawn_sync("true"))
}

///|
test "spawn true" {
  ignore(@NodeChildProcess.spawn("true"))
  ignore(@NodeChildProcess.spawn("true", args=@JsRuntime.json_parse("[]")))
  let child = @NodeChildProcess.spawn(
    "true",
    args=@JsRuntime.json_parse("[]"),
    options=@JsRuntime.json_parse("{\"stdio\":\"ignore\"}"),
  )
  child.unref()
  ignore(child.pid())
  ignore(child.stdout())
  ignore(child.stderr())
  ignore(child.stdio())
  ignore(child.kill())
}

///|
test "execFileSync true" {
  ignore(@NodeChildProcess.exec_file_sync("true"))
}

///|
async test "exec true" {
  ignore(@NodeChildProcess.exec("true"))
  ignore(@NodeChildProcess.exec_file("true"))
}

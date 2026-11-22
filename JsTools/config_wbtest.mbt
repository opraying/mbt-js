///|
test "translation-config.toml overload is read" {
  let cfg = read_config("WebAssembly")
  match cfg.overload.get("instantiate") {
    Some(n) => assert_eq(n, "from_module")
    None => fail("expected [overload] instantiate = from_module")
  }
}

///|
test "translation-config.toml rename is read" {
  let cfg = read_config("Event")
  match cfg.rename.get("srcElement") {
    Some(n) => assert_eq(n, "source_element")
    None => fail("expected [rename] srcElement = source_element")
  }
}

///|
test "phase 3 node modules keep node: specifiers" {
  assert_eq(read_config("NodeFsPromises").js_module, "node:fs/promises")
  assert_eq(read_config("NodeDns").js_module, "node:dns/promises")
  assert_eq(read_config("NodeTimers").js_module, "node:timers/promises")
  assert_eq(read_config("NodeCrypto").js_module, "node:crypto")
  assert_eq(read_config("NodeWorkerThreads").js_module, "node:worker_threads")
  assert_eq(read_config("NodeAssert").js_module, "node:assert")
  assert_eq(read_config("NodeStreamPromises").js_module, "node:stream/promises")
  assert_eq(read_config("NodeStringDecoder").js_module, "node:string_decoder")
  assert_eq(read_config("NodeCluster").js_module, "node:cluster")
  assert_eq(read_config("NodeVm").js_module, "node:vm")
  assert_eq(read_config("NodeHttp2").js_module, "node:http2")
  assert_eq(read_config("NodeDgram").js_module, "node:dgram")
  assert_eq(read_config("NodeTty").js_module, "node:tty")
}

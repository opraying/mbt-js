///|
test "platform and dirs are non-empty" {
  assert_true(@NodeOs.platform().length() > 0)
  assert_true(@NodeOs.homedir().length() > 0)
  assert_true(@NodeOs.tmpdir().length() > 0)
  assert_true(@NodeOs.eol().length() > 0)
}

///|
test "cpus arch hostname endianness" {
  assert_true(@NodeOs.cpus().length() > 0)
  ignore(@NodeOs.network_interfaces())
  assert_true(@NodeOs.endianness().length() > 0)
  assert_true(@NodeOs.arch().length() > 0)
  assert_true(@NodeOs.hostname().length() > 0)
  ignore(@NodeOs.freemem())
  ignore(@NodeOs.totalmem())
  ignore(@NodeOs.uptime())
  ignore(@NodeOs.loadavg())
  assert_true(@NodeOs.type_().length() > 0)
  assert_true(@NodeOs.release().length() > 0)
  ignore(@NodeOs.user_info())
  assert_true(@NodeOs.available_parallelism() > 0)
}

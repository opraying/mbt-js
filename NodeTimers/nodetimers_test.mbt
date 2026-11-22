///|
async test "set_timeout resolves" {
  @NodeTimers.set_timeout(1)
  @NodeTimers.set_immediate()
}

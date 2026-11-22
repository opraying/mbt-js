///|
async test "navigator.permissions skipped when missing" {
  let nav = @JsRuntime.global_this().get("navigator")
  if @JsRuntime.is_undefined(nav) ||
    @JsRuntime.is_undefined(nav.get("permissions")) {
    ()
  } else {
    let status = @Permissions.query(name="persistent-storage")
    ignore(status.state())
    ignore(status.name())
  }
}

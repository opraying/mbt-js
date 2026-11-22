///|
/// Read `navigator.clipboard`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/clipboard
pub fn navigator_clipboard(
  nav : @Navigator.Navigator,
) -> Clipboard? raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.identity_option(nav.as_any()["clipboard"])
}

///|
/// Read `navigator.permissions`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/permissions
pub fn navigator_permissions(
  nav : @Navigator.Navigator,
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.identity_option(nav.as_any()["permissions"])
}

///|
/// Read `navigator.wakeLock`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/wakeLock
pub fn navigator_wake_lock(
  nav : @Navigator.Navigator,
) -> WakeLock? raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.identity_option(nav.as_any()["wakeLock"])
}

///|
/// Read `navigator.geolocation`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Navigator/geolocation
pub fn navigator_geolocation(
  nav : @Navigator.Navigator,
) -> Geolocation? raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.identity_option(nav.as_any()["geolocation"])
}

///|
/// Calls `window.showOpenFilePicker(options?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/showOpenFilePicker
pub async fn show_open_file_picker(
  multiple? : Bool,
  exclude_accept_all_option? : Bool,
) -> Array[@StorageManager.FileSystemFileHandle] raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  if multiple is Some(m) {
    opts.set("multiple", @JsRuntime.any(m))
  }
  if exclude_accept_all_option is Some(ex) {
    opts.set("excludeAcceptAllOption", @JsRuntime.any(ex))
  }
  let p : @JsRuntime.Promise[FixedArray[@StorageManager.FileSystemFileHandle]] = @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      @JsRuntime.global_this().call("showOpenFilePicker", [opts])
    }),
  )
  Array::from_fixed_array(p.wait())
}

///|
/// Calls `window.showSaveFilePicker(options?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/showSaveFilePicker
pub async fn show_save_file_picker(
  suggested_name? : String,
) -> @StorageManager.FileSystemFileHandle raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  if suggested_name is Some(n) {
    opts.set("suggestedName", @JsRuntime.any(n))
  }
  let p : @JsRuntime.Promise[@StorageManager.FileSystemFileHandle] = @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      @JsRuntime.global_this().call("showSaveFilePicker", [opts])
    }),
  )
  p.wait()
}

///|
/// Calls `window.showDirectoryPicker(options?)`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/showDirectoryPicker
pub async fn show_directory_picker(
  mode? : String,
) -> @StorageManager.FileSystemDirectoryHandle raise @JsRuntime.JsError {
  require_available()
  let opts = @JsRuntime.new_object()
  if mode is Some(m) {
    opts.set("mode", @JsRuntime.any(m))
  }
  let p : @JsRuntime.Promise[@StorageManager.FileSystemDirectoryHandle] = @JsRuntime.from_any(
    @JsRuntime.try_sync(fn() {
      @JsRuntime.global_this().call("showDirectoryPicker", [opts])
    }),
  )
  p.wait()
}

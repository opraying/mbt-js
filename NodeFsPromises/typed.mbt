///|
/// - **Overlay**: raii-async
/// Asynchronous `fs.promises.stat(path)` returning typed `@NodeFs.Stats`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/fs.html
pub async fn stat_typed(
  path : String,
) -> @NodeFs.Stats raise @JsRuntime.JsError {
  @NodeFs.Stats::from_any(stat(path))
}

///|
/// Asynchronous `fs.promises.lstat(path)` returning typed `@NodeFs.Stats`.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/fs.html
pub async fn lstat_typed(
  path : String,
) -> @NodeFs.Stats raise @JsRuntime.JsError {
  @NodeFs.Stats::from_any(lstat(path))
}

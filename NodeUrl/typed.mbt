///|
/// - **Overlay**: builder-values
/// Convert a `@Url.URL` (`file://...`) directly into a platform filesystem path.
/// Since: outside the WinterTC baseline; check is_available().
/// Docs: https://nodejs.org/api/url.html#urlfileurltopathurl-options
pub fn file_url_to_path_url(url : @Url.URL) -> String raise @JsRuntime.JsError {
  file_url_to_path(url.href())
}

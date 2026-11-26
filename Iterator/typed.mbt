///|
/// - **Overlay**: stdlib-traits
/// Convert a host iterator into a MoonBit `Iter`. Collects via `to_array`
/// so infinite iterators must be bounded first (`take` / `drop`).
pub fn Iterator::iter(
  self : Iterator,
) -> Iter[@JsRuntime.Any] raise @JsRuntime.JsError {
  self.to_array().iter()
}

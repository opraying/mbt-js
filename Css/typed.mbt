///|
/// Typed `Document.styleSheets` helper.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Document/styleSheets
pub fn document_style_sheets(doc : @Dom.Document) -> StyleSheetList raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.from_any(doc.as_any()["styleSheets"])
}

///|
/// Typed `Document.fonts` helper.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Document/fonts
pub fn document_fonts(doc : @Dom.Document) -> FontFaceSet raise @JsRuntime.JsError {
  require_available()
  @JsRuntime.from_any(doc.as_any()["fonts"])
}

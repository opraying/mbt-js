///|
/// Generate per-package `<Pkg>/README.md`.

///|
pub fn package_readme(cfg : PackageConfig, type_names : Array[String]) -> String {
  let docs = if cfg.docs_url.is_empty() {
    ""
  } else {
    "\nSpec: [documentation](\{cfg.docs_url}).\n"
  }
  let mut types = ""
  if !type_names.is_empty() {
    types = "\n## Types\n\n"
    for n in type_names {
      types = types + "- `\{n}`\n"
    }
  }
  "# \{cfg.pkg}\n\nGenerated MoonBit bindings for JavaScript host `\{cfg.pkg}` APIs.\{docs}\{types}\nPart of [opraying/js](../README.md). Do not edit `*.generated.mbt` or this README by hand.\n"
}

///|
pub fn write_package_readme(cfg : PackageConfig, type_names : Array[String]) -> Unit {
  let path = "\{cfg.pkg}/README.md"
  let content = package_readme(cfg, type_names)
  match read_utf8_file(path) {
    Ok(cur) => if cur == content { return }
    Err(_) => ()
  }
  ignore(write_utf8_file(path, content))
}
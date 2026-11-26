///|
/// Generate per-package `<Pkg>/README.md`.

///|
fn availability_line(pkg : String) -> String {
  if is_guarded_pkg(pkg) {
    let host = if is_node_pkg(pkg) {
      "Node.js (and Node-compatible hosts)"
    } else if is_bun_pkg(pkg) {
      "Bun"
    } else {
      "hosts that provide it (browsers; some server runtimes)"
    }
    "Availability: outside the WinterTC baseline, for \{host}. Check `@\{pkg}.is_available()`; on other hosts every constructor, static and free function raises `JsError` `NotSupportedError` (`is_unavailable()`)."
  } else {
    "Availability: baseline (ECMA-262 + WinterTC Minimum Common API): every supported JavaScript host."
  }
}

///|
pub fn package_readme(
  cfg : PackageConfig,
  type_names : Array[String],
) -> String {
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
  "# \{cfg.pkg}\n\nGenerated MoonBit bindings for JavaScript host `\{cfg.pkg}` APIs.\n\n\{availability_line(cfg.pkg)}\n\{docs}\{types}\nPart of [opraying/js](../README.md). Do not edit `*.generated.mbt` or this README by hand.\n"
}

///|
pub fn write_package_readme(
  cfg : PackageConfig,
  type_names : Array[String],
) -> Unit {
  let path = "\{cfg.pkg}/README.md"
  let content = package_readme(cfg, type_names)
  match read_utf8_file(path) {
    Ok(cur) => if cur == content { return }
    Err(_) => ()
  }
  ignore(write_utf8_file(path, content))
}

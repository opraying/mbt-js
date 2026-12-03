///|
/// Emit-stamp cache under `_cache/emit-stamps/<Pkg>.stamp`.

///|
pub const EMIT_SCHEMA : String = "14"

///|
fn stamp_path(pkg : String) -> String {
  "_cache/emit-stamps/\{pkg}.stamp"
}

///|
pub fn compute_stamp(pkg : String, input_paths : Array[String]) -> String {
  let buf = StringBuilder()
  buf.write_string("schema=")
  buf.write_string(EMIT_SCHEMA)
  buf.write_char('\n')
  buf.write_string("pkg=")
  buf.write_string(pkg)
  buf.write_char('\n')
  let sorted = input_paths.copy()
  sorted.sort()
  for p in sorted {
    buf.write_string(p)
    buf.write_char('=')
    buf.write_string(file_fingerprint(p))
    buf.write_char('\n')
  }
  buf.to_string()
}

///|
pub fn stamp_matches(pkg : String, expected : String) -> Bool {
  let sp = stamp_path(pkg)
  if !file_exists(sp) {
    return false
  }
  match read_utf8_file(sp) {
    Ok(cur) => cur == expected
    Err(_) => false
  }
}

///|
pub fn write_stamp(pkg : String, stamp : String) -> Unit {
  mkdir_p("_cache/emit-stamps")
  ignore(write_utf8_file(stamp_path(pkg), stamp))
}

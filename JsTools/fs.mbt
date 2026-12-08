///|
/// Node.js `fs` helpers for the JsTools CLI (`supported_targets = "js"` only).

///|
extern "js" fn ffi_file_exists(path : String) -> Bool =
  #| (path) => (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule("node:fs") : require("node:fs")).existsSync(path)

///|
extern "js" fn ffi_read_file(path : String) -> String =
  #| (path) => (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule("node:fs") : require("node:fs")).readFileSync(path, "utf8")

///|
extern "js" fn ffi_write_file(path : String, contents : String) -> Bool =
  #| (path, contents) => { try { const get = (id) => (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule(id) : require(id)); const p = get("node:path"); const f = get("node:fs"); if (f.existsSync(path)) { try { if (f.readFileSync(path, "utf8") === contents) return true; } catch(_) {} } f.mkdirSync(p.dirname(path), {recursive:true}); f.writeFileSync(path, contents, "utf8"); return true; } catch(e) { return false; } }

///|
extern "js" fn ffi_mkdir_p(path : String) -> Unit =
  #| (path) => (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule("node:fs") : require("node:fs")).mkdirSync(path, { recursive: true })

///|
extern "js" fn ffi_symlink(link_path : String, target_rel : String) -> Bool =
  #| (linkPath, targetRel) => { try { const get = (id) => (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule(id) : require(id)); const f = get("node:fs"); const p = get("node:path"); const abs = p.resolve(p.dirname(linkPath), targetRel); try { if (f.readlinkSync(linkPath) === abs) return true; } catch(_) {} try { f.unlinkSync(linkPath); } catch(_) {} f.symlinkSync(abs, linkPath); return true; } catch(e) { return false; } }

///|
extern "js" fn ffi_unlink(path : String) -> Unit =
  #| (path) => { try { (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule("node:fs") : require("node:fs")).unlinkSync(path); } catch(e) {} }

///|
extern "js" fn ffi_file_fingerprint(path : String) -> String =
  #| (path) => { const f = (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule("node:fs") : require("node:fs")); if (!f.existsSync(path)) return ""; const st = f.statSync(path); return st.size + ":" + st.mtimeMs; }

///|
extern "js" fn ffi_readdir(path : String) -> FixedArray[String] =
  #| (path) => { try { return (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule("node:fs") : require("node:fs")).readdirSync(path); } catch(e) { return []; } }

///|
extern "js" fn ffi_now_us() -> Double =
  #| () => Date.now() * 1000.0

///|
/// Runs `moonfmt -file-type <kind> -` on `source` (stdin to stdout). Returns ""
/// when moonfmt is missing or fails, so the caller can fall back to the raw text.
extern "js" fn ffi_moonfmt(source : String, kind : String) -> String =
  #| (source, kind) => { try { const get = (id) => (typeof process === "object" && process !== null && typeof process.getBuiltinModule === "function" ? process.getBuiltinModule(id) : require(id)); const cp = get("node:child_process"); const p = get("node:path"); const f = get("node:fs"); const home = process.env.HOME || ""; const local = p.join(home, ".moon", "bin", "moonfmt"); const bin = home !== "" && f.existsSync(local) ? local : "moonfmt"; const r = cp.spawnSync(bin, ["-file-type", kind, "-"], { input: source, encoding: "utf8", maxBuffer: 1 << 30 }); return r.status === 0 && typeof r.stdout === "string" ? r.stdout : ""; } catch (e) { return ""; } }

///|
/// `source` as moonfmt would write it (`kind`: "mbt" or "pkg"), so emitted files
/// are byte-identical to what `scripts/check-fmt.sh` accepts and `generate` is
/// idempotent with moonfmt. Falls back to `source` when moonfmt is unavailable;
/// `js-build.sh generate` still finishes with `check-fmt.sh write`.
fn moonfmt_source(source : String, kind : String) -> String {
  let out = ffi_moonfmt(source, kind)
  if out == "" {
    source
  } else {
    out
  }
}

///|
pub fn file_exists(path : String) -> Bool {
  ffi_file_exists(path)
}

///|
pub fn read_utf8_file(path : String) -> Result[String, String] {
  if !file_exists(path) {
    Err("read failed: \{path}")
  } else {
    Ok(ffi_read_file(path))
  }
}

///|
pub fn write_utf8_file(
  path : String,
  contents : String,
) -> Result[Unit, String] {
  if ffi_write_file(path, contents) {
    Ok(())
  } else {
    Err("write failed: \{path}")
  }
}

///|
pub fn mkdir_p(path : String) -> Unit {
  ffi_mkdir_p(path)
}

///|
pub fn symlink(link_path : String, target_rel : String) -> Result[Unit, String] {
  if ffi_symlink(link_path, target_rel) {
    Ok(())
  } else {
    Err("symlink failed: \{link_path} -> \{target_rel}")
  }
}

///|
pub fn unlink(path : String) -> Unit {
  ffi_unlink(path)
}

///|
pub fn file_fingerprint(path : String) -> String {
  ffi_file_fingerprint(path)
}

///|
pub fn list_dir(path : String) -> Array[String] {
  let raw = ffi_readdir(path)
  let out : Array[String] = []
  for i = 0; i < raw.length(); i = i + 1 {
    out.push(raw[i])
  }
  out.sort()
  out
}

///|
pub fn now_us() -> Double {
  ffi_now_us()
}

///|
pub fn fmt_ms(us : Double) -> String {
  let ms = (us / 1000.0).to_int()
  "\{ms}ms"
}

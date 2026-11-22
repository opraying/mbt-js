///|
/// Map allowlisted interface names to packages and build per-package `IrPackage` values.

///|
fn allowlist_iface_pkg() -> Map[String, String] {
  let m : Map[String, String] = Map([])
  for api in all_host_apis() {
    let n = name(api)
    if !is_forbidden(n) {
      m.set(n, pkg(api))
    }
  }
  m
}

///|
fn has_pkg(xs : Array[String], p : String) -> Bool {
  for x in xs {
    if x == p {
      return true
    }
  }
  false
}

///|
fn specs_for_package(target_pkg : String) -> Array[String] {
  let out : Array[String] = []
  let apis = if pkg_rank(target_pkg) > 0 { browser_dom_apis() } else { phase1() }
  for api in apis {
    if pkg(api) == target_pkg {
      let s = spec(api)
      let mut seen = false
      for x in out {
        if x == s {
          seen = true
        }
      }
      if !seen {
        out.push(s)
      }
    }
  }
  out
}

///|
fn iface_names_for_package(target_pkg : String) -> Array[String] {
  let out : Array[String] = []
  for api in all_host_apis() {
    if pkg(api) == target_pkg && !is_forbidden(name(api)) {
      out.push(name(api))
    }
  }
  out.sort()
  out
}

///|
fn spec_json_path(spec : String) -> String {
  let direct = "metadata/idl/\{spec}.json"
  if file_exists(direct) {
    return direct
  }
  if spec == "fileapi" && file_exists("metadata/idl/FileAPI.json") {
    return "metadata/idl/FileAPI.json"
  }
  if spec == "wasm" && file_exists("metadata/idl/wasm-js-api-2.json") {
    return "metadata/idl/wasm-js-api-2.json"
  }
  if spec == "webcrypto" && file_exists("metadata/idl/webcrypto-2.json") {
    return "metadata/idl/webcrypto-2.json"
  }
  if spec == "hr-time" && file_exists("metadata/idl/hr-time-3.json") {
    return "metadata/idl/hr-time-3.json"
  }
  ""
}

///|
fn stamp_input_paths(target_pkg : String) -> Array[String] {
  let paths : Array[String] = []
  let ecma = "metadata/ecma/\{target_pkg}.ir.json"
  if file_exists(ecma) {
    paths.push(ecma)
  }
  for s in specs_for_package(target_pkg) {
    let p = spec_json_path(s)
    if p != "" {
      paths.push(p)
    }
  }
  if pkg_rank(target_pkg) > 0 {
    for extra in ["dom", "html", "cssom-view-1", "fullscreen", "pointerevents4"] {
      let p = spec_json_path(extra)
      if p != "" && !has_pkg(paths, p) {
        paths.push(p)
      }
    }
  }
  paths.push("JsTools/allowlist.mbt")
  let cfg = "\{target_pkg}/translation-config.toml"
  if file_exists(cfg) {
    paths.push(cfg)
  }
  let typed = "\{target_pkg}/typed.mbt"
  if file_exists(typed) {
    paths.push(typed)
  }
  paths
}

///|
pub fn known_package_set() -> Map[String, Bool] {
  let out : Map[String, Bool] = Map([])
  for api in all_host_apis() {
    out.set(pkg(api), true)
  }
  out
}

///|
/// Interface -> parent, for every interface the metadata knows (filled by
/// `resolve_package`; used for transitive upcasts across packages).
let iface_parent : Map[String, String] = Map([])

///|
let resolve_world : Ref[IrWorld?] = { val: None }

///|
pub fn resolve_package(world : IrWorld, target_pkg : String) -> IrPackage {
  let fresh = match resolve_world.val {
    Some(w) => !physical_equal(w, world)
    None => true
  }
  if fresh {
    iface_parent.clear()
    for n, i in world.ifaces {
      iface_parent.set(n, i.inheritance)
    }
    resolve_world.val = Some(world)
  }
  let names = iface_names_for_package(target_pkg)
  let ifaces : Array[IrIface] = []
  let skip_ifaces = read_config(target_pkg).skip_ifaces
  for n in names {
    if skip_ifaces.contains(n) {
      continue
    }
    match world.ifaces.get(n) {
      Some(i) =>
        if i.pkg == target_pkg {
          ifaces.push(i)
        }
      None => ()
    }
  }
  let cfg = default_config(target_pkg)
  { name: target_pkg, ifaces, docs_url: cfg.docs_url }
}

///|
pub fn packages_with_ifaces(world : IrWorld) -> Array[String] {
  let out : Array[String] = []
  for p in phase1_packages() {
    let res = resolve_package(world, p)
    if !res.ifaces.is_empty() {
      out.push(p)
    }
  }
  for p in phase2_packages() {
    let res = resolve_package(world, p)
    if !res.ifaces.is_empty() && !has_pkg(out, p) {
      out.push(p)
    }
  }
  if !has_pkg(out, "Json") {
    match world.ifaces.get("JSON") {
      Some(_) => out.push("Json")
      None => ()
    }
  }
  out.sort()
  out
}
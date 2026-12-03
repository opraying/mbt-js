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
  let apis = if pkg_rank(target_pkg) > 0 {
    browser_dom_apis()
  } else {
    phase1()
  }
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
let resolve_world : Ref[IrWorld?] = { val: None, }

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
      Some(i) => if i.pkg == target_pkg { ifaces.push(i) }
      None => ()
    }
  }
  let cfg = read_config(target_pkg)
  { name: target_pkg, ifaces, docs_url: cfg.docs_url, }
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

///|
fn member_pub_name(pkg : String, mem : IrMember) -> String {
  match mem.kind {
    Method | Getter | Constant => renamed_snake(pkg, mem.name)
    Setter => "set_" + renamed_snake(pkg, mem.name)
    IndexedGetter =>
      if mem.name == "" {
        "item"
      } else {
        renamed_snake(pkg, mem.name)
      }
    Iterable => if mem.params.length() == 1 { "iter2" } else { "iter" }
    StaticMethod | Constructor | Attribute => renamed_snake(pkg, mem.name)
  }
}

///|
fn qualify_type_str(
  s : String,
  src_pkg : String,
  dst_pkg : String,
  src_local_types : Map[String, Bool],
) -> String {
  if src_pkg == dst_pkg || s == "" {
    return s
  }
  let q = s.has_suffix("?")
  let core = strip_qmark(s)
  let out = if core.has_prefix("FixedArray[") && core.has_suffix("]") {
    let inn = core[11:core.length() - 1].to_owned()
    "FixedArray[\{qualify_type_str(inn, src_pkg, dst_pkg, src_local_types)}]"
  } else if core.has_prefix("@JsRuntime.Promise[") && core.has_suffix("]") {
    let inn = core[19:core.length() - 1].to_owned()
    "@JsRuntime.Promise[\{qualify_type_str(inn, src_pkg, dst_pkg, src_local_types)}]"
  } else if core.has_prefix("@") {
    let dst_prefix = "@\{dst_pkg}."
    if core.has_prefix(dst_prefix) {
      core[dst_prefix.length():].to_owned()
    } else {
      core
    }
  } else if src_local_types.get(core) is Some(_) {
    "@\{src_pkg}.\{core}"
  } else {
    core
  }
  if q {
    out + "?"
  } else {
    out
  }
}

///|
fn qualify_ir_type(
  ty : IrType,
  src_pkg : String,
  dst_pkg : String,
  src_local_types : Map[String, Bool],
) -> IrType {
  {
    mbt: qualify_type_str(ty.mbt, src_pkg, dst_pkg, src_local_types),
    nullable: ty.nullable,
    skip_reason: ty.skip_reason,
  }
}

///|
fn qualify_member_for_pkg(
  mem : IrMember,
  src_pkg : String,
  dst_pkg : String,
  src_local_types : Map[String, Bool],
) -> IrMember {
  let params : Array[IrParam] = []
  for p in mem.params {
    params.push({
      name: p.name,
      ty: qualify_ir_type(p.ty, src_pkg, dst_pkg, src_local_types),
      optional: p.optional,
      variadic: p.variadic,
      js_prop: p.js_prop,
      dict_group: p.dict_group,
    })
  }
  {
    kind: mem.kind,
    name: mem.name,
    params,
    ret: qualify_ir_type(mem.ret, src_pkg, dst_pkg, src_local_types),
    read_only: mem.read_only,
    skip_reason: mem.skip_reason,
  }
}

///|
fn pkg_reachable(
  pkg_deps : Map[String, Array[String]],
  start : String,
  target : String,
) -> Bool {
  if start == target {
    return true
  }
  let visited : Map[String, Bool] = Map([])
  let queue : Array[String] = [start]
  visited.set(start, true)
  let mut head = 0
  while head < queue.length() {
    let cur = queue[head]
    head += 1
    match pkg_deps.get(cur) {
      Some(deps) =>
        for d in deps {
          if d == target {
            return true
          }
          if visited.get(d) is None {
            visited.set(d, true)
            queue.push(d)
          }
        }
      None => ()
    }
  }
  false
}

///|
fn can_import_dep_acyclic(
  pkg_deps : Map[String, Array[String]],
  dst_pkg : String,
  dep : String,
) -> Bool {
  if dep == "" || dep == "JsRuntime" || dep == dst_pkg {
    return true
  }
  if pkg_rank(dst_pkg) > 0 {
    return can_import_pkg(dst_pkg, dep)
  }
  if pkg_rank(dep) > 0 {
    return false
  }
  !pkg_reachable(pkg_deps, dep, dst_pkg)
}

///|
fn member_referenced_pkgs(mem : IrMember) -> Array[String] {
  let imports : Map[String, Bool] = Map([])
  collect_at_packages(mem.ret.mbt, imports)
  for p in mem.params {
    collect_at_packages(p.ty.mbt, imports)
  }
  let out : Array[String] = []
  for k, _ in imports {
    if k != "JsRuntime" {
      out.push(k)
    }
  }
  out
}

///|
/// Promote inherited instance attributes and methods (get/set/methods/indexed
/// getters, skipping constructors, statics, and constants) from ancestor
/// interfaces onto subclasses, skipping any member whose name already exists
/// on the subclass or whose param/return package would introduce an import cycle.
pub fn promote_inherited_members(world : IrWorld) -> Unit {
  iface_parent.clear()
  for n, i in world.ifaces {
    iface_parent.set(n, i.inheritance)
  }
  resolve_world.val = Some(world)

  let pkg_types : Map[String, Map[String, Bool]] = Map([])
  let all_pkgs : Array[String] = []
  for _, iface in world.ifaces {
    if iface.pkg != "" && !has_pkg(all_pkgs, iface.pkg) {
      all_pkgs.push(iface.pkg)
    }
    if iface.kind is Interface && iface.pkg != "" {
      let m = match pkg_types.get(iface.pkg) {
        Some(existing) => existing
        None => {
          let fresh : Map[String, Bool] = Map([])
          pkg_types.set(iface.pkg, fresh)
          fresh
        }
      }
      m.set(mbt_type_name(iface.name), true)
    }
  }
  for p in all_pkgs {
    let m = match pkg_types.get(p) {
      Some(existing) => existing
      None => {
        let fresh : Map[String, Bool] = Map([])
        pkg_types.set(p, fresh)
        fresh
      }
    }
    for en in enum_names_for_pkg(p) {
      m.set(en, true)
    }
    match p {
      "Dom" => m.set("DomNodeArg", true)
      "Fetch" => {
        m.set("HeadersInit", true)
        m.set("BodyInit", true)
        m.set("RequestInfo", true)
        m.set("FormDataEntry", true)
      }
      "Blob" => m.set("BlobPart", true)
      "Url" => m.set("URLPatternInput", true)
      "Crypto" => {
        m.set("GeneratedKey", true)
        m.set("AlgorithmIdentifier", true)
      }
      "Event" => m.set("EventListener", true)
      "Permissions" => m.set("Permissions", true)
      _ => ()
    }
  }
  all_pkgs.sort()

  let pkg_deps : Map[String, Array[String]] = Map([])
  for p in all_pkgs {
    let res = resolve_package(world, p)
    pkg_deps.set(p, collect_cross_imports(res))
  }

  let orig_members : Map[String, Array[IrMember]] = Map([])
  let iface_names : Array[String] = []
  for n, i in world.ifaces {
    orig_members.set(n, i.members.copy())
    iface_names.push(n)
  }
  iface_names.sort()

  for n in iface_names {
    let iface = match world.ifaces.get(n) {
      Some(i) if i.kind is Interface => i
      _ => continue
    }
    if iface.inheritance == "" {
      continue
    }
    let dst_cfg = read_config(iface.pkg)
    let used_names : Map[String, Bool] = Map([])
    used_names.set("as_any", true)
    used_names.set("cast", true)
    for t in upcast_targets(iface) {
      let (anc_n, _) = t
      used_names.set("as_" + to_snake_case(mbt_type_name(anc_n)), true)
    }
    let inst = instance_names(iface)
    for m in iface.members {
      if config_skips(dst_cfg, m.name) || member_skipped(m) {
        continue
      }
      match m.kind {
        Constructor | Attribute => ()
        StaticMethod => used_names.set(static_base(iface, m, inst), true)
        _ => used_names.set(member_pub_name(iface.pkg, m), true)
      }
    }

    let promoted : Array[IrMember] = []
    let seen_anc : Map[String, Bool] = Map([])
    let mut cur = iface.inheritance
    let mut depth = 0
    while cur != "" && depth < 16 {
      if seen_anc.get(cur) is Some(_) {
        break
      }
      seen_anc.set(cur, true)
      depth += 1
      let anc = match world.ifaces.get(cur) {
        Some(a) => a
        None => break
      }
      if anc.kind is Interface &&
        (
          anc.pkg == iface.pkg ||
          (
            anc.pkg != "" &&
            can_import_dep_acyclic(pkg_deps, iface.pkg, anc.pkg)
          )
        ) {
        let anc_cfg = read_config(anc.pkg)
        let src_types = pkg_types.get(anc.pkg).unwrap_or(Map([]))
        let added_this_anc : Array[String] = []
        for m in orig_members.get(anc.name).unwrap_or([]) {
          match m.kind {
            Method | Getter | Setter | IndexedGetter => ()
            Constructor | StaticMethod | Constant | Attribute | Iterable =>
              continue
          }
          if config_skips(anc_cfg, m.name) ||
            config_skips(dst_cfg, m.name) ||
            member_skipped(m) {
            continue
          }
          let pub_name = member_pub_name(iface.pkg, m)
          if used_names.get(pub_name) is Some(_) {
            continue
          }
          let qm = qualify_member_for_pkg(m, anc.pkg, iface.pkg, src_types)
          let qm = if anc.pkg == "Event" && m.name == "addEventListener" {
            let sig_ty = if iface.pkg == "Abort" {
              Some("AbortSignal")
            } else if iface.pkg != "Event" &&
              can_import_dep_acyclic(pkg_deps, iface.pkg, "Abort") {
              Some("@Abort.AbortSignal")
            } else {
              None
            }
            match sig_ty {
              Some(sty) => {
                let ps : Array[IrParam] = []
                for p in qm.params {
                  if p.js_prop == "signal" {
                    ps.push({
                      name: p.name,
                      ty: ir_ok(sty, false),
                      optional: p.optional,
                      variadic: p.variadic,
                      js_prop: p.js_prop,
                      dict_group: p.dict_group,
                    })
                  } else {
                    ps.push(p)
                  }
                }
                {
                  kind: qm.kind,
                  name: qm.name,
                  params: ps,
                  ret: qm.ret,
                  read_only: qm.read_only,
                  skip_reason: qm.skip_reason,
                }
              }
              None => qm
            }
          } else {
            qm
          }
          let deps = member_referenced_pkgs(qm)
          let mut dep_ok = true
          for dep in deps {
            if dep != iface.pkg &&
              !can_import_dep_acyclic(pkg_deps, iface.pkg, dep) {
              dep_ok = false
              break
            }
          }
          if !dep_ok {
            continue
          }
          promoted.push(qm)
          added_this_anc.push(pub_name)
          let cur_deps = pkg_deps.get(iface.pkg).unwrap_or([])
          for dep in deps {
            if dep != iface.pkg && !has_pkg(cur_deps, dep) {
              cur_deps.push(dep)
            }
          }
          pkg_deps.set(iface.pkg, cur_deps)
        }
        for name_added in added_this_anc {
          used_names.set(name_added, true)
        }
      }
      cur = anc.inheritance
    }

    if !promoted.is_empty() {
      for pm in promoted {
        iface.members.push(pm)
      }
      world.ifaces.set(n, iface)
    }
  }
}

///|
fn die(msg : String) -> Unit {
  println("error: \{msg}")
  abort(msg)
}

///|
fn is_runtime_arg(a : String) -> Bool {
  a.has_suffix(".js") || a.has_suffix(".mjs") || a.has_suffix(".wasm")
}

///|
fn usage() -> Unit {
  println(
    "Usage: moon run JsTools --target js -- [generate] [Pkg ...] [--with-deps] [--force] [--readmes] [--print-allowlist] [--print-packages]",
  )
}

///|
fn print_allowlist() -> Unit {
  println("phase spec name package")
  fn dump(xs : Array[HostApi]) -> Unit {
    for api in xs {
      println("\{phase(api)} \{spec(api)} \{name(api)} \{pkg(api)}")
    }
  }
  dump(ecma_builtins())
  dump(wintercg_interfaces())
  dump(wintercg_globals())
  dump(browser_non_dom())
  dump(browser_dom_apis())
  dump(node_apis())
  dump(bun_apis())
}

///|
fn print_packages() -> Unit {
  for p in phase1_packages() {
    println(p)
  }
}

///|
fn read_module_name() -> String {
  match read_utf8_file("moon.mod") {
    Ok(text) =>
      for raw in text.split("\n") {
        let line = raw.trim()
        if line.has_prefix("name") {
          match line.split_once("=") {
            Some((_, rhs)) => {
              let t = rhs.trim()
              if t.length() >= 2 && t.has_prefix("\"") && t.has_suffix("\"") {
                return t[1:t.length() - 1].to_owned()
              }
            }
            None => ()
          }
        }
      }
    Err(_) => ()
  }
  "opraying/js"
}

///|
fn preserve_test_blocks(existing_moon_pkg : String) -> String {
  let buf = StringBuilder()
  let seen : Map[String, Bool] = Map([])
  let lines = existing_moon_pkg.split("\n").to_array()
  let mut i = 0
  while i < lines.length() {
    let l = lines[i].to_owned()
    let tr = l.trim()
    if tr.has_prefix("import") && tr.contains("{") {
      let block = StringBuilder()
      block.write_string(l)
      block.write_char('\n')
      let mut j = i + 1
      let mut is_test_block = false
      while j < lines.length() {
        let bl = lines[j].to_owned()
        block.write_string(bl)
        block.write_char('\n')
        if bl.contains("}") {
          if bl.contains("for \"test\"") || bl.contains("for \"wbtest\"") {
            is_test_block = true
          }
          j += 1
          break
        }
        j += 1
      }
      if is_test_block {
        let s = block.to_string()
        if seen.get(s) is None {
          seen.set(s, true)
          buf.write_char('\n')
          buf.write_string(s)
        }
      }
      i = j
    } else {
      i += 1
    }
  }
  buf.to_string()
}

///|
fn write_if_changed(path : String, contents : String) -> Bool {
  match read_utf8_file(path) {
    Ok(cur) => if cur == contents { return false }
    Err(_) => ()
  }
  match write_utf8_file(path, contents) {
    Ok(_) => true
    Err(e) => {
      die(e)
      false
    }
  }
}

///|
fn expand_targets(
  available : Array[String],
  targets : Array[String],
  _with_deps : Bool,
) -> Array[String] {
  if targets.is_empty() {
    return available
  }
  let out : Array[String] = []
  for t in targets {
    if !has_pkg(available, t) {
      die("unknown or empty package: \{t}")
    }
    out.push(t)
  }
  out
}

///|
fn type_names(res : IrPackage) -> Array[String] {
  let out : Array[String] = []
  for i in res.ifaces {
    if i.kind is Interface {
      out.push(i.name)
    }
  }
  out.sort()
  out
}

///|
fn generate_one(
  mod_name : String,
  res : IrPackage,
  cfg : PackageConfig,
  force : Bool,
  readmes_only : Bool,
) -> Bool {
  let stamp = compute_stamp(res.name, stamp_input_paths(res.name))
  let gen_dir = "generated/\{res.name}"
  let mbt_path = "\{gen_dir}/\{cfg.stem}.generated.mbt"
  let mbt_link = "\{res.name}/\{cfg.stem}.generated.mbt"
  let pkg_file = "\{res.name}/moon.pkg"
  if readmes_only {
    write_package_readme(cfg, type_names(res))
    return false
  }
  if !force &&
    stamp_matches(res.name, stamp) &&
    file_exists(mbt_path) &&
    file_exists(pkg_file) {
    ignore(symlink(mbt_link, "../\{mbt_path}"))
    write_package_readme(cfg, type_names(res))
    return false
  }
  mkdir_p(gen_dir)
  mkdir_p(res.name)
  let imports = collect_cross_imports(res)
  let typed_path = "\{res.name}/typed.mbt"
  if file_exists(typed_path) {
    match read_utf8_file(typed_path) {
      Ok(tsrc) => {
        let extra : Map[String, Bool] = Map([])
        collect_at_packages(tsrc, extra)
        let known = known_package_set()
        for k, _ in extra {
          if k != res.name &&
            k != "JsRuntime" &&
            known.get(k) is Some(_) &&
            !has_pkg(imports, k) {
            imports.push(k)
          }
        }
        imports.sort()
      }
      Err(_) => ()
    }
  }
  let mbt_src = emit_package_sources(res)
  ignore(write_if_changed(mbt_path, moonfmt_source(mbt_src, "mbt")))
  match symlink(mbt_link, "../\{mbt_path}") {
    Ok(_) => ()
    Err(e) => die(e)
  }
  let extra_tests = match read_utf8_file(pkg_file) {
    Ok(old) => preserve_test_blocks(old)
    Err(_) => ""
  }
  let uses_runtime = mbt_src.contains("@JsRuntime") ||
    (
      file_exists(typed_path) &&
      (match read_utf8_file(typed_path) {
        Ok(ts) => ts.contains("@JsRuntime")
        Err(_) => false
      })
    )
  let uses_debug = mbt_src.contains("@debug.Debug") ||
    mbt_src.contains("#derive(Eq, Debug)") ||
    (
      file_exists(typed_path) &&
      (match read_utf8_file(typed_path) {
        Ok(ts) => ts.contains("@debug.Debug")
        Err(_) => false
      })
    )
  let moon_pkg_txt = emit_moon_pkg(
      mod_name,
      res.name,
      imports,
      uses_runtime,
      uses_debug~,
      allow_async=extra_tests.contains("\"moonbitlang/core/async"),
    ) +
    extra_tests
  ignore(write_if_changed(pkg_file, moonfmt_source(moon_pkg_txt, "pkg")))
  write_package_readme(cfg, type_names(res))
  write_stamp(res.name, stamp)
  println("generated \{res.name}: interfaces=\{res.ifaces.length()}")
  true
}

///|
fn main {
  let args = @env.args()
  let mut with_deps = false
  let mut force = false
  let mut readmes_only = false
  let mut print_list = false
  let mut print_pkgs = false
  let mut generate = false
  let targets : Array[String] = []
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "generate" {
      generate = true
    } else if a == "--with-deps" {
      with_deps = true
    } else if a == "--force" {
      force = true
    } else if a == "--readmes" {
      readmes_only = true
    } else if a == "--print-allowlist" {
      print_list = true
    } else if a == "--print-packages" {
      print_pkgs = true
    } else if a == "--help" || a == "-h" {
      usage()
      return
    } else if is_runtime_arg(a) {
      ()
    } else if !a.has_prefix("-") {
      targets.push(a)
    } else {
      die("unknown flag: \{a}")
    }
    i += 1
  }
  ignore(with_deps)
  if print_list {
    print_allowlist()
    return
  }
  if print_pkgs {
    print_packages()
    return
  }
  let world = if generate && !targets.is_empty() {
    build_ir_world_for_targets(targets)
  } else {
    build_ir_world()
  }
  let available = packages_with_ifaces(world)
  let mod_name = read_module_name()
  if readmes_only {
    let mut n = 0
    for p in available {
      let res = resolve_package(world, p)
      let cfg = read_config(p)
      write_package_readme(cfg, type_names(res))
      n += 1
    }
    println("readmes \{n}")
    return
  }
  if generate {
    let t0 = now_us()
    let selected = expand_targets(available, targets, with_deps)
    let mut generated_n = 0
    let mut cached_n = 0
    for p in selected {
      let res = resolve_package(world, p)
      if res.ifaces.is_empty() {
        println("skip \{p}: no interfaces")
        continue
      }
      let cfg = read_config(p)
      if generate_one(mod_name, res, cfg, force, false) {
        generated_n += 1
      } else {
        cached_n += 1
      }
    }
    println(
      "JsTools: generated=\{generated_n} cached=\{cached_n} (\{fmt_ms(now_us() - t0)})",
    )
    return
  }
  usage()
}

///|
let wb_cached_world : Ref[IrWorld?] = { val: None, }

///|
fn wb_build_ir_world() -> IrWorld {
  match wb_cached_world.val {
    Some(w) => w
    None => {
      let w = build_ir_world()
      wb_cached_world.val = Some(w)
      w
    }
  }
}

///|
fn wb_world_from_file(path : String) -> IrWorld {
  let w : IrWorld = { ifaces: Map([]), }
  load_idl_file(path, w)
}

///|
test "fixture has AbortController in IR" {
  let w = wb_world_from_file("JsTools/testdata/abort.json")
  match w.ifaces.get("AbortController") {
    Some(i) => assert_eq(i.name, "AbortController")
    None => fail("AbortController missing from IR")
  }
}

///|
test "fixture assigns Document to Dom package" {
  let w = wb_world_from_file("JsTools/testdata/abort.json")
  match w.ifaces.get("Document") {
    Some(i) => assert_eq(i.pkg, "Dom")
    None => fail("Document should resolve to Dom package")
  }
}

///|
test "fixture merges partial interface and includes mixin into Element" {
  let w = wb_world_from_file("JsTools/testdata/dom_sample.json")
  match w.ifaces.get("Element") {
    None => fail("Element missing")
    Some(el) => {
      let names = el.members.map(fn(m) { m.name })
      assert_true(names.contains("tagName"))
      assert_true(names.contains("id"))
      assert_true(names.contains("querySelector"))
      assert_true(names.contains("childElementCount"))
    }
  }
}

///|
test "build_ir_world merges CanvasPath into CanvasRenderingContext2D and Path2D" {
  let w = wb_build_ir_world()
  for target in ["CanvasRenderingContext2D", "Path2D"] {
    match w.ifaces.get(target) {
      None => fail("\{target} missing")
      Some(iface) => {
        let names = iface.members.map(fn(m) { m.name })
        assert_true(names.contains("moveTo"))
        assert_true(names.contains("lineTo"))
        assert_true(names.contains("arc"))
        assert_true(names.contains("bezierCurveTo"))
      }
    }
  }
}

///|
test "build_ir_world merges partial interfaces and mixins into Document, Element, Window" {
  let w = wb_build_ir_world()
  match w.ifaces.get("Document") {
    None => fail("Document missing")
    Some(doc) => {
      let names = doc.members.map(fn(m) { m.name })
      assert_true(names.contains("querySelector"))
      assert_true(names.contains("getElementById"))
      assert_true(names.contains("activeElement"))
    }
  }
  match w.ifaces.get("Element") {
    None => fail("Element missing")
    Some(el) => {
      let names = el.members.map(fn(m) { m.name })
      assert_true(names.contains("getBoundingClientRect"))
      assert_true(names.contains("requestFullscreen"))
      assert_true(names.contains("animate"))
    }
  }
  match w.ifaces.get("Window") {
    None => fail("Window missing")
    Some(win) => {
      let names = win.members.map(fn(m) { m.name })
      assert_true(names.contains("requestAnimationFrame"))
      assert_true(names.contains("getComputedStyle"))
      assert_true(names.contains("matchMedia"))
    }
  }
}

///|
test "build_ir_world enforces topological ranking with zero backward imports" {
  let w = wb_build_ir_world()
  for p in browser_dom_packages() {
    let res = resolve_package(w, p)
    let imps = collect_cross_imports(res)
    for imp in imps {
      assert_true(pkg_rank(imp) < pkg_rank(p))
    }
  }
}

///|
test "URLSearchParams append has two params" {
  let w = wb_build_ir_world()
  match w.ifaces.get("URLSearchParams") {
    Some(iface) =>
      for mem in iface.members {
        if mem.name == "append" {
          assert_eq(mem.params.length(), 2)
          assert_eq(mem.params[0].name, "name")
          assert_eq(mem.params[1].name, "value")
        }
      }
    None => fail("URLSearchParams missing")
  }
}

///|
test "build_ir_world includes URL from vendored idl" {
  let w = wb_build_ir_world()
  match w.ifaces.get("URL") {
    Some(i) => assert_eq(i.pkg, "Url")
    None => fail("URL missing (metadata/idl/url.json)")
  }
}

///|
test "parse_union_type widens primitive + skipped arm to Any" {
  let j = match
    parse_json_text(
      "{\"union\":true,\"nullable\":false,\"idlType\":[{\"idlType\":\"DOMString\",\"nullable\":false,\"union\":false,\"generic\":\"\"},{\"idlType\":\"NoSuchType\",\"nullable\":false,\"union\":false,\"generic\":\"\"}]}",
    ) {
    Ok(v) => v
    Err(e) => fail(e)
  }
  let ty = parse_type_node(j, "Fetch", allowlist_iface_pkg())
  assert_eq(ty.mbt, "@JsRuntime.Any")
}

///|
test "ffi_ret_ty and from_ffi_expr handle Promise[T?] and FixedArray[E]?" {
  assert_eq(ffi_ret_ty("String?"), "@JsRuntime.Any")
  assert_eq(
    ffi_ret_ty("@JsRuntime.Promise[String?]"),
    "@JsRuntime.Promise[@JsRuntime.Any]",
  )
  assert_eq(
    ffi_ret_ty("@JsRuntime.Promise[FixedArray[String]?]"),
    "@JsRuntime.Promise[@JsRuntime.Any]",
  )
  let arr_opt = from_ffi_expr("x", "FixedArray[String]?")
  assert_true(arr_opt.contains("identity_option(x)"))
  assert_true(arr_opt.contains("Array::from_fixed_array"))
}

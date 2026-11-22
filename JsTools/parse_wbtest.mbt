///|
fn wb_world_from_file(path : String) -> IrWorld {
  let w : IrWorld = { ifaces: Map([]) }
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
test "fixture drops forbidden Document" {
  let w = wb_world_from_file("JsTools/testdata/abort.json")
  match w.ifaces.get("Document") {
    Some(_) => fail("Document should be forbidden")
    None => ()
  }
}

///|
test "URLSearchParams append has two params" {
  let w = build_ir_world()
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
  let w = build_ir_world()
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
  assert_eq(ffi_ret_ty("@JsRuntime.Promise[String?]"), "@JsRuntime.Promise[@JsRuntime.Any]")
  assert_eq(ffi_ret_ty("@JsRuntime.Promise[FixedArray[String]?]"), "@JsRuntime.Promise[@JsRuntime.Any]")
  let arr_opt = from_ffi_expr("x", "FixedArray[String]?")
  assert_true(arr_opt.contains("identity_option(x)"))
  assert_true(arr_opt.contains("Array::from_fixed_array"))
}
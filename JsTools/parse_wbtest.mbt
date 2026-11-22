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
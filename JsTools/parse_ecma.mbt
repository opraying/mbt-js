///|
/// Load `metadata/ecma/*.ir.json` into `IrWorld`.

///|
fn ecma_ir_path(pkg : String) -> String {
  "metadata/ecma/\{pkg}.ir.json"
}

///|
fn ir_type_from_ecma(ty : String, nullable : Bool) -> IrType {
  if ty.has_suffix("?") {
    let inner_s = ty[:ty.length() - 1].to_owned()
    return ir_type_from_ecma(inner_s, true)
  }
  if ty.has_prefix("Promise<") && ty.has_suffix(">") {
    let inner_s = ty["Promise<".length():ty.length() - 1].to_owned()
    let inner = ir_type_from_ecma(inner_s, nullable)
    if inner.ir_skipped() {
      return inner
    }
    return ir_ok("@JsRuntime.Promise[\{inner.mbt}]", false)
  }
  if ty.has_suffix("[]") {
    let inner_s = ty[:ty.length() - 2].to_owned()
    let inner = ir_type_from_ecma(inner_s, false)
    if inner.ir_skipped() {
      return inner
    }
    let arr = "FixedArray[\{inner.mbt}]"
    if nullable {
      return ir_ok("\{arr}?", true)
    }
    return ir_ok(arr, false)
  }
  if ty.has_prefix("@") {
    if nullable {
      return ir_ok("\{ty}?", true)
    }
    return ir_ok(ty, false)
  }
  let base = match ty {
    "string" => "String"
    "boolean" => "Bool"
    "byte" | "octet" | "short" | "long" | "unsigned short" | "unsigned long" =>
      "Int"
    "int64" => "Int64"
    "long long" | "unsigned long long" => "Double"
    "float" | "double" => "Double"
    "undefined" | "void" => "Unit"
    "any" | "object" => "@JsRuntime.Any"
    "bytes" | "Uint8Array" => "Bytes"
    "mut_bytes" => "FixedArray[Byte]"
    "bigint" | "BigInt" => "BigInt"
    "ArrayBuffer" => "ArrayBuffer"
    "SharedArrayBuffer" => "SharedArrayBuffer"
    "Date" => "Date"
    "RegExp" => "RegExp"
    "Map" => "Map"
    "Set" => "Set"
    "DataView" => "DataView"
    "Error" => "ErrorObject"
    "Function" => "Function"
    "Symbol" => "Symbol"
    "WeakMap" => "WeakMap"
    "WeakSet" => "WeakSet"
    "WeakRef" => "WeakRef"
    "FinalizationRegistry" => "FinalizationRegistry"
    "Proxy" => "Proxy"
    "Iterator" => "Iterator"
    "DisposableStack" => "DisposableStack"
    "Int32Array"
    | "Int8Array"
    | "Uint8ClampedArray"
    | "Int16Array"
    | "Uint16Array"
    | "Uint32Array"
    | "Float32Array"
    | "Float64Array"
    | "BigInt64Array"
    | "BigUint64Array" => ty
    "Module" => "Module"
    "AsyncDisposableStack" => "AsyncDisposableStack"
    "StorageEstimate" => "StorageEstimate"
    "CookieListItem" => "CookieListItem"
    "LockManagerSnapshot" => "LockManagerSnapshot"
    "EventHandler" => "(@Event.Event) -> Unit"
    "() -> Unit" => "() -> Unit"
    _ =>
      if ty.length() > 0 {
        if ty[0].to_int().unsafe_to_char().is_ascii_uppercase() {
          ty
        } else {
          ""
        }
      } else {
        ""
      }
  }
  if base == "" {
    ir_skip("unmapped ECMA type \{ty}")
  } else if nullable && base != "Unit" {
    ir_ok("\{base}?", true)
  } else {
    ir_ok(base, false)
  }
}

///|
fn member_from_ecma(
  json : Json,
  iface_name : String,
) -> Result[IrMember, String] {
  match json_object(json) {
    Err(e) => Err(e)
    Ok(obj) => {
      let kind_s = match req_string(obj, "kind") {
        Err(e) => return Err(e)
        Ok(s) => s
      }
      let op_name = opt_string(obj, "name")
      let static_m = opt_bool(obj, "static")
      let params : Array[IrParam] = []
      match obj.get("args") {
        Some(args_j) =>
          match json_array(args_j) {
            Err(e) => return Err(e)
            Ok(args) => {
              let mut group = 0
              for a in args {
                match json_object(a) {
                  Err(_) => ()
                  Ok(ap) => {
                    let ty_s = opt_string(ap, "ty")
                    let fields = dict_fields(ty_s)
                    if fields.length() > 0 {
                      group += 1
                      for f in fields {
                        params.push({
                          name: f.name,
                          ty: f.ty,
                          optional: f.optional,
                          variadic: f.variadic,
                          js_prop: f.js_prop,
                          dict_group: group,
                        })
                      }
                    } else if ap.get("fields") is Some(fj) {
                      match json_array(fj) {
                        Ok(farr) => {
                          group += 1
                          for fitem in farr {
                            match json_object(fitem) {
                              Ok(fp) => {
                                let fname = opt_string(fp, "name")
                                let mbt_override = opt_string(fp, "mbt_name")
                                let fty_s = opt_string(fp, "ty")
                                let fnull = opt_bool(fp, "nullable")
                                let fopt = match fp.get("optional") {
                                  Some(False) => false
                                  _ => true
                                }
                                if fname != "" && fty_s != "" {
                                  let p_name = if mbt_override != "" {
                                    escape_mbt_ident(mbt_override)
                                  } else {
                                    escape_mbt_ident(fname)
                                  }
                                  params.push({
                                    name: p_name,
                                    ty: ir_type_from_ecma(fty_s, fnull),
                                    optional: fopt,
                                    variadic: false,
                                    js_prop: fname,
                                    dict_group: group,
                                  })
                                }
                              }
                              Err(_) => ()
                            }
                          }
                        }
                        Err(_) => ()
                      }
                    } else {
                      let pname = escape_mbt_ident(opt_string(ap, "name"))
                      let optional = opt_bool(ap, "optional")
                      let nullable = opt_bool(ap, "nullable")
                      params.push(
                        ir_param(
                          pname,
                          ir_type_from_ecma(ty_s, nullable),
                          optional,
                        ),
                      )
                    }
                  }
                }
              }
            }
          }
        None => ()
      }
      let uniq_params = uniquify_param_names(params)
      let ret_s = opt_string(obj, "ret")
      let ret_null = opt_bool(obj, "nullable")
      let ret = if kind_s == "constructor" && ret_s == "" {
        ir_ok(iface_name, false)
      } else {
        ir_type_from_ecma(ret_s, ret_null)
      }
      if kind_s == "operation" {
        if static_m {
          Ok({
            kind: StaticMethod,
            name: op_name,
            params: uniq_params,
            ret,
            read_only: false,
            skip_reason: "",
          })
        } else {
          Ok({
            kind: Method,
            name: op_name,
            params: uniq_params,
            ret,
            read_only: false,
            skip_reason: "",
          })
        }
      } else if kind_s == "constructor" {
        Ok({
          kind: Constructor,
          name: op_name,
          params: uniq_params,
          ret,
          read_only: false,
          skip_reason: "",
        })
      } else if kind_s == "attribute" || kind_s == "getter" {
        Ok({
          kind: Getter,
          name: op_name,
          params: [],
          ret,
          read_only: true,
          skip_reason: "",
        })
      } else if kind_s == "const" || kind_s == "constant" {
        Ok({
          kind: Constant,
          name: op_name,
          params: [],
          ret,
          read_only: true,
          skip_reason: "",
        })
      } else if kind_s == "setter" {
        let set_params = if uniq_params.length() == 0 {
          [ir_param("value", ir_ok("@JsRuntime.Any", false), false)]
        } else {
          uniq_params
        }
        Ok({
          kind: Setter,
          name: op_name,
          params: set_params,
          ret: ir_ok("Unit", false),
          read_only: false,
          skip_reason: "",
        })
      } else {
        Err("unknown ecma member kind \{kind_s}")
      }
    }
  }
}

///|
fn iface_from_ecma(json : Json, pkg : String) -> Result[IrIface, String] {
  match json_object(json) {
    Err(e) => Err(e)
    Ok(obj) => {
      let iname = match req_string(obj, "name") {
        Err(e) => return Err(e)
        Ok(s) => s
      }
      let kind_s = opt_string(obj, "kind")
      let docs = opt_string(obj, "docs")
      let members : Array[IrMember] = []
      match obj.get("members") {
        Some(mj) =>
          match json_array(mj) {
            Err(e) => return Err(e)
            Ok(ms) =>
              for m in ms {
                match member_from_ecma(m, iname) {
                  Ok(mem) => members.push(mem)
                  Err(reason) =>
                    match json_object(m) {
                      Ok(mo) => {
                        let mname = opt_string(mo, "name")
                        if mname != "" {
                          members.push({
                            kind: Method,
                            name: mname,
                            params: [],
                            ret: ir_ok("Unit", false),
                            read_only: false,
                            skip_reason: reason,
                          })
                        }
                      }
                      Err(_) => ()
                    }
                }
              }
          }
        None => ()
      }
      let any_ty = ir_ok("@JsRuntime.Any", false)
      if iname == "Map" {
        members.push({
          kind: Iterable,
          name: "maplike",
          params: [ir_param("key", any_ty, false)],
          ret: any_ty,
          read_only: true,
          skip_reason: "",
        })
      } else if iname == "Set" {
        members.push({
          kind: Iterable,
          name: "setlike",
          params: [],
          ret: any_ty,
          read_only: true,
          skip_reason: "",
        })
      }
      let kind = if kind_s == "namespace" { Namespace } else { Interface }
      let inheritance = opt_string(obj, "inheritance")
      Ok({ name: iname, kind, pkg, inheritance, members, docs_url: docs, })
    }
  }
}

///|
fn typed_array_names() -> Array[String] {
  [
    "Int8Array", "Uint8ClampedArray", "Int16Array", "Uint16Array", "Int32Array",
    "Uint32Array", "Float32Array", "Float64Array", "BigInt64Array", "BigUint64Array",
  ]
}

///|
fn seed_typed_array(name : String) -> IrIface {
  let ty = ir_ok(name, false)
  let int_ty = ir_ok("Int", false)
  let buf_ty = ir_ok("ArrayBuffer", false)
  let buf_src_ty = ir_ok("BufferSource", false)
  {
    name,
    kind: Interface,
    pkg: "ArrayBuffer",
    inheritance: "",
    members: [
      {
        kind: Constructor,
        name,
        params: [ir_param("length", int_ty, false)],
        ret: ty,
        read_only: false,
        skip_reason: "",
      },
      {
        kind: Constructor,
        name,
        params: [ir_param("buffer", buf_src_ty, false)],
        ret: ty,
        read_only: false,
        skip_reason: "",
      },
      {
        kind: Getter,
        name: "length",
        params: [],
        ret: int_ty,
        read_only: true,
        skip_reason: "",
      },
      {
        kind: Getter,
        name: "byteLength",
        params: [],
        ret: int_ty,
        read_only: true,
        skip_reason: "",
      },
      {
        kind: Getter,
        name: "buffer",
        params: [],
        ret: buf_ty,
        read_only: true,
        skip_reason: "",
      },
    ],
    docs_url: "https://tc39.es/ecma262/#sec-typedarray-objects",
  }
}

///|
fn seed_typed_arrays(world : IrWorld) -> Unit {
  for n in typed_array_names() {
    world.ifaces.set(n, seed_typed_array(n))
  }
}

///|
pub fn load_ecma_ir(world : IrWorld, pkg : String) -> IrWorld {
  let path = ecma_ir_path(pkg)
  if !file_exists(path) {
    return world
  }
  match read_utf8_file(path) {
    Err(_) => world
    Ok(text) =>
      match parse_json_text(text) {
        Err(_) => world
        Ok(root) =>
          match json_object(root) {
            Err(_) => world
            Ok(doc) =>
              match doc.get("interfaces") {
                Some(if_j) =>
                  match json_array(if_j) {
                    Err(_) => world
                    Ok(arr) => {
                      let w = world
                      for item in arr {
                        match iface_from_ecma(item, pkg) {
                          Ok(i) =>
                            match w.ifaces.get(i.name) {
                              Some(old) => {
                                let members = old.members.copy()
                                for m in i.members {
                                  let mut exists = false
                                  for om in old.members {
                                    if om.name == m.name && !member_skipped(om) {
                                      exists = true
                                    } else if m.kind is Constructor &&
                                      om.kind is Constructor &&
                                      !member_skipped(om) {
                                      exists = true
                                    }
                                  }
                                  if !exists {
                                    members.push(m)
                                  }
                                }
                                w.ifaces.set(i.name, {
                                  name: old.name,
                                  kind: old.kind,
                                  pkg: old.pkg,
                                  inheritance: old.inheritance,
                                  members,
                                  docs_url: old.docs_url,
                                })
                              }
                              None => w.ifaces.set(i.name, i)
                            }
                          Err(_) => ()
                        }
                      }
                      if pkg == "ArrayBuffer" {
                        seed_typed_arrays(w)
                      }
                      w
                    }
                  }
                None => world
              }
          }
      }
  }
}

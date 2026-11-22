///|
/// Walk w3c/webref `idlparsed` JSON into `IrWorld`.

///|
let idl_enums : Map[String, Bool] = Map([])

///|
let idl_dicts : Map[String, Json] = Map([])

///|
fn iface_pkg_map() -> Map[String, String] {
  allowlist_iface_pkg()
}

///|
fn resolve_iface_type(
  idl_name : String,
  nullable : Bool,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> IrType {
  if is_forbidden(idl_name) {
    return ir_skip("forbidden type \{idl_name}")
  }
  let prim = match idl_name {
    "undefined" | "void" => "Unit"
    "boolean" => "Bool"
    "byte" | "octet" | "short" | "long" | "unsigned short" | "unsigned long" => "Int"
    "long long" | "unsigned long long" => "Int"
    "float" | "double" | "unrestricted float" | "unrestricted double" => "Double"
    "DOMString" | "ByteString" | "USVString" | "string" => "String"
    "any" => "@JsRuntime.Any"
    "object" => "@JsRuntime.Any"
    "AddressValue" => "Int"
    "TableKind" | "AddressType" | "ValueType" => "String"
    "ArrayBuffer" =>
      if cur_pkg == "WebAssembly" {
        "@ArrayBuffer.ArrayBuffer"
      } else {
        "Bytes"
      }
    "Uint8Array" => "Bytes"
    "BufferSource" | "AllowSharedBufferSource" | "ArrayBufferView" => "Bytes"
    "DOMHighResTimeStamp" | "EpochTimeStamp" => "Double"
    _ => ""
  }
  if prim != "" {
    if nullable && prim != "Unit" {
      return ir_ok("\{prim}?", true)
    }
    return ir_ok(prim, false)
  }
  let mapped = match idl_name {
    "RequestInfo" | "URLPatternInput" | "CompressionFormat" | "KeyUsage" | "KeyType"
    | "KeyFormat" | "RequestMode" | "RequestCredentials" | "RequestCache"
    | "RequestRedirect" | "ReferrerPolicy" | "ResponseType" | "RequestDestination"
    | "ReadableStreamType" | "WorkerType" | "EndingType" | "IDBTransactionMode"
    | "LockMode" | "RequestDuplex" | "RequestPriority" | "PermissionName"
    | "PermissionState" | "WebTransportCongestionControl" =>
      "String"
    "BodyInit" | "BlobPart" | "HeadersInit" | "XMLHttpRequestBodyInit"
    | "AlgorithmIdentifier" | "JsonWebKey" | "URLPatternResult" | "URLPatternInit"
    | "WebAssemblyInstantiatedSource" | "EventListener" | "EventListenerObject"
    | "EventHandler" | "OnErrorEventHandler" | "OnBeforeUnloadEventHandler"
    | "CryptoKeyPair" | "ReadableStreamReadResult" | "TextEncoderEncodeIntoResult"
    | "ModuleExportDescriptor" | "ModuleImportDescriptor" | "FormDataEntryValue"
    | "IDBValidKey" | "IDBValue" | "MessageEventSource" | "QueuingStrategySize"
    | "Function" | "VoidFunction" | "PermissionDescriptor" | "CookieListItem"
    | "CookieInit" | "CookieStoreGetOptions" =>
      "@JsRuntime.Any"
    "ReadableStreamReader" => "ReadableStreamDefaultReader"
    _ => ""
  }
  if mapped != "" {
    if nullable {
      return ir_ok("\{mapped}?", true)
    }
    return ir_ok(mapped, false)
  }
  if idl_enums.get(idl_name) is Some(_) {
    if nullable {
      return ir_ok("String?", true)
    }
    return ir_ok("String", false)
  }
  let tn = mbt_type_name(idl_name)
  match pkg_map.get(idl_name) {
    Some(p) =>
      if p == cur_pkg {
        ir_ok(tn, nullable)
      } else {
        ir_ok("@\{p}.\{tn}", nullable)
      }
    None => ir_skip("unknown interface \{idl_name}")
  }
}

///|
fn parse_union_type(
  obj : Map[String, Json],
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> IrType {
  let nullable = opt_bool(obj, "nullable")
  let arms : Array[IrType] = []
  let mut skipped = false
  match obj.get("idlType") {
    Some(j) =>
      match json_array(j) {
        Ok(arr) =>
          for item in arr {
            let t = parse_type_node(item, cur_pkg, pkg_map)
            if t.ir_skipped() {
              skipped = true
            } else {
              arms.push(t)
            }
          }
        Err(_) => ()
      }
    None => ()
  }
  if arms.is_empty() {
    return ir_skip("union type")
  }
  let mut has_unit = false
  let mapped : Array[String] = []
  for a in arms {
    if a.mbt == "Unit" {
      has_unit = true
    } else {
      let mut seen = false
      for m in mapped {
        if m == a.mbt {
          seen = true
        }
      }
      if !seen {
        mapped.push(a.mbt)
      }
    }
  }
  if mapped.is_empty() {
    return ir_skip("union type")
  }
  let t0 = mapped[0]
  let core = if mapped.length() == 1 && !skipped {
    t0
  } else {
    "@JsRuntime.Any"
  }
  if has_unit && core != "@JsRuntime.Any" {
    ir_ok("\{core}?", true)
  } else if nullable && core != "Unit" {
    ir_ok("\{core}?", true)
  } else {
    ir_ok(core, false)
  }
}

///|
fn generic_args(obj : Map[String, Json]) -> Array[Json]? {
  match obj.get("idlType") {
    Some(j) =>
      match json_array(j) {
        Ok(a) => Some(a)
        Err(_) => None
      }
    None => None
  }
}

///|
fn legacy_generic_args(obj : Map[String, Json]) -> Array[Json]? {
  match obj.get("generic") {
    Some(j) =>
      match json_array(j) {
        Ok(a) => Some(a)
        Err(_) => None
      }
    None => None
  }
}

///|
fn parse_type_node(
  node : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> IrType {
  match json_object(node) {
    Err(_) => ir_skip("bad idlType")
    Ok(obj) => {
      if opt_bool(obj, "union") {
        return parse_union_type(obj, cur_pkg, pkg_map)
      }
      let nullable = opt_bool(obj, "nullable")
      let generic = opt_string(obj, "generic")
      let idl_ty = opt_string(obj, "idlType")
      let is_seq = generic == "sequence" || generic == "FrozenArray" ||
        idl_ty == "sequence" || idl_ty == "FrozenArray"
      let is_prom = generic == "Promise" || idl_ty == "Promise"
      if is_seq || is_prom {
        let gts = match generic_args(obj) {
          Some(a) => a
          None =>
            match legacy_generic_args(obj) {
              Some(a) => a
              None => return ir_skip("generic without args")
            }
        }
        if gts.length() != 1 {
          return ir_skip("generic arity")
        }
        let inner = parse_type_node(gts[0], cur_pkg, pkg_map)
        if inner.ir_skipped() {
          return inner
        }
        if is_prom {
          ir_ok("@JsRuntime.Promise[\{inner.mbt}]", nullable)
        } else {
          ir_ok("FixedArray[\{inner.mbt}]", nullable)
        }
      } else if generic == "async_sequence" || generic == "observable" {
        ir_ok("@JsRuntime.Any", nullable)
      } else if generic != "" {
        ir_skip("generic \{generic}")
      } else {
        resolve_iface_type(idl_ty, nullable, cur_pkg, pkg_map)
      }
    }
  }
}

///|
fn parse_param(arg : Json, cur_pkg : String, pkg_map : Map[String, String]) -> IrParam? {
  match json_object(arg) {
    Err(_) => None
    Ok(obj) => {
      let pname = escape_mbt_ident(opt_string(obj, "name"))
      if pname == "" {
        return None
      }
      let optional = opt_bool(obj, "optional")
      match obj.get("idlType") {
        Some(tj) => {
          let ty = parse_type_node(tj, cur_pkg, pkg_map)
          Some(ir_param(pname, ty, optional))
        }
        None => None
      }
    }
  }
}

///|
fn filter_params(ps : Array[IrParam]) -> Array[IrParam] {
  let out : Array[IrParam] = []
  for p in ps {
    if p.name != "" {
      out.push(p)
    }
  }
  out
}

///|
/// URLPattern has two constructors: `(input, baseURL, options?)` and
/// `(input?, options?)`. Keep both. Make `baseURL` optional so the string
/// ctor can omit it; the no-baseURL overload maps as `from_init`.
fn urlpattern_ctor_params(iface : String, ps : Array[IrParam]) -> Array[IrParam]? {
  if iface != "URLPattern" {
    return Some(ps)
  }
  let out : Array[IrParam] = []
  for p in ps {
    if p.name == "baseURL" || p.name == "base_url" {
      out.push({ name: p.name, ty: p.ty, optional: true, js_prop: p.js_prop, dict_group: p.dict_group })
    } else {
      out.push(p)
    }
  }
  Some(out)
}

///|
fn event_init_fields() -> Array[IrParam] {
  [
    ir_dict_param("bubbles", ir_ok("Bool", false)),
    ir_dict_param("cancelable", ir_ok("Bool", false)),
    ir_dict_param("composed", ir_ok("Bool", false)),
  ]
}

///|
fn dict_fields(idl_name : String) -> Array[IrParam] {
  match idl_name {
    "EventInit" => event_init_fields()
    "CustomEventInit" => {
      let out = event_init_fields()
      out.push(ir_dict_param("detail", ir_ok("@JsRuntime.Any", false)))
      out
    }
    "RequestInit" => [
      ir_dict_param("method", ir_ok("String", false)),
      ir_dict_param("headers", ir_ok("@JsRuntime.Any", false)),
      ir_dict_param("body", ir_ok("@JsRuntime.Any", false)),
      ir_dict_param("signal", ir_ok("@Abort.AbortSignal", false)),
      ir_dict_param("mode", ir_ok("String", false)),
      ir_dict_param("credentials", ir_ok("String", false)),
      ir_dict_param("cache", ir_ok("String", false)),
      ir_dict_param("redirect", ir_ok("String", false)),
      ir_dict_param("referrer", ir_ok("String", false)),
      ir_dict_param("referrerPolicy", ir_ok("String", false)),
      ir_dict_param("integrity", ir_ok("String", false)),
      ir_dict_param("keepalive", ir_ok("Bool", false)),
      ir_dict_param("duplex", ir_ok("String", false)),
      ir_dict_param("priority", ir_ok("String", false)),
    ]
    "ReadableWritablePair" => [
      ir_dict_param("readable", ir_ok("ReadableStream", false)),
      ir_dict_param("writable", ir_ok("WritableStream", false)),
    ]
    "ReadableStreamGetReaderOptions" => [
      ir_dict_param("mode", ir_ok("String", false)),
    ]
    "WorkerOptions" => [
      ir_dict_param("type", ir_ok("String", false)),
      ir_dict_param("name", ir_ok("String", false)),
    ]
    "StructuredSerializeOptions" => [
      ir_dict_param("transfer", ir_ok("FixedArray[@JsRuntime.Any]", false)),
    ]
    "LockOptions" => [
      ir_dict_param("mode", ir_ok("String", false)),
      ir_dict_param("ifAvailable", ir_ok("Bool", false)),
      ir_dict_param("steal", ir_ok("Bool", false)),
    ]
    "RelativeTimeFormatOptions" | "CollatorOptions" | "PluralRulesOptions"
    | "DateTimeFormatOptions" | "NumberFormatOptions" => [
      ir_dict_param("localeMatcher", ir_ok("String", false)),
    ]
    "StreamPipeOptions" => [
      ir_dict_param("preventClose", ir_ok("Bool", false)),
      ir_dict_param("preventAbort", ir_ok("Bool", false)),
      ir_dict_param("preventCancel", ir_ok("Bool", false)),
      ir_dict_param("signal", ir_ok("@Abort.AbortSignal", false)),
    ]
    "MemoryDescriptor" => [
      ir_dict_param("initial", ir_ok("Int", false)),
      ir_dict_param("maximum", ir_ok("Int", false)),
      ir_dict_param("address", ir_ok("String", false)),
    ]
    "TableDescriptor" => [
      ir_dict_param("element", ir_ok("String", false)),
      ir_dict_param("initial", ir_ok("Int", false)),
      ir_dict_param("maximum", ir_ok("Int", false)),
      ir_dict_param("address", ir_ok("String", false)),
    ]
    "GlobalDescriptor" => [
      ir_dict_param("value", ir_ok("String", false)),
      ir_dict_param("mutable", ir_ok("Bool", false)),
    ]
    "TagType" => [ir_dict_param("parameters", ir_ok("FixedArray[String]", false))]
    "ExceptionOptions" => [ir_dict_param("traceStack", ir_ok("Bool", false))]
    "EventListenerOptions" => [ir_dict_param("capture", ir_ok("Bool", false))]
    "AddEventListenerOptions" => [
      ir_dict_param("capture", ir_ok("Bool", false)),
      ir_dict_param("once", ir_ok("Bool", false)),
      ir_dict_param("passive", ir_ok("Bool", false)),
      ir_dict_param("signal", ir_ok("@JsRuntime.Any", false)),
    ]
    "QueuingStrategyInit" => [ir_req_dict_param("highWaterMark", ir_ok("Double", false))]
    "QueuingStrategy" => [
      ir_dict_param("highWaterMark", ir_ok("Double", false)),
      ir_dict_param("size", ir_ok("@JsRuntime.Any", false)),
    ]
    "PromiseRejectionEventInit" => {
      let out = event_init_fields()
      out.push(ir_req_dict_param("promise", ir_ok("@JsRuntime.Any", false)))
      out.push(ir_dict_param("reason", ir_ok("@JsRuntime.Any", false)))
      out
    }
    "ListFormatOptions" | "DisplayNamesOptions" | "SegmenterOptions"
    | "DurationFormatOptions" | "LocaleOptions" => [
      ir_dict_param("localeMatcher", ir_ok("String", false)),
      ir_dict_param("type", ir_ok("String", false)),
      ir_dict_param("style", ir_ok("String", false)),
      ir_dict_param("granularity", ir_ok("String", false)),
      ir_dict_param("fallback", ir_ok("String", false)),
    ]
    "FileSystemGetFileOptions" | "FileSystemGetDirectoryOptions" => [
      ir_dict_param("create", ir_ok("Bool", false)),
    ]
    "FileSystemRemoveOptions" | "FileSystemHandleRemoveOptions" => [
      ir_dict_param("recursive", ir_ok("Bool", false)),
    ]
    "PermissionDescriptor" => [ir_req_dict_param("name", ir_ok("String", false))]
    "URLPatternOptions" => [ir_dict_param("ignoreCase", ir_ok("Bool", false))]
    "ErrorOptions" => [ir_dict_param("cause", ir_ok("@JsRuntime.Any", false))]
    "IDBObjectStoreParameters" => [
      ir_dict_param("keyPath", ir_ok("String", false)),
      ir_dict_param("autoIncrement", ir_ok("Bool", false)),
    ]
    "IDBIndexParameters" => [
      ir_dict_param("unique", ir_ok("Bool", false)),
      ir_dict_param("multiEntry", ir_ok("Bool", false)),
    ]
    "FileSystemReadWriteOptions" => [ir_dict_param("at", ir_ok("Double", false))]
    "NodeMkdirOptions" => [ir_dict_param("recursive", ir_ok("Bool", false))]
    "NodeRmOptions" => [
      ir_dict_param("recursive", ir_ok("Bool", false)),
      ir_dict_param("force", ir_ok("Bool", false)),
    ]
    _ => []
  }
}

///|
fn resolve_dict_fields(
  dname : String,
  cur_pkg : String,
  pkg_map : Map[String, String],
  depth : Int,
) -> Array[IrParam] {
  let preset = dict_fields(dname)
  if preset.length() > 0 {
    return preset
  }
  if depth >= 8 {
    return []
  }
  match idl_dicts.get(dname) {
    None => []
    Some(dj) =>
      match json_object(dj) {
        Err(_) => []
        Ok(obj) => {
          let out : Array[IrParam] = []
          let inh = opt_string(obj, "inheritance")
          if inh != "" {
            for p in resolve_dict_fields(inh, cur_pkg, pkg_map, depth + 1) {
              out.push(p)
            }
          }
          match obj.get("members") {
            Some(mj) =>
              match json_array(mj) {
                Ok(ms) =>
                  for m in ms {
                    match json_object(m) {
                      Ok(mo) =>
                        if opt_string(mo, "type") == "field" {
                          let fname = opt_string(mo, "name")
                          let req = opt_bool(mo, "required")
                          match mo.get("idlType") {
                            Some(tj) => {
                              let ty = parse_type_node(tj, cur_pkg, pkg_map)
                              if fname != "" && !ty.ir_skipped() {
                                out.push(
                                  if req {
                                    ir_req_dict_param(fname, ty)
                                  } else {
                                    ir_dict_param(fname, ty)
                                  },
                                )
                              }
                            }
                            None => ()
                          }
                        }
                      Err(_) => ()
                    }
                  }
                Err(_) => ()
              }
            None => ()
          }
          out
        }
      }
  }
}

///|
fn dict_name_from_type_node(
  node : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> String {
  match json_object(node) {
    Err(_) => ""
    Ok(obj) =>
      if opt_bool(obj, "union") {
        match obj.get("idlType") {
          Some(j) =>
            match json_array(j) {
              Ok(arr) => {
                for item in arr {
                  match json_object(item) {
                    Ok(iobj) => {
                      let n = opt_string(iobj, "idlType")
                      if dict_fields(n).length() > 0 {
                        return n
                      }
                    }
                    Err(_) => ()
                  }
                }
                ""
              }
              Err(_) => ""
            }
          None => ""
        }
      } else {
        let n = opt_string(obj, "idlType")
        if resolve_dict_fields(n, cur_pkg, pkg_map, 0).length() > 0 {
          n
        } else {
          ""
        }
      }
  }
}

///|
fn dict_name_from_arg(
  arg : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> String {
  match json_object(arg) {
    Err(_) => ""
    Ok(obj) =>
      match obj.get("idlType") {
        None => ""
        Some(tj) => dict_name_from_type_node(tj, cur_pkg, pkg_map)
      }
  }
}

///|
fn is_trusted_string_union(arg : Json) -> Bool {
  match json_object(arg) {
    Err(_) => false
    Ok(obj) =>
      match obj.get("idlType") {
        None => false
        Some(tj) =>
          match json_object(tj) {
            Err(_) => false
            Ok(tobj) =>
              if !opt_bool(tobj, "union") {
                false
              } else {
                let mut has_str = false
                let mut has_trusted = false
                match tobj.get("idlType") {
                  Some(arr_j) =>
                    match json_array(arr_j) {
                      Ok(arr) =>
                        for item in arr {
                          match json_object(item) {
                            Ok(io) => {
                              let n = opt_string(io, "idlType")
                              if n == "USVString" || n == "DOMString" {
                                has_str = true
                              } else if n.has_prefix("Trusted") {
                                has_trusted = true
                              }
                            }
                            Err(_) => ()
                          }
                        }
                      Err(_) => ()
                    }
                  None => ()
                }
                has_str && has_trusted
              }
          }
      }
  }
}

///|
fn append_parsed_params(
  out : Array[IrParam],
  args : Array[Json],
  cur_pkg : String,
  pkg_map : Map[String, String],
  trusted_as_string? : Bool = false,
) -> Unit {
  let mut group = 0
  for a in args {
    let dname = dict_name_from_arg(a, cur_pkg, pkg_map)
    let fields = if dname != "" {
      resolve_dict_fields(dname, cur_pkg, pkg_map, 0)
    } else {
      []
    }
    if fields.length() > 0 {
      group += 1
      // Two QueuingStrategy dicts on TransformStream both flatten to
      // `highWaterMark`/`size`: prefix the later one with the first word of
      // its argument name (`readableStrategy` -> `readable_high_water_mark`).
      let arg_word = match json_object(a) {
        Ok(obj) => {
          let s = to_snake_case(opt_string(obj, "name"))
          match s.split_once("_") {
            Some((w, _)) => w.to_owned()
            None => s
          }
        }
        Err(_) => ""
      }
      for f in fields {
        let mut clash = false
        for o in out {
          if o.name == f.name {
            clash = true
          }
        }
        out.push(
          {
            name: if clash && arg_word != "" {
              "\{arg_word}_\{to_snake_case(f.name)}"
            } else {
              f.name
            },
            ty: f.ty,
            optional: f.optional,
            js_prop: f.js_prop,
            dict_group: group,
          },
        )
      }
    } else {
      match parse_param(a, cur_pkg, pkg_map) {
        Some(p) =>
          if trusted_as_string && is_trusted_string_union(a) {
            out.push(ir_param(p.name, ir_ok("String", false), p.optional))
          } else {
            out.push(p)
          }
        None => ()
      }
    }
  }
}

///|
fn keep_mapped_params(ps : Array[IrParam]) -> Array[IrParam]? {
  let out : Array[IrParam] = []
  for p in ps {
    if p.ty.ir_skipped() {
      if p.optional {
        continue
      } else {
        return None
      }
    }
    out.push(p)
  }
  Some(uniquify_param_names(out))
}

///|
fn has_trusted_string_union_arg(args : Array[Json]) -> Bool {
  for a in args {
    if is_trusted_string_union(a) {
      return true
    }
  }
  false
}

///|
fn adjust_mutable_bytes_params(
  iface_name : String,
  op_name : String,
  ps : Array[IrParam],
) -> Array[IrParam] {
  let mut_param = match (iface_name, op_name) {
    ("Crypto", "getRandomValues") => "array"
    ("TextEncoder", "encodeInto") => "destination"
    ("ReadableStreamBYOBReader", "read") => "view"
    _ => ""
  }
  if mut_param == "" {
    return ps
  }
  let out : Array[IrParam] = []
  for p in ps {
    if p.name == mut_param {
      out.push({
        name: p.name,
        ty: ir_ok("FixedArray[Byte]", p.ty.nullable),
        optional: p.optional,
        js_prop: p.js_prop,
        dict_group: p.dict_group,
      })
    } else {
      out.push(p)
    }
  }
  out
}

///|
fn parse_member(
  mem : Json,
  iface_name : String,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> Array[IrMember] {
  match json_object(mem) {
    Err(_) => []
    Ok(obj) => {
      let kind_s = opt_string(obj, "type")
      let special = opt_string(obj, "special")
      match kind_s {
        "iterable" | "maplike" | "setlike" if !opt_bool(obj, "async") => {
          let tys : Array[IrType] = []
          match obj.get("idlType") {
            Some(tj) =>
              match json_array(tj) {
                Ok(arr) =>
                  for t in arr {
                    tys.push(parse_type_node(t, cur_pkg, pkg_map))
                  }
                Err(_) => ()
              }
            None => ()
          }
          if tys.is_empty() || tys.length() > 2 {
            return []
          }
          let params = if tys.length() == 2 {
            [ir_param("key", tys[0], false)]
          } else {
            []
          }
          [{
            kind: Iterable,
            name: kind_s,
            params,
            ret: tys[tys.length() - 1],
            read_only: true,
            skip_reason: "",
          }]
        }
        "constructor" => {
          let raw_args = match obj.get("arguments") {
            Some(aj) =>
              match json_array(aj) {
                Ok(args) => args
                Err(_) => []
              }
            None => []
          }
          let out : Array[IrMember] = []
          let variants = if has_trusted_string_union_arg(raw_args) {
            [true, false]
          } else {
            [false]
          }
          for trusted_as_str in variants {
            let ps : Array[IrParam] = []
            append_parsed_params(
              ps,
              raw_args,
              cur_pkg,
              pkg_map,
              trusted_as_string=trusted_as_str,
            )
            match keep_mapped_params(filter_params(ps)) {
              None =>
                out.push({
                  kind: Constructor,
                  name: iface_name,
                  params: [],
                  ret: ir_ok(mbt_type_name(iface_name), false),
                  read_only: false,
                  skip_reason: "unmapped required param",
                })
              Some(ps2) =>
                match urlpattern_ctor_params(iface_name, ps2) {
                  None =>
                    out.push({
                      kind: Constructor,
                      name: iface_name,
                      params: [],
                      ret: ir_ok(mbt_type_name(iface_name), false),
                      read_only: false,
                      skip_reason: "skipped URLPattern overload",
                    })
                  Some(ps3) =>
                    out.push({
                      kind: Constructor,
                      name: iface_name,
                      params: ps3,
                      ret: ir_ok(mbt_type_name(iface_name), false),
                      read_only: false,
                      skip_reason: "",
                    })
                }
            }
          }
          out
        }
        "operation" => {
          let op_name = opt_string(obj, "name")
          if op_name == "" {
            return []
          }
          let raw_args = match obj.get("arguments") {
            Some(aj) =>
              match json_array(aj) {
                Ok(args) => args
                Err(_) => []
              }
            None => []
          }
          let ps : Array[IrParam] = []
          append_parsed_params(ps, raw_args, cur_pkg, pkg_map)
          let ps2 = match keep_mapped_params(filter_params(ps)) {
            None =>
              return [{
                kind: Method,
                name: op_name,
                params: [],
                ret: ir_ok("Unit", false),
                read_only: false,
                skip_reason: "unmapped required param",
              }]
            Some(kept) => adjust_mutable_bytes_params(iface_name, op_name, kept)
          }
          let raw_ret = match obj.get("idlType") {
            Some(tj) => parse_type_node(tj, cur_pkg, pkg_map)
            None => ir_ok("Unit", false)
          }
          let ret = if iface_name == "Crypto" && op_name == "getRandomValues" {
            ir_ok("FixedArray[Byte]", raw_ret.nullable)
          } else {
            raw_ret
          }
          if special == "static" || opt_string(obj, "special") == "static" {
            [{
              kind: StaticMethod,
              name: op_name,
              params: ps2,
              ret,
              read_only: false,
              skip_reason: "",
            }]
          } else {
            [{
              kind: Method,
              name: op_name,
              params: ps2,
              ret,
              read_only: false,
              skip_reason: "",
            }]
          }
        }
        "attribute" => {
          let aname = opt_string(obj, "name")
          let ro = opt_bool(obj, "readonly")
          let ty = if iface_name == "File" && aname == "lastModified" {
            ir_ok("Double", false)
          } else {
            match obj.get("idlType") {
              Some(tj) => parse_type_node(tj, cur_pkg, pkg_map)
              None => ir_skip("attribute without type")
            }
          }
          [{
            kind: Getter,
            name: aname,
            params: [],
            ret: ty,
            read_only: ro,
            skip_reason: "",
          }]
        }
        "const" => {
          let cname = opt_string(obj, "name")
          if cname == "" {
            return []
          }
          let ty = match obj.get("idlType") {
            Some(tj) => parse_type_node(tj, cur_pkg, pkg_map)
            None => ir_skip("const without type")
          }
          [{
            kind: Constant,
            name: cname,
            params: [],
            ret: ty,
            read_only: true,
            skip_reason: "",
          }]
        }
        _ => []
      }
    }
  }
}

///|
fn parse_iface(
  name : String,
  json : Json,
  cur_pkg : String,
  docs_url : String,
) -> IrIface? {
  if is_forbidden(name) {
    return None
  }
  match json_object(json) {
    Err(_) => None
    Ok(obj) => {
      let idl_kind = opt_string(obj, "type")
      let pkg_map = iface_pkg_map()
      let is_mixin = idl_kind == "interface mixin"
      let pkg = match pkg_map.get(name) {
        Some(p) => p
        None =>
          if is_mixin {
            ""
          } else {
            return None
          }
      }
      ignore(cur_pkg)
      let inheritance = opt_string(obj, "inheritance")
      let members : Array[IrMember] = []
      match obj.get("members") {
        Some(mj) =>
          match json_array(mj) {
            Ok(ms) =>
              for m in ms {
                let parsed = parse_member(m, name, pkg, pkg_map)
                if parsed.is_empty() {
                  match json_object(m) {
                    Err(_) => ()
                    Ok(mo) => {
                      let n = opt_string(mo, "name")
                      let t = opt_string(mo, "type")
                      let sp = opt_string(mo, "special")
                      let skip_name = if n != "" {
                        n
                      } else if sp != "" {
                        sp
                      } else {
                        t
                      }
                      if skip_name != "" {
                        let reason = if t == "async_iterable" ||
                          (t == "iterable" && opt_bool(mo, "async")) {
                          "async iterable"
                        } else if sp != "" {
                          "special \{sp}"
                        } else {
                          "unsupported IDL member (\{t})"
                        }
                        members.push({
                          kind: Method,
                          name: skip_name,
                          params: [],
                          ret: ir_ok("Unit", false),
                          read_only: false,
                          skip_reason: reason,
                        })
                      }
                    }
                  }
                } else {
                  for mem in parsed {
                    members.push(mem)
                    if !member_skipped(mem) &&
                      mem.kind is Getter &&
                      !mem.read_only &&
                      mem.ret.mbt != "" {
                      members.push({
                        kind: Setter,
                        name: mem.name,
                        params: [ir_param("value", mem.ret, false)],
                        ret: ir_ok("Unit", false),
                        read_only: false,
                        skip_reason: "",
                      })
                    }
                  }
                }
              }
            Err(_) => ()
          }
        None => ()
      }
      let kind = if is_mixin {
        Mixin
      } else if idl_kind == "namespace" {
        Namespace
      } else {
        Interface
      }
      Some({
        name,
        kind,
        pkg,
        inheritance,
        members,
        docs_url,
      })
    }
  }
}

fn strip_pkg_qual(s : String, pkg : String) -> String {
  if pkg == "" {
    return s
  }
  let needle = "@\{pkg}."
  s.split(needle).to_array().join("")
}

///|
fn localize_member(mem : IrMember, pkg : String) -> IrMember {
  let params : Array[IrParam] = []
  for p in mem.params {
    params.push({
      name: p.name,
      ty: {
        mbt: strip_pkg_qual(p.ty.mbt, pkg),
        nullable: p.ty.nullable,
        skip_reason: p.ty.skip_reason,
      },
      optional: p.optional,
      js_prop: p.js_prop,
      dict_group: p.dict_group,
    })
  }
  {
    kind: mem.kind,
    name: mem.name,
    params,
    ret: {
      mbt: strip_pkg_qual(mem.ret.mbt, pkg),
      nullable: mem.ret.nullable,
      skip_reason: mem.ret.skip_reason,
    },
    read_only: mem.read_only,
    skip_reason: mem.skip_reason,
  }
}

///|
fn copy_mixin_members(world : IrWorld, target : String, mix_name : String) -> Unit {
  match world.ifaces.get(target) {
    None => ()
    Some(tgt) =>
      match world.ifaces.get(mix_name) {
        None => ()
        Some(src) => {
          let members = tgt.members
          for m in src.members {
            members.push(localize_member(m, tgt.pkg))
          }
          world.ifaces.set(target, {
            name: tgt.name,
            kind: tgt.kind,
            pkg: tgt.pkg,
            inheritance: tgt.inheritance,
            members,
            docs_url: tgt.docs_url,
          })
        }
      }
  }
}

///|
fn pkg_for_global(gname : String) -> String {
  for api in wintercg_globals() {
    if name(api) == gname {
      return pkg(api)
    }
  }
  ""
}

///|
fn ingest_global_ops(world : IrWorld, mix : IrIface) -> Unit {
  for mem in mix.members {
    let p = pkg_for_global(mem.name)
    if p == "" || p == "JsRuntime" {
      continue
    }
    let loc = localize_member(mem, p)
    match world.ifaces.get(mem.name) {
      Some(g) => {
        g.members.push(loc)
        world.ifaces.set(mem.name, g)
      }
      None =>
        world.ifaces.set(
          mem.name,
          {
            name: mem.name,
            kind: Global,
            pkg: p,
            inheritance: "",
            members: [loc],
            docs_url: mix.docs_url,
          },
        )
    }
  }
}

///|
fn apply_extended(world : IrWorld, ext : Map[String, Json], docs_url : String) -> Unit {
  for _, items_j in ext {
    match json_array(items_j) {
      Err(_) => ()
      Ok(items) =>
        for item in items {
          match json_object(item) {
            Err(_) => ()
            Ok(obj) => {
              let t = opt_string(obj, "type")
              if t == "includes" {
                copy_mixin_members(
                  world,
                  opt_string(obj, "target"),
                  opt_string(obj, "includes"),
                )
              } else if t == "interface mixin" {
                let mx_name = opt_string(obj, "name")
                match parse_iface(mx_name, item, "", docs_url) {
                  Some(mx) => {
                    world.ifaces.set(mx.name, mx)
                    ingest_global_ops(world, mx)
                  }
                  None => ()
                }
              }
            }
          }
        }
    }
  }
}

///|
fn collect_idl_defs_from_file(path : String) -> Unit {
  if !file_exists(path) {
    return
  }
  match read_utf8_file(path) {
    Err(_) => ()
    Ok(text) =>
      match parse_json_text(text) {
        Err(_) => ()
        Ok(root) =>
          match json_object(root) {
            Err(_) => ()
            Ok(doc) =>
              match doc.get("idlparsed") {
                Some(idl_j) =>
                  match json_object(idl_j) {
                    Err(_) => ()
                    Ok(idl) =>
                      match idl.get("idlNames") {
                        Some(names_j) =>
                          match json_object(names_j) {
                            Err(_) => ()
                            Ok(names) => {
                              for n, def_j in names {
                                match json_object(def_j) {
                                  Ok(obj) => {
                                    let t = opt_string(obj, "type")
                                    if t == "enum" {
                                      idl_enums.set(n, true)
                                    } else if t == "dictionary" {
                                      idl_dicts.set(n, def_j)
                                    }
                                  }
                                  Err(_) => ()
                                }
                              }
                            }
                          }
                        None => ()
                      }
                  }
                None => ()
              }
          }
      }
  }
}

///|
fn load_idl_file_only(path : String, world : IrWorld) -> IrWorld {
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
            Ok(doc) => {
              let docs_url = match doc.get("spec") {
                Some(sj) =>
                  match json_object(sj) {
                    Ok(so) => opt_string(so, "url")
                    Err(_) => ""
                  }
                None => ""
              }
              match doc.get("idlparsed") {
                Some(idl_j) =>
                  match json_object(idl_j) {
                    Err(_) => world
                    Ok(idl) =>
                      match idl.get("idlNames") {
                        Some(names_j) =>
                          match json_object(names_j) {
                            Err(_) => world
                            Ok(names) => {
                              let w = world
                              for n, iface_j in names {
                                if is_forbidden(n) {
                                  continue
                                }
                                match parse_iface(n, iface_j, "", docs_url) {
                                  Some(i) => w.ifaces.set(n, i)
                                  None => ()
                                }
                              }
                              match idl.get("idlExtendedNames") {
                                Some(ext_j) =>
                                  match json_object(ext_j) {
                                    Ok(ext) => apply_extended(w, ext, docs_url)
                                    Err(_) => ()
                                  }
                                None => ()
                              }
                              w
                            }
                          }
                        None => world
                      }
                  }
                None => world
              }
            }
          }
      }
  }
}

///|
pub fn load_idl_file(path : String, world : IrWorld) -> IrWorld {
  collect_idl_defs_from_file(path)
  load_idl_file_only(path, world)
}

///|
pub fn build_ir_world() -> IrWorld {
  idl_enums.clear()
  idl_dicts.clear()
  let w : IrWorld = { ifaces: Map([]) }
  let specs : Map[String, Bool] = Map([])
  for api in phase1() {
    specs.set(spec(api), true)
  }
  for s, _ in specs {
    let path = spec_json_path(s)
    if path != "" {
      collect_idl_defs_from_file(path)
    }
  }
  let mut w1 = w
  for s, _ in specs {
    let path = spec_json_path(s)
    if path != "" {
      w1 = load_idl_file_only(path, w1)
    }
  }
  let mut w2 = w1
  for p in phase1_packages() {
    w2 = load_ecma_ir(w2, p)
  }
  for p in phase2_packages() {
    w2 = load_ecma_ir(w2, p)
  }
  w2
}
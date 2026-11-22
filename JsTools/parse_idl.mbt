///|
/// Walk w3c/webref `idlparsed` JSON into `IrWorld`.

///|
let idl_enums : Map[String, Bool] = Map([])

///|
let idl_typedefs : Map[String, Json] = Map([])

///|
let idl_callbacks : Map[String, Bool] = Map([])

///|
let idl_dicts : Map[String, Json] = Map([])

///|
let idl_partial_dict_members : Map[String, Array[Json]] = Map([])

///|
fn can_import_pkg(cur_pkg : String, target_pkg : String) -> Bool {
  if cur_pkg == "" || target_pkg == "" || cur_pkg == target_pkg {
    return true
  }
  let cr = pkg_rank(cur_pkg)
  let tr = pkg_rank(target_pkg)
  if cr == 0 && tr == 0 {
    true
  } else if cr == 0 {
    false
  } else {
    tr < cr
  }
}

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
      if pkg_rank(p) > 0 {
        ir_skip("out-of-scope browser DOM type \{idl_name}")
      } else if p == cur_pkg {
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
      out.push({ name: p.name, ty: p.ty, optional: true, variadic: p.variadic, js_prop: p.js_prop, dict_group: p.dict_group })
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
            variadic: f.variadic,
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
        variadic: p.variadic,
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
        Some(p) =>
          if pkg_rank(p) > 0 {
            return None
          } else {
            p
          }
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
      variadic: p.variadic,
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
fn resolve_iface_type_dom(
  idl_name : String,
  nullable : Bool,
  cur_pkg : String,
  pkg_map : Map[String, String],
  depth : Int,
) -> IrType {
  if is_forbidden(idl_name) {
    return ir_skip("forbidden type \{idl_name}")
  }
  if idl_name == "HTMLDocument" {
    return resolve_iface_type_dom("Document", nullable, cur_pkg, pkg_map, depth + 1)
  }
  if idl_name == "CSSStyleProperties" {
    return resolve_iface_type_dom(
      "CSSStyleDeclaration",
      nullable,
      cur_pkg,
      pkg_map,
      depth + 1,
    )
  }
  let prim = match idl_name {
    "undefined" | "void" => "Unit"
    "boolean" => "Bool"
    "byte" | "octet" | "short" | "long" | "unsigned short" | "unsigned long" => "Int"
    "long long" | "unsigned long long" => "Int"
    "float" | "double" | "unrestricted float" | "unrestricted double" => "Double"
    "DOMString" | "ByteString" | "USVString" | "CSSOMString" | "string"
    | "TrustedHTML" | "TrustedScript" | "TrustedScriptURL" | "TrustedType" => "String"
    "any" | "object" | "symbol" => "@JsRuntime.Any"
    "ArrayBuffer" | "Uint8Array" | "BufferSource" | "AllowSharedBufferSource"
    | "ArrayBufferView" => "Bytes"
    "Uint8ClampedArray" | "ImageDataArray" => "FixedArray[Byte]"
    "Float32Array" | "Int32Array" | "Uint32Array" | "Uint16Array" | "Int16Array"
    | "Int8Array" | "Float16Array" | "Float32List" | "Int32List" | "Uint32List" =>
      "@JsRuntime.Any"
    "DOMHighResTimeStamp" | "EpochTimeStamp" => "Double"
    _ => ""
  }
  if prim != "" {
    if nullable && prim != "Unit" {
      return ir_ok("\{prim}?", true)
    }
    return ir_ok(prim, false)
  }
  if depth < 8 {
    match idl_typedefs.get(idl_name) {
      Some(tj) => {
        let resolved = parse_type_node_dom_depth(tj, cur_pkg, pkg_map, depth + 1)
        if !resolved.ir_skipped() {
          if nullable && resolved.mbt != "Unit" && !resolved.mbt.has_suffix("?") {
            return ir_ok("\{resolved.mbt}?", true)
          }
          return resolved
        }
      }
      None => ()
    }
  }
  let mapped = match idl_name {
    "EventHandler" | "OnErrorEventHandler" | "OnBeforeUnloadEventHandler"
    | "EventListener" | "EventListenerObject" | "Function" | "VoidFunction"
    | "MutationCallback" | "ResizeObserverCallback" | "IntersectionObserverCallback"
    | "PerformanceObserverCallback" | "FrameRequestCallback" | "IdleRequestCallback"
    | "BlobCallback" | "PositionCallback" | "PositionErrorCallback"
    | "DecodeSuccessCallback" | "DecodeErrorCallback" | "RTCSessionDescriptionCallback"
    | "RTCPeerConnectionErrorCallback" | "NavigatorUserMediaSuccessCallback"
    | "NavigatorUserMediaErrorCallback" | "CanvasImageSource" | "TexImageSource"
    | "ImageBitmapSource" | "RenderingContext" | "OffscreenRenderingContext"
    | "BlobPart" | "FormDataEntryValue" | "HeadersInit" | "BodyInit"
    | "XMLHttpRequestBodyInit" | "WindowProxy" | "MessageEventSource" =>
      "@JsRuntime.Any"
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
  if idl_callbacks.get(idl_name) is Some(_) {
    if nullable {
      return ir_ok("@JsRuntime.Any?", true)
    }
    return ir_ok("@JsRuntime.Any", false)
  }
  let tn = mbt_type_name(idl_name)
  match pkg_map.get(idl_name) {
    Some(p) =>
      if !can_import_pkg(cur_pkg, p) {
        if nullable {
          ir_ok("@JsRuntime.Any?", true)
        } else {
          ir_ok("@JsRuntime.Any", false)
        }
      } else if p == cur_pkg {
        ir_ok(tn, nullable)
      } else {
        ir_ok("@\{p}.\{tn}", nullable)
      }
    None =>
      if idl_dicts.get(idl_name) is Some(_) {
        if nullable {
          ir_ok("@JsRuntime.Any?", true)
        } else {
          ir_ok("@JsRuntime.Any", false)
        }
      } else {
        ir_skip("unknown interface \{idl_name}")
      }
  }
}

///|
fn parse_union_type_dom(
  obj : Map[String, Json],
  cur_pkg : String,
  pkg_map : Map[String, String],
  depth : Int,
) -> IrType {
  let nullable = opt_bool(obj, "nullable")
  let arms : Array[IrType] = []
  let mut skipped = false
  match obj.get("idlType") {
    Some(j) =>
      match json_array(j) {
        Ok(arr) =>
          for item in arr {
            let t = parse_type_node_dom_depth(item, cur_pkg, pkg_map, depth + 1)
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
fn parse_type_node_dom(
  node : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> IrType {
  parse_type_node_dom_depth(node, cur_pkg, pkg_map, 0)
}

///|
fn parse_type_node_dom_depth(
  node : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
  depth : Int,
) -> IrType {
  if depth > 12 {
    return ir_skip("type recursion limit")
  }
  match json_object(node) {
    Err(_) => ir_skip("bad idlType")
    Ok(obj) => {
      if opt_bool(obj, "union") {
        return parse_union_type_dom(obj, cur_pkg, pkg_map, depth)
      }
      let nullable = opt_bool(obj, "nullable")
      let generic = opt_string(obj, "generic")
      let idl_ty = opt_string(obj, "idlType")
      let is_seq = generic == "sequence" ||
        generic == "FrozenArray" ||
        generic == "ObservableArray" ||
        idl_ty == "sequence" ||
        idl_ty == "FrozenArray" ||
        idl_ty == "ObservableArray"
      let is_prom = generic == "Promise" || idl_ty == "Promise"
      if is_seq || is_prom {
        let gts = match generic_args(obj) {
          Some(a) => a
          None => return ir_skip("generic without args")
        }
        if gts.length() != 1 {
          return ir_skip("generic arity")
        }
        let inner = parse_type_node_dom_depth(gts[0], cur_pkg, pkg_map, depth + 1)
        if inner.ir_skipped() {
          return inner
        }
        if is_prom {
          ir_ok("@JsRuntime.Promise[\{inner.mbt}]", nullable)
        } else {
          ir_ok("FixedArray[\{inner.mbt}]", nullable)
        }
      } else if generic == "record" || generic == "async_sequence" || generic == "observable" {
        if nullable {
          ir_ok("@JsRuntime.Any?", true)
        } else {
          ir_ok("@JsRuntime.Any", false)
        }
      } else if generic != "" {
        ir_skip("generic \{generic}")
      } else {
        resolve_iface_type_dom(idl_ty, nullable, cur_pkg, pkg_map, depth)
      }
    }
  }
}

///|
fn parse_param_dom(arg : Json, cur_pkg : String, pkg_map : Map[String, String]) -> IrParam? {
  match json_object(arg) {
    Err(_) => None
    Ok(obj) => {
      let pname = escape_mbt_ident(opt_string(obj, "name"))
      if pname == "" {
        return None
      }
      let optional = opt_bool(obj, "optional")
      let variadic = opt_bool(obj, "variadic")
      match obj.get("idlType") {
        Some(tj) => {
          let ty = parse_type_node_dom(tj, cur_pkg, pkg_map)
          if variadic {
            if ty.ir_skipped() {
              Some(ir_variadic_param(pname, ty))
            } else {
              Some(ir_variadic_param(pname, ir_ok("FixedArray[\{ty.mbt}]", false)))
            }
          } else {
            Some(ir_param(pname, ty, optional))
          }
        }
        None => None
      }
    }
  }
}

///|
fn append_dict_members_dom(
  ms : Array[Json],
  cur_pkg : String,
  pkg_map : Map[String, String],
  out : Array[IrParam],
) -> Unit {
  for m in ms {
    match json_object(m) {
      Ok(mo) =>
        if opt_string(mo, "type") == "field" {
          let fname = opt_string(mo, "name")
          let req = opt_bool(mo, "required")
          match mo.get("idlType") {
            Some(tj) => {
              let ty = parse_type_node_dom(tj, cur_pkg, pkg_map)
              if fname != "" && !ty.ir_skipped() {
                let mut dup = false
                for ex in out {
                  if ex.js_prop == fname {
                    dup = true
                  }
                }
                if !dup {
                  out.push(
                    if req {
                      ir_req_dict_param(fname, ty)
                    } else {
                      ir_dict_param(fname, ty)
                    },
                  )
                }
              }
            }
            None => ()
          }
        }
      Err(_) => ()
    }
  }
}

///|
fn resolve_dict_fields_dom(
  dname : String,
  cur_pkg : String,
  pkg_map : Map[String, String],
  depth : Int,
) -> Array[IrParam] {
  if depth >= 8 {
    return []
  }
  let out : Array[IrParam] = []
  match idl_dicts.get(dname) {
    None => ()
    Some(dj) =>
      match json_object(dj) {
        Err(_) => ()
        Ok(obj) => {
          let inh = opt_string(obj, "inheritance")
          if inh != "" {
            for p in resolve_dict_fields_dom(inh, cur_pkg, pkg_map, depth + 1) {
              out.push(p)
            }
          }
          match obj.get("members") {
            Some(mj) =>
              match json_array(mj) {
                Ok(ms) => append_dict_members_dom(ms, cur_pkg, pkg_map, out)
                Err(_) => ()
              }
            None => ()
          }
        }
      }
  }
  match idl_partial_dict_members.get(dname) {
    Some(extra) => append_dict_members_dom(extra, cur_pkg, pkg_map, out)
    None => ()
  }
  out
}

///|
fn dict_name_from_type_node_dom(
  node : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> String {
  match json_object(node) {
    Err(_) => ""
    Ok(obj) =>
      if opt_bool(obj, "union") {
        ""
      } else {
        let n = opt_string(obj, "idlType")
        if idl_dicts.get(n) is Some(_) {
          let fields = resolve_dict_fields_dom(n, cur_pkg, pkg_map, 0)
          if fields.length() > 0 && fields.length() <= 32 {
            n
          } else {
            ""
          }
        } else {
          ""
        }
      }
  }
}

///|
fn dict_name_from_arg_dom(
  arg : Json,
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> String {
  match json_object(arg) {
    Err(_) => ""
    Ok(obj) =>
      match obj.get("idlType") {
        None => ""
        Some(tj) => dict_name_from_type_node_dom(tj, cur_pkg, pkg_map)
      }
  }
}

///|
fn append_parsed_params_dom(
  out : Array[IrParam],
  args : Array[Json],
  cur_pkg : String,
  pkg_map : Map[String, String],
) -> Unit {
  let mut group = 0
  for a in args {
    let dname = dict_name_from_arg_dom(a, cur_pkg, pkg_map)
    let fields = if dname != "" {
      resolve_dict_fields_dom(dname, cur_pkg, pkg_map, 0)
    } else {
      []
    }
    if fields.length() > 0 {
      group += 1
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
        out.push({
          name: if clash && arg_word != "" {
            "\{arg_word}_\{to_snake_case(f.name)}"
          } else {
            f.name
          },
          ty: f.ty,
          optional: f.optional,
          variadic: f.variadic,
          js_prop: f.js_prop,
          dict_group: group,
        })
      }
    } else {
      match parse_param_dom(a, cur_pkg, pkg_map) {
        Some(p) => out.push(p)
        None => ()
      }
    }
  }
}

///|
fn strip_qmark_local(s : String) -> String {
  if s.has_suffix("?") {
    s[:s.length() - 1].to_owned()
  } else {
    s
  }
}

///|
fn adjust_mutable_bytes_params_dom(
  _iface_name : String,
  op_name : String,
  ps : Array[IrParam],
) -> Array[IrParam] {
  let out : Array[IrParam] = []
  for p in ps {
    let is_mut_buf = match op_name {
      "readPixels" => (p.name == "pixels" || p.name == "dst_data") && strip_qmark_local(p.ty.mbt) == "Bytes"
      "getBufferSubData" => (p.name == "dst_buffer" || p.name == "dst_data") && strip_qmark_local(p.ty.mbt) == "Bytes"
      "getByteFrequencyData" | "getByteTimeDomainData" => p.name == "array" && strip_qmark_local(p.ty.mbt) == "Bytes"
      _ => false
    }
    if is_mut_buf {
      out.push({
        name: p.name,
        ty: ir_ok("FixedArray[Byte]", p.ty.nullable),
        optional: p.optional,
        variadic: p.variadic,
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
fn adjust_mutable_bytes_return_dom(
  iface_name : String,
  op_name : String,
  ret : IrType,
) -> IrType {
  if iface_name == "GPUBuffer" && op_name == "getMappedRange" {
    ir_ok("FixedArray[Byte]", false)
  } else {
    ret
  }
}

///|
fn is_int_type_mbt(mbt : String) -> Bool {
  mbt == "Int"
}

///|
fn parse_member_dom(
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
                    tys.push(parse_type_node_dom(t, cur_pkg, pkg_map))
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
          let ps : Array[IrParam] = []
          append_parsed_params_dom(ps, raw_args, cur_pkg, pkg_map)
          match keep_mapped_params(filter_params(ps)) {
            None =>
              [{
                kind: Constructor,
                name: iface_name,
                params: [],
                ret: ir_ok(mbt_type_name(iface_name), false),
                read_only: false,
                skip_reason: "unmapped required param",
              }]
            Some(ps2) =>
              [{
                kind: Constructor,
                name: iface_name,
                params: ps2,
                ret: ir_ok(mbt_type_name(iface_name), false),
                read_only: false,
                skip_reason: "",
              }]
          }
        }
        "operation" => {
          let op_name = opt_string(obj, "name")
          let raw_args = match obj.get("arguments") {
            Some(aj) =>
              match json_array(aj) {
                Ok(args) => args
                Err(_) => []
              }
            None => []
          }
          let ps : Array[IrParam] = []
          append_parsed_params_dom(ps, raw_args, cur_pkg, pkg_map)
          let raw_ret = match obj.get("idlType") {
            Some(tj) => parse_type_node_dom(tj, cur_pkg, pkg_map)
            None => ir_ok("Unit", false)
          }
          let ret = adjust_mutable_bytes_return_dom(iface_name, op_name, raw_ret)
          if special == "getter" && raw_args.length() == 1 {
            match keep_mapped_params(filter_params(ps)) {
              Some(ps2) if ps2.length() == 1 && is_int_type_mbt(ps2[0].ty.mbt) =>
                return [{
                  kind: IndexedGetter,
                  name: op_name,
                  params: ps2,
                  ret,
                  read_only: true,
                  skip_reason: "",
                }]
              _ => ()
            }
          }
          if op_name == "" {
            return []
          }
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
            Some(kept) => adjust_mutable_bytes_params_dom(iface_name, op_name, kept)
          }
          if special == "static" {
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
          let ty = match obj.get("idlType") {
            Some(tj) => parse_type_node_dom(tj, cur_pkg, pkg_map)
            None => ir_skip("attribute without type")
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
            Some(tj) => parse_type_node_dom(tj, cur_pkg, pkg_map)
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
fn parse_members_array_dom(
  ms : Array[Json],
  name : String,
  pkg : String,
  pkg_map : Map[String, String],
  out : Array[IrMember],
) -> Unit {
  for m in ms {
    let parsed = parse_member_dom(m, name, pkg, pkg_map)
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
            out.push({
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
        out.push(mem)
        if !member_skipped(mem) &&
          mem.kind is Getter &&
          !mem.read_only &&
          mem.ret.mbt != "" {
          out.push({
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
}

///|
fn parse_iface_dom(
  name : String,
  json : Json,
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
        Some(p) =>
          if pkg_rank(p) == 0 && !is_mixin {
            return None
          } else if is_mixin {
            ""
          } else {
            p
          }
        None =>
          if is_mixin {
            ""
          } else {
            return None
          }
      }
      let raw_inh = opt_string(obj, "inheritance")
      let inheritance = if raw_inh != "" {
        match pkg_map.get(raw_inh) {
          Some(ip) => if can_import_pkg(pkg, ip) { raw_inh } else { "" }
          None => ""
        }
      } else {
        ""
      }
      let members : Array[IrMember] = []
      match obj.get("members") {
        Some(mj) =>
          match json_array(mj) {
            Ok(ms) => parse_members_array_dom(ms, name, pkg, pkg_map, members)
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

///|
fn collect_at_packages_in_str(s : String, imports : Map[String, Bool]) -> Unit {
  for part in s.split("@") {
    match part.split_once(".") {
      Some((dep, _)) =>
        if dep != "" {
          imports.set(dep.to_owned(), true)
        }
      None => ()
    }
  }
}

///|
fn sanitize_type_for_pkg(ty : IrType, pkg : String) -> IrType {
  if pkg == "" {
    return ty
  }
  let needle = "@\{pkg}."
  let s = ty.mbt.split(needle).to_array().join("")
  let extra : Map[String, Bool] = Map([])
  collect_at_packages_in_str(s, extra)
  for dep, _ in extra {
    if dep != "JsRuntime" && dep != pkg && !can_import_pkg(pkg, dep) {
      if s.has_prefix("FixedArray[") && s.has_suffix("]") {
        let inn = s[11:s.length() - 1].to_owned()
        let q = if inn.has_suffix("?") { "?" } else { "" }
        return ir_ok("FixedArray[@JsRuntime.Any\{q}]", ty.nullable)
      }
      if s.has_prefix("@JsRuntime.Promise[") && s.has_suffix("]") {
        let inn = s[19:s.length() - 1].to_owned()
        let q = if inn.has_suffix("?") { "?" } else { "" }
        return ir_ok("@JsRuntime.Promise[@JsRuntime.Any\{q}]", ty.nullable)
      }
      return if ty.nullable || s.has_suffix("?") {
        ir_ok("@JsRuntime.Any?", true)
      } else {
        ir_ok("@JsRuntime.Any", false)
      }
    }
  }
  { mbt: s, nullable: ty.nullable, skip_reason: ty.skip_reason }
}

///|
fn localize_member_dom(mem : IrMember, pkg : String) -> IrMember {
  let params : Array[IrParam] = []
  for p in mem.params {
    params.push({
      name: p.name,
      ty: sanitize_type_for_pkg(p.ty, pkg),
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
    ret: sanitize_type_for_pkg(mem.ret, pkg),
    read_only: mem.read_only,
    skip_reason: mem.skip_reason,
  }
}

///|
fn member_sig_key(m : IrMember) -> String {
  let k = match m.kind {
    Constructor => "ctor"
    Method => "meth"
    StaticMethod => "smeth"
    Getter => "get"
    Setter => "set"
    Attribute => "attr"
    Constant => "const"
    Iterable => "iter"
    IndexedGetter => "idx"
  }
  let ps = m.params.map(fn(p) { p.ty.mbt }).join(",")
  "\{k}:\{m.name}(\{ps})"
}

///|
fn append_unique_members(dst : Array[IrMember], src : Array[IrMember]) -> Unit {
  let seen : Map[String, Bool] = Map([])
  for m in dst {
    seen.set(member_sig_key(m), true)
  }
  for m in src {
    let key = member_sig_key(m)
    if seen.get(key) is None {
      seen.set(key, true)
      dst.push(m)
    }
  }
}

///|
fn copy_mixin_members_dom(
  world : IrWorld,
  mixins : Map[String, IrIface],
  target : String,
  mix_name : String,
) -> Unit {
  let tgt_opt = match mixins.get(target) {
    Some(m) => Some((m, true))
    None =>
      match world.ifaces.get(target) {
        Some(i) if pkg_rank(i.pkg) > 0 => Some((i, false))
        _ => None
      }
  }
  match tgt_opt {
    None => ()
    Some((tgt, is_mix_tgt)) =>
      match mixins.get(mix_name) {
        None => ()
        Some(src) => {
          let localized : Array[IrMember] = []
          for m in src.members {
            localized.push(localize_member_dom(m, tgt.pkg))
          }
          let members = tgt.members
          append_unique_members(members, localized)
          let updated = {
            name: tgt.name,
            kind: tgt.kind,
            pkg: tgt.pkg,
            inheritance: tgt.inheritance,
            members,
            docs_url: tgt.docs_url,
          }
          if is_mix_tgt {
            mixins.set(target, updated)
          } else {
            world.ifaces.set(target, updated)
          }
        }
      }
  }
}

///|
fn collect_idl_defs_dom_from_file(path : String) -> Unit {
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
                    Ok(idl) => {
                      match idl.get("idlNames") {
                        Some(names_j) =>
                          match json_object(names_j) {
                            Err(_) => ()
                            Ok(names) =>
                              for n, def_j in names {
                                match json_object(def_j) {
                                  Ok(obj) => {
                                    let t = opt_string(obj, "type")
                                    if t == "enum" {
                                      idl_enums.set(n, true)
                                    } else if t == "dictionary" {
                                      idl_dicts.set(n, def_j)
                                    } else if t == "callback" {
                                      idl_callbacks.set(n, true)
                                    } else if t == "typedef" {
                                      match obj.get("idlType") {
                                        Some(tj) => idl_typedefs.set(n, tj)
                                        None => ()
                                      }
                                    }
                                  }
                                  Err(_) => ()
                                }
                              }
                          }
                        None => ()
                      }
                      match idl.get("idlExtendedNames") {
                        Some(ext_j) =>
                          match json_object(ext_j) {
                            Err(_) => ()
                            Ok(ext) =>
                              for k, items_j in ext {
                                match json_array(items_j) {
                                  Err(_) => ()
                                  Ok(items) =>
                                    for item in items {
                                      match json_object(item) {
                                        Ok(obj) =>
                                          if opt_string(obj, "type") == "dictionary" {
                                            match obj.get("members") {
                                              Some(mj) =>
                                                match json_array(mj) {
                                                  Ok(ms) => {
                                                    let acc = idl_partial_dict_members
                                                      .get(k)
                                                      .unwrap_or([])
                                                    for m in ms {
                                                      acc.push(m)
                                                    }
                                                    idl_partial_dict_members.set(
                                                      k, acc,
                                                    )
                                                  }
                                                  Err(_) => ()
                                                }
                                              None => ()
                                            }
                                          }
                                        Err(_) => ()
                                      }
                                    }
                                }
                              }
                          }
                        None => ()
                      }
                    }
                  }
                None => ()
              }
          }
      }
  }
}

///|
priv struct PendingPartial {
  target : String
  members : Array[Json]
}

///|
priv struct PendingInclude {
  target : String
  mix : String
}

///|
fn load_idl_file_collect_dom(
  path : String,
  world : IrWorld,
  mixins : Map[String, IrIface],
  partials : Array[PendingPartial],
  includes : Array[PendingInclude],
) -> Unit {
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
                    Err(_) => ()
                    Ok(idl) => {
                      match idl.get("idlNames") {
                        Some(names_j) =>
                          match json_object(names_j) {
                            Err(_) => ()
                            Ok(names) =>
                              for n, iface_j in names {
                                match parse_iface_dom(n, iface_j, docs_url) {
                                  Some(i) =>
                                    if i.kind is Mixin {
                                      mixins.set(n, i)
                                    } else {
                                      world.ifaces.set(n, i)
                                    }
                                  None => ()
                                }
                              }
                          }
                        None => ()
                      }
                      match idl.get("idlExtendedNames") {
                        Some(ext_j) =>
                          match json_object(ext_j) {
                            Err(_) => ()
                            Ok(ext) =>
                              for k, items_j in ext {
                                match json_array(items_j) {
                                  Err(_) => ()
                                  Ok(items) =>
                                    for item in items {
                                      match json_object(item) {
                                        Err(_) => ()
                                        Ok(obj) => {
                                          let t = opt_string(obj, "type")
                                          if t == "includes" {
                                            includes.push({
                                              target: opt_string(obj, "target"),
                                              mix: opt_string(obj, "includes"),
                                            })
                                          } else if t == "interface mixin" {
                                            match parse_iface_dom(k, item, docs_url) {
                                              Some(mx) => mixins.set(k, mx)
                                              None => ()
                                            }
                                            match obj.get("members") {
                                              Some(mj) =>
                                                match json_array(mj) {
                                                  Ok(ms) =>
                                                    if opt_bool(obj, "partial") {
                                                      partials.push({
                                                        target: k,
                                                        members: ms,
                                                      })
                                                    }
                                                  Err(_) => ()
                                                }
                                              None => ()
                                            }
                                          } else if t == "interface" ||
                                            t == "namespace" {
                                            match obj.get("members") {
                                              Some(mj) =>
                                                match json_array(mj) {
                                                  Ok(ms) =>
                                                    partials.push({
                                                      target: k,
                                                      members: ms,
                                                    })
                                                  Err(_) => ()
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
                        None => ()
                      }
                    }
                  }
                None => ()
              }
            }
          }
      }
  }
}

///|
fn finalize_partials_and_includes_dom(
  world : IrWorld,
  mixins : Map[String, IrIface],
  partials : Array[PendingPartial],
  includes : Array[PendingInclude],
) -> Unit {
  let pkg_map = iface_pkg_map()
  for p in partials {
    match mixins.get(p.target) {
      Some(mx) => {
        let extra : Array[IrMember] = []
        parse_members_array_dom(p.members, p.target, "", pkg_map, extra)
        append_unique_members(mx.members, extra)
        mixins.set(p.target, mx)
      }
      None =>
        match world.ifaces.get(p.target) {
          Some(tgt) if pkg_rank(tgt.pkg) > 0 => {
            let extra : Array[IrMember] = []
            parse_members_array_dom(p.members, p.target, tgt.pkg, pkg_map, extra)
            append_unique_members(tgt.members, extra)
            world.ifaces.set(p.target, tgt)
          }
          _ => ()
        }
    }
  }
  for _round in 0..<2 {
    for inc in includes {
      if mixins.get(inc.target) is Some(_) {
        copy_mixin_members_dom(world, mixins, inc.target, inc.mix)
      }
    }
  }
  for inc in includes {
    if mixins.get(inc.target) is None {
      copy_mixin_members_dom(world, mixins, inc.target, inc.mix)
    }
  }
}

///|
pub fn load_idl_file(path : String, world : IrWorld) -> IrWorld {
  collect_idl_defs_from_file(path)
  let w1 = load_idl_file_only(path, world)
  collect_idl_defs_dom_from_file(path)
  let mixins : Map[String, IrIface] = Map([])
  let partials : Array[PendingPartial] = []
  let includes : Array[PendingInclude] = []
  load_idl_file_collect_dom(path, w1, mixins, partials, includes)
  finalize_partials_and_includes_dom(w1, mixins, partials, includes)
  promote_inherited_members(w1)
  w1
}

///|
pub fn build_ir_world_for_targets(targets : Array[String]) -> IrWorld {
  idl_enums.clear()
  idl_typedefs.clear()
  idl_callbacks.clear()
  idl_dicts.clear()
  idl_partial_dict_members.clear()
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
    if pkg_rank(p) == 0 {
      w2 = load_ecma_ir(w2, p)
    }
  }
  let mut needs_dom = targets.is_empty()
  for t in targets {
    if pkg_rank(t) > 0 {
      needs_dom = true
    }
  }
  if !needs_dom {
    return w2
  }
  idl_enums.clear()
  idl_typedefs.clear()
  idl_callbacks.clear()
  idl_dicts.clear()
  idl_partial_dict_members.clear()
  let dom_specs = all_browser_idl_specs()
  for s in dom_specs {
    let path = spec_json_path(s)
    if path != "" {
      collect_idl_defs_dom_from_file(path)
    }
  }
  let mixins : Map[String, IrIface] = Map([])
  let partials : Array[PendingPartial] = []
  let includes : Array[PendingInclude] = []
  for s in dom_specs {
    let path = spec_json_path(s)
    if path != "" {
      load_idl_file_collect_dom(path, w2, mixins, partials, includes)
    }
  }
  finalize_partials_and_includes_dom(w2, mixins, partials, includes)
  promote_inherited_members(w2)
  w2
}

///|
pub fn build_ir_world() -> IrWorld {
  build_ir_world_for_targets([])
}
///|
/// Emit `generated/<Pkg>/*.generated.mbt`, `moon.pkg`, and package symlinks.

///|
fn ffi_sym(pkg : String, iface : String, suffix : String) -> String {
  "\{pkg.to_lower()}_\{iface.to_lower()}_\{suffix}"
}

///|
fn iface_mbt(iface : IrIface) -> String {
  mbt_type_name(iface.name)
}

///|
fn strip_qmark(s : String) -> String {
  if s.has_suffix("?") {
    s[:s.length() - 1].to_owned()
  } else {
    s
  }
}

///|
fn mbt_type_for_param(ty : IrType) -> String {
  if ty.mbt.has_suffix("?") {
    strip_qmark(ty.mbt)
  } else {
    ty.mbt
  }
}

///|
fn mbt_return_type(ty : IrType) -> String {
  if ty.mbt == "Unit" {
    "Unit"
  } else if ty.mbt.has_suffix("?") {
    ty.mbt
  } else if ty.nullable {
    ty.mbt + "?"
  } else {
    ty.mbt
  }
}

///|
fn js_args_list(ps : Array[IrParam]) -> String {
  if ps.is_empty() {
    ""
  } else {
    ps.map(fn(p) { p.name }).join(", ")
  }
}

///|
fn js_call_args_list(ps : Array[IrParam]) -> String {
  if ps.is_empty() {
    ""
  } else {
    ps
    .map(fn(p) { if p.variadic { "...\{p.name}" } else { p.name } })
    .join(", ")
  }
}

///|
fn is_enum_mbt(mbt : String) -> IdlEnumDef? {
  let core = strip_qmark(mbt)
  let bare = match core.rev_find(".") {
    Some(i) => core[i + 1:].to_owned()
    None => core
  }
  enum_def_by_name(bare)
}

///|
fn wrapper_trait_method(mbt : String) -> String? {
  match strip_qmark(mbt) {
    "HeadersInit" | "@Fetch.HeadersInit" => Some("to_headers_init")
    "BodyInit" | "@Fetch.BodyInit" => Some("to_body_init")
    "BlobPart" | "@Blob.BlobPart" => Some("to_blob_part")
    "URLPatternInput" => Some("to_url_pattern_input")
    "DomNodeArg" | "@Dom.DomNodeArg" => Some("to_dom_node")
    "AlgorithmIdentifier" => Some("to_algorithm_identifier")
    "StreamChunk" | "@NodeStream.StreamChunk" => Some("to_stream_chunk")
    "StreamListener" | "@NodeStream.StreamListener" =>
      Some("to_stream_listener")
    "IDBKey" | "@IndexedDB.IDBKey" => Some("to_idb_key")
    "IDBQuery" | "@IndexedDB.IDBQuery" => Some("to_idb_query")
    _ => None
  }
}

///|
fn witness_raw_type(mbt : String, cur_pkg : String) -> String? {
  match strip_qmark(mbt) {
    "RequestInfo" | "@Fetch.RequestInfo" =>
      Some(
        if cur_pkg == "Fetch" {
          "RawRequestInfo"
        } else {
          "@Fetch.RawRequestInfo"
        },
      )
    "HeadersInit" | "@Fetch.HeadersInit" =>
      Some(
        if cur_pkg == "Fetch" {
          "RawHeadersInit"
        } else {
          "@Fetch.RawHeadersInit"
        },
      )
    "BodyInit" | "@Fetch.BodyInit" =>
      Some(
        if cur_pkg == "Fetch" {
          "RawBodyInit"
        } else {
          "@Fetch.RawBodyInit"
        },
      )
    "BlobPart" | "@Blob.BlobPart" =>
      Some(if cur_pkg == "Blob" { "RawBlobPart" } else { "@Blob.RawBlobPart" })
    "AlgorithmIdentifier" | "@Crypto.AlgorithmIdentifier" =>
      Some(
        if cur_pkg == "Crypto" {
          "RawAlgorithmIdentifier"
        } else {
          "@Crypto.RawAlgorithmIdentifier"
        },
      )
    "BufferSource" | "@ArrayBuffer.BufferSource" =>
      Some(
        if cur_pkg == "ArrayBuffer" {
          "RawBufferSource"
        } else {
          "@ArrayBuffer.RawBufferSource"
        },
      )
    "URLPatternInput" | "@Url.URLPatternInput" =>
      Some(
        if cur_pkg == "Url" {
          "RawURLPatternInput"
        } else {
          "@Url.RawURLPatternInput"
        },
      )
    "DomNodeArg" | "@Dom.DomNodeArg" =>
      Some(if cur_pkg == "Dom" { "RawDomNode" } else { "@Dom.RawDomNode" })
    "StreamChunk" | "@NodeStream.StreamChunk" =>
      Some(
        if cur_pkg == "NodeStream" {
          "RawStreamChunk"
        } else {
          "@NodeStream.RawStreamChunk"
        },
      )
    "StreamListener" | "@NodeStream.StreamListener" =>
      Some(
        if cur_pkg == "NodeStream" {
          "RawStreamListener"
        } else {
          "@NodeStream.RawStreamListener"
        },
      )
    "IDBKey" | "@IndexedDB.IDBKey" =>
      Some(
        if cur_pkg == "IndexedDB" {
          "RawIDBKey"
        } else {
          "@IndexedDB.RawIDBKey"
        },
      )
    "IDBQuery" | "@IndexedDB.IDBQuery" =>
      Some(
        if cur_pkg == "IndexedDB" {
          "RawIDBQuery"
        } else {
          "@IndexedDB.RawIDBQuery"
        },
      )
    _ => None
  }
}

///|
fn trait_param_info(
  mbt : String,
  cur_pkg : String,
) -> (String, String, String)? {
  match strip_qmark(mbt) {
    "RequestInfo" | "@Fetch.RequestInfo" =>
      Some(
        (
          "R",
          if cur_pkg == "Fetch" {
            "ToRequestInfo"
          } else {
            "@Fetch.ToRequestInfo"
          },
          "to_request_info()",
        ),
      )
    "AlgorithmIdentifier" =>
      if cur_pkg == "Crypto" {
        Some(("A", "ToAlgorithmIdentifier", "to_algorithm_identifier()"))
      } else {
        None
      }
    "BufferSource" =>
      if cur_pkg == "ArrayBuffer" {
        Some(("B", "ToBufferSource", "to_buffer_source()"))
      } else {
        None
      }
    "URLPatternInput" =>
      if cur_pkg == "Url" {
        Some(("U", "ToURLPatternInput", "to_url_pattern_input()"))
      } else {
        None
      }
    "StreamChunk" =>
      if cur_pkg == "NodeStream" {
        Some(("C", "ToStreamChunk", "to_stream_chunk()"))
      } else {
        None
      }
    "IDBKey" =>
      if cur_pkg == "IndexedDB" {
        Some(("K", "ToIDBKey", "to_idb_key()"))
      } else {
        None
      }
    "IDBQuery" =>
      if cur_pkg == "IndexedDB" {
        Some(("Q", "ToIDBQuery", "to_idb_query()"))
      } else {
        None
      }
    _ => None
  }
}

///|
fn collect_fn_generics(
  ps : Array[IrParam],
  cur_pkg : String,
) -> (String, Map[String, String]) {
  let bounds : Array[String] = []
  let param_tvar : Map[String, String] = Map([])
  let used_tvar : Map[String, Bool] = Map([])
  for p in ps {
    if p.optional {
      continue
    }
    let ty = mbt_type_for_param(p.ty)
    match trait_param_info(ty, cur_pkg) {
      Some((base_tv, tr_name, _)) => {
        let mut tv = base_tv
        if used_tvar.get(tv) is Some(_) {
          let mut k = 2
          while used_tvar.get("\{base_tv}\{k}") is Some(_) {
            k += 1
          }
          tv = "\{base_tv}\{k}"
        }
        used_tvar.set(tv, true)
        bounds.push("\{tv} : \{tr_name}")
        param_tvar.set(p.name, tv)
      }
      None => ()
    }
  }
  let gen = if bounds.is_empty() { "" } else { "[\{bounds.join(", ")}]" }
  (gen, param_tvar)
}

///|
fn is_int32_ty(mbt : String) -> Bool {
  match strip_qmark(mbt) {
    "Int" | "Int32" | "UInt" | "UInt32" => true
    _ => false
  }
}

///|
fn seq_inner(mbt : String) -> String {
  let core = strip_qmark(mbt)
  if core.has_prefix("FixedArray[") && core.has_suffix("]") {
    core[11:core.length() - 1].to_owned()
  } else {
    ""
  }
}

///|
fn ffi_decl_args(
  ps : Array[IrParam],
  prefix : String,
  cur_pkg : String,
) -> String {
  let chunks : Array[String] = []
  if prefix != "" {
    chunks.push(prefix)
  }
  for p in ps {
    let ty = mbt_type_for_param(p.ty)
    if p.js_prop != "" || p.optional {
      chunks.push("\{p.name} : @JsRuntime.Any")
    } else if is_enum_mbt(ty) is Some(_) {
      chunks.push("\{p.name} : String")
    } else if witness_raw_type(ty, cur_pkg) is Some(raw_ty) {
      chunks.push("\{p.name} : \{raw_ty}")
    } else if ty.contains("->") {
      chunks.push("\{p.name} : @JsRuntime.Any")
    } else if ty == "Int64" || ty == "UInt" {
      chunks.push("\{p.name} : @JsRuntime.Any")
    } else if is_fixed_array_seq_ty(ty) {
      let inn = seq_inner(ty)
      if is_enum_mbt(inn) is Some(_) {
        if inn.has_suffix("?") {
          chunks.push("\{p.name} : FixedArray[@JsRuntime.Any]")
        } else {
          chunks.push("\{p.name} : FixedArray[String]")
        }
      } else if witness_raw_type(inn, cur_pkg) is Some(raw_inn) {
        chunks.push("\{p.name} : FixedArray[\{raw_inn}]")
      } else {
        chunks.push("\{p.name} : \{ty}")
      }
    } else {
      chunks.push("\{p.name} : \{ty}")
    }
  }
  chunks.join(", ")
}

///|
fn dict_call_args(ps : Array[IrParam], cur_pkg : String) -> String {
  let chunks : Array[String] = []
  for p in ps {
    if p.optional {
      let ty = mbt_type_for_param(p.ty)
      if is_enum_mbt(ty) is Some(_) {
        chunks.push(
          "@JsRuntime.from_option_undef(\{p.name}.map(fn(v) { v.to_string() }))",
        )
      } else if wrapper_trait_method(ty) is Some(m) {
        chunks.push(
          "@JsRuntime.from_option_undef(\{p.name}.map(fn(v) { v.\{m}() }))",
        )
      } else if ty.contains("->") {
        let wrap = if ty.has_prefix("() ->") {
          "@JsRuntime.from_fn0"
        } else {
          "@JsRuntime.from_fn1"
        }
        chunks.push("@JsRuntime.from_option_undef(\{p.name}.map(\{wrap}))")
      } else if is_fixed_array_seq_ty(ty) {
        chunks.push("@JsRuntime.from_option_undef(\{to_ffi_expr(p, cur_pkg)})")
      } else if ty == "Int64" {
        chunks.push(
          "@JsRuntime.from_option_undef(\{p.name}.map(@JsRuntime.i64_to_js))",
        )
      } else if ty == "UInt" {
        chunks.push(
          "@JsRuntime.from_option_undef(\{p.name}.map(@JsRuntime.u32_to_js))",
        )
      } else {
        chunks.push("@JsRuntime.from_option_undef(\{p.name})")
      }
    } else if p.js_prop != "" {
      let ty = mbt_type_for_param(p.ty)
      if ty == "@JsRuntime.Any" {
        chunks.push(p.name)
      } else {
        chunks.push("@JsRuntime.any(\{to_ffi_expr(p, cur_pkg)})")
      }
    } else {
      chunks.push(to_ffi_expr(p, cur_pkg))
    }
  }
  chunks.join(", ")
}

///|
fn is_fixed_array_ty(mbt : String) -> Bool {
  let core = strip_qmark(mbt)
  core.has_prefix("FixedArray[") && core.has_suffix("]")
}

///|
/// `FixedArray[Byte]` represents a mutable `Uint8Array` buffer across FFI and
/// stays `FixedArray[Byte]` in public APIs (unlike `sequence<T>` -> `Array[T]`).
fn is_fixed_array_seq_ty(mbt : String) -> Bool {
  is_fixed_array_ty(mbt) && strip_qmark(mbt) != "FixedArray[Byte]"
}

///|
fn as_pub_ret_ty(mbt : String) -> String {
  let q = mbt.has_suffix("?")
  let core = strip_qmark(mbt)
  if is_fixed_array_seq_ty(core) {
    let inner = seq_inner(core)
    let p = "Array[\{inner}]"
    if q {
      p + "?"
    } else {
      p
    }
  } else {
    mbt
  }
}

///|
fn as_pub_input_ty(mbt : String) -> String {
  let q = mbt.has_suffix("?")
  let core = strip_qmark(mbt)
  if is_fixed_array_seq_ty(core) {
    let inner = seq_inner(core)
    let p = "ArrayView[\{inner}]"
    if q {
      p + "?"
    } else {
      p
    }
  } else {
    mbt
  }
}

///|
fn to_ffi_val(name : String, ty : String, cur_pkg : String) -> String {
  if is_enum_mbt(ty) is Some(_) {
    "\{name}.to_string()"
  } else if trait_param_info(ty, cur_pkg) is Some((_, _, m)) {
    "\{name}.\{m}"
  } else if wrapper_trait_method(ty) is Some(m) {
    "\{name}.\{m}()"
  } else if ty.contains("->") {
    if ty.has_prefix("() ->") {
      "@JsRuntime.from_fn0(\{name})"
    } else {
      "@JsRuntime.from_fn1(\{name})"
    }
  } else if ty == "Int64" {
    "@JsRuntime.i64_to_js(\{name})"
  } else if ty == "UInt" {
    "@JsRuntime.u32_to_js(\{name})"
  } else if is_fixed_array_seq_ty(ty) {
    let inner = seq_inner(ty)
    if is_enum_mbt(inner) is Some(_) {
      if inner.has_suffix("?") {
        "FixedArray::makei(\{name}.length(), fn(i) { @JsRuntime.from_option_undef(\{name}[i].map(fn(v) { v.to_string() })) })"
      } else {
        "FixedArray::makei(\{name}.length(), fn(i) { \{name}[i].to_string() })"
      }
    } else if wrapper_trait_method(inner) is Some(m) {
      "FixedArray::makei(\{name}.length(), fn(i) { \{name}[i].\{m}() })"
    } else {
      "FixedArray::from_array(\{name})"
    }
  } else {
    name
  }
}

///|
fn to_ffi_expr(p : IrParam, cur_pkg : String) -> String {
  let ty = mbt_type_for_param(p.ty)
  if is_fixed_array_seq_ty(ty) && p.optional {
    let inner = seq_inner(ty)
    if is_enum_mbt(inner) is Some(_) {
      if inner.has_suffix("?") {
        "(match \{p.name} { None => None; Some(a) => Some(FixedArray::makei(a.length(), fn(i) { @JsRuntime.from_option_undef(a[i].map(fn(v) { v.to_string() })) })) })"
      } else {
        "(match \{p.name} { None => None; Some(a) => Some(FixedArray::makei(a.length(), fn(i) { a[i].to_string() })) })"
      }
    } else if wrapper_trait_method(inner) is Some(m) {
      "(match \{p.name} { None => None; Some(a) => Some(FixedArray::makei(a.length(), fn(i) { a[i].\{m}() })) })"
    } else {
      "(match \{p.name} { None => None; Some(a) => Some(FixedArray::from_array(a)) })"
    }
  } else {
    to_ffi_val(p.name, ty, cur_pkg)
  }
}

///|
fn from_ffi_expr(expr : String, ty : String) -> String {
  if ty.has_suffix("?") {
    let core = strip_qmark(ty)
    if is_int32_ty(core) {
      let conv = if core == "UInt" || core == "UInt32" {
        "@JsRuntime.to_u32"
      } else {
        "@JsRuntime.to_int32"
      }
      "(match (@JsRuntime.identity_option(\{expr}) : @JsRuntime.Any?) { None => None; Some(v) => Some(\{conv}(v)) })"
    } else if core == "Int64" {
      "(match (@JsRuntime.identity_option(\{expr}) : @JsRuntime.Any?) { None => None; Some(v) => Some(@JsRuntime.num_to_i64_trunc(v)) })"
    } else if is_enum_mbt(core) is Some(_) {
      "(match (@JsRuntime.identity_option(\{expr}) : String?) { None => None; Some(s) => \{core}::from_string(s) })"
    } else if is_fixed_array_seq_ty(core) {
      let inn = seq_inner(core)
      if is_int32_ty(inn) {
        let conv = if inn == "UInt" || inn == "UInt32" {
          "@JsRuntime.to_u32"
        } else {
          "@JsRuntime.to_int32"
        }
        "(match (@JsRuntime.identity_option(\{expr}) : FixedArray[@JsRuntime.Any]?) { None => None; Some(fa) => Some(Array::from_fixed_array(fa).map(\{conv})) })"
      } else if inn == "Int64" {
        "(match (@JsRuntime.identity_option(\{expr}) : FixedArray[@JsRuntime.Any]?) { None => None; Some(fa) => Some(Array::from_fixed_array(fa).map(@JsRuntime.num_to_i64_trunc)) })"
      } else if is_enum_mbt(inn) is Some(_) {
        if inn.has_suffix("?") {
          let e_base = strip_qmark(inn)
          "(match (@JsRuntime.identity_option(\{expr}) : FixedArray[@JsRuntime.Any]?) { None => None; Some(fa) => Some(Array::from_fixed_array(fa).map(fn(v) { match (@JsRuntime.identity_option(v) : String?) { None => None; Some(s) => \{e_base}::from_string(s) } })) })"
        } else {
          "(match (@JsRuntime.identity_option(\{expr}) : FixedArray[String]?) { None => None; Some(fa) => Some(Array::from_fixed_array(fa).filter_map(\{inn}::from_string)) })"
        }
      } else {
        "(match (@JsRuntime.identity_option(\{expr}) : \{core}?) { None => None; Some(fa) => Some(Array::from_fixed_array(fa)) })"
      }
    } else {
      "@JsRuntime.identity_option(\{expr})"
    }
  } else if is_int32_ty(ty) {
    let conv = if ty == "UInt" || ty == "UInt32" {
      "@JsRuntime.to_u32"
    } else {
      "@JsRuntime.to_int32"
    }
    "\{conv}(\{expr})"
  } else if ty == "Int64" {
    "@JsRuntime.num_to_i64_trunc(\{expr})"
  } else if is_enum_mbt(ty) is Some(_) {
    "(match \{ty}::from_string(\{expr}) { Some(v) => v; None => abort(\"unexpected \{ty}\") })"
  } else if is_fixed_array_seq_ty(ty) {
    let inn = seq_inner(ty)
    if is_int32_ty(inn) {
      let conv = if inn == "UInt" || inn == "UInt32" {
        "@JsRuntime.to_u32"
      } else {
        "@JsRuntime.to_int32"
      }
      "Array::from_fixed_array(\{expr}).map(\{conv})"
    } else if inn == "Int64" {
      "Array::from_fixed_array(\{expr}).map(@JsRuntime.num_to_i64_trunc)"
    } else if is_enum_mbt(inn) is Some(_) {
      if inn.has_suffix("?") {
        let e_base = strip_qmark(inn)
        "Array::from_fixed_array(\{expr}).map(fn(v) { match (@JsRuntime.identity_option(v) : String?) { None => None; Some(s) => \{e_base}::from_string(s) } })"
      } else {
        "Array::from_fixed_array(\{expr}).filter_map(\{inn}::from_string)"
      }
    } else {
      "Array::from_fixed_array(\{expr})"
    }
  } else {
    expr
  }
}

///|
fn ffi_scalar_ret_ty(mbt : String) -> String {
  if mbt.has_suffix("?") {
    "@JsRuntime.Any"
  } else if is_int32_ty(mbt) || mbt == "Int64" {
    "@JsRuntime.Any"
  } else if is_enum_mbt(mbt) is Some(_) {
    "String"
  } else if is_fixed_array_seq_ty(mbt) {
    let inn = seq_inner(mbt)
    if is_int32_ty(inn) || inn == "Int64" {
      "FixedArray[@JsRuntime.Any]"
    } else if is_enum_mbt(inn) is Some(_) {
      if inn.has_suffix("?") {
        "FixedArray[@JsRuntime.Any]"
      } else {
        "FixedArray[String]"
      }
    } else {
      mbt
    }
  } else {
    mbt
  }
}

///|
fn ffi_ret_ty(mbt : String) -> String {
  match promise_inner(mbt) {
    Some(inn) => "@JsRuntime.Promise[\{ffi_scalar_ret_ty(inn)}]"
    None => ffi_scalar_ret_ty(mbt)
  }
}

///|
fn array_instance_js(
  recv : String,
  mem_name : String,
  ps : Array[IrParam],
) -> String {
  if ps.length() == 1 {
    "\{recv}.\{mem_name}()"
  } else if ps.length() == 2 && ps[1].optional {
    "(\{ps[1].name} == null ? \{recv}.\{mem_name}() : \{recv}.\{mem_name}(\{ps[1].name}))"
  } else if ps.length() == 2 {
    "\{recv}.\{mem_name}(\{ps[1].name})"
  } else {
    let last = ps[ps.length() - 1]
    let head : Array[String] = []
    let mut i = 1
    while i < ps.length() - 1 {
      head.push(ps[i].name)
      i += 1
    }
    let head_s = head.join(", ")
    if last.optional {
      "(\{last.name} == null ? \{recv}.\{mem_name}(\{head_s}) : \{recv}.\{mem_name}(\{head_s}, \{last.name}))"
    } else {
      "\{recv}.\{mem_name}(\{head_s}, \{last.name})"
    }
  }
}

///|
fn is_typed_array(name : String) -> Bool {
  match name {
    "Int8Array"
    | "Uint8ClampedArray"
    | "Int16Array"
    | "Uint16Array"
    | "Int32Array"
    | "Uint32Array"
    | "Float32Array"
    | "Float64Array"
    | "BigInt64Array"
    | "BigUint64Array" => true
    _ => false
  }
}

///|
/// D10/S1: the first IDL constructor is `T::new`; later overloads are
/// `from_<distinguishing param>` (typed-array views: `from_buffer`;
/// `URLPattern(input?, options?)`: `from_init`).
fn ctor_pub_name(iface : IrIface, suffix : String) -> String {
  if suffix == "" {
    "new"
  } else if is_typed_array(iface.name) {
    "from_buffer"
  } else if iface.name == "URLPattern" {
    "from_init"
  } else {
    let cfg = read_config(iface.pkg)
    match cfg.overload.get("new" + suffix) {
      Some(n) => n
      None =>
        if suffix.has_prefix("_with_") {
          "from_" + suffix[6:].to_owned()
        } else {
          "from" + suffix
        }
    }
  }
}

///|
fn renamed_snake(pkg : String, js_name : String) -> String {
  let cfg = read_config(pkg)
  let snake = to_snake_case(js_name)
  match cfg.rename.get(js_name) {
    Some(n) => n
    None =>
      match cfg.rename.get(snake) {
        Some(n) => n
        None => snake
      }
  }
}

///|
fn method_pub_name(iface : IrIface, mem : IrMember, suffix : String) -> String {
  let snake = if mem.kind is StaticMethod &&
    instance_names(iface).get(renamed_snake(iface.pkg, mem.name)) is Some(_) {
    "from_" + renamed_snake(iface.pkg, mem.name)
  } else {
    renamed_snake(iface.pkg, mem.name)
  }
  if suffix == "" {
    return snake
  }
  let cfg = read_config(iface.pkg)
  match cfg.overload.get(snake) {
    Some(n) => n
    None =>
      match cfg.overload.get(mem.name) {
        Some(n) => n
        None => snake + suffix
      }
  }
}

///|
fn dict_params(ps : Array[IrParam]) -> Array[IrParam] {
  let out : Array[IrParam] = []
  for p in ps {
    if p.js_prop != "" {
      out.push(p)
    }
  }
  out
}

///|
fn dict_var(group : Int32) -> String {
  if group <= 1 {
    "_i"
  } else {
    "_i\{group}"
  }
}

///|
fn has_optional_param(ps : Array[IrParam]) -> Bool {
  for p in ps {
    if p.optional {
      return true
    }
  }
  false
}

///|
fn js_ctor_head(js_name : String) -> String {
  match js_name {
    "Symbol" | "BigInt" => js_name
    _ =>
      if js_name.has_prefix("require(") || js_name.has_prefix("__m.") {
        "new (\{js_name})"
      } else {
        "new \{js_name}"
      }
  }
}

///|
fn dict_group_has_required(dict : Array[IrParam], group : Int32) -> Bool {
  for p in dict {
    if p.dict_group == group && !p.optional {
      return true
    }
  }
  false
}

///|
fn js_call_args_entries(ps : Array[IrParam]) -> Array[(String, Bool)] {
  let dict = dict_params(ps)
  let out : Array[(String, Bool)] = []
  let mut last_group = 0
  for p in ps {
    if p.js_prop == "" {
      let expr = if p.variadic { "...\{p.name}" } else { p.name }
      out.push((expr, p.optional && !p.variadic))
      last_group = 0
    } else if p.dict_group != last_group {
      out.push(
        (dict_var(p.dict_group), !dict_group_has_required(dict, p.dict_group)),
      )
      last_group = p.dict_group
    }
  }
  out
}

///|
fn js_entries_call(
  call_head : String,
  entries : Array[(String, Bool)],
  count : Int32,
) -> String {
  let args : Array[String] = []
  for i = 0; i < count; i = i + 1 {
    args.push(entries[i].0)
  }
  let s = args.join(", ")
  if s == "" {
    "\{call_head}()"
  } else {
    "\{call_head}(\{s})"
  }
}

///|
fn js_omit_trailing_undef_entries(
  call_head : String,
  entries : Array[(String, Bool)],
) -> String {
  let n = entries.length()
  let mut trailing_opt = 0
  let mut i = n - 1
  while i >= 0 && entries[i].1 {
    trailing_opt += 1
    i -= 1
  }
  if trailing_opt == 0 || trailing_opt > 2 {
    return js_entries_call(call_head, entries, n)
  }
  if trailing_opt == 1 {
    let last = entries[n - 1].0
    let c0 = js_entries_call(call_head, entries, n - 1)
    let c1 = js_entries_call(call_head, entries, n)
    "(\{last} === undefined ? \{c0} : \{c1})"
  } else {
    let p_last = entries[n - 1].0
    let p_prev = entries[n - 2].0
    let c0 = js_entries_call(call_head, entries, n - 2)
    let c1 = js_entries_call(call_head, entries, n - 1)
    let c2 = js_entries_call(call_head, entries, n)
    "(\{p_last} === undefined ? (\{p_prev} === undefined ? \{c0} : \{c1}) : \{c2})"
  }
}

///|
fn js_omit_trailing_undef(call_head : String, ps : Array[IrParam]) -> String {
  js_omit_trailing_undef_entries(call_head, js_call_args_entries(ps))
}

///|
fn emit_js_dict_return(
  buf : StringBuilder,
  ps : Array[IrParam],
  invoke_call : String,
) -> Unit {
  let dict = dict_params(ps)
  buf.write_string(" {\n")
  let mut last_group = 0
  for p in dict {
    let v = dict_var(p.dict_group)
    if p.dict_group != last_group {
      if dict_group_has_required(dict, p.dict_group) {
        buf.write_string("  #|   const \{v} = {};\n")
      } else {
        buf.write_string("  #|   let \{v};\n")
      }
      last_group = p.dict_group
    }
    if p.optional {
      if dict_group_has_required(dict, p.dict_group) {
        buf.write_string(
          "  #|   if (\{p.name} !== undefined) \{v}.\{p.js_prop} = \{p.name};\n",
        )
      } else {
        buf.write_string(
          "  #|   if (\{p.name} !== undefined) (\{v} || (\{v} = {})).\{p.js_prop} = \{p.name};\n",
        )
      }
    } else {
      buf.write_string("  #|   \{v}.\{p.js_prop} = \{p.name};\n")
    }
  }
  buf.write_string("  #|   return \{invoke_call};\n")
  buf.write_string("  #| }\n\n")
}

///|
fn moon_args_list(
  ps : Array[IrParam],
  prefix : String,
  param_tvar : Map[String, String],
) -> String {
  let chunks : Array[String] = []
  if prefix != "" {
    chunks.push(prefix)
  }
  for p in ps {
    let suffix = if p.optional {
      "?"
    } else if p.js_prop != "" {
      "~"
    } else {
      ""
    }
    let ty_s = match param_tvar.get(p.name) {
      Some(tv) => tv
      None => as_pub_input_ty(mbt_type_for_param(p.ty))
    }
    chunks.push("\{p.name}\{suffix} : \{ty_s}")
  }
  chunks.join(", ")
}

///|
fn ffi_args_list(
  ps : Array[IrParam],
  prefix : String,
  cur_pkg : String,
) -> String {
  let chunks : Array[String] = []
  if prefix != "" {
    chunks.push(prefix)
  }
  for p in ps {
    chunks.push(to_ffi_expr(p, cur_pkg))
  }
  chunks.join(", ")
}

///|
/// The word naming a parameter's type in an overload suffix
/// (`@Blob.Blob` -> `blob`, `String` -> `string`); `""` for `Any`/generics.
fn type_word(p : IrParam) -> String {
  let t = strip_qmark(mbt_type_for_param(p.ty))
  if t.contains("[") || t == "@JsRuntime.Any" {
    return ""
  }
  let last = match t.rev_find(".") {
    Some(i) => t[i + 1:].to_owned()
    None => t
  }
  to_snake_case(last)
}

///|
fn params_differ_at(a : Array[IrParam], b : Array[IrParam]) -> Int32 {
  let mut i = 0
  while i < a.length() && i < b.length() {
    if a[i].name != b[i].name ||
      a[i].ty.mbt != b[i].ty.mbt ||
      a[i].js_prop != b[i].js_prop {
      return i
    }
    i += 1
  }
  i
}

///|
/// D10/S3 overload naming. The first overload of `base` keeps the bare name
/// (`""`); a later one is suffixed by its first distinguishing parameter:
/// an options dictionary -> `_with_options`, otherwise its type word
/// (`FormData.append(name, Blob)` -> `_blob`) or its name. Never numeric.
fn next_name_suffix(
  seen : Map[String, Array[IrParam]],
  used : Map[String, Bool],
  base : String,
  ps : Array[IrParam],
) -> String {
  match seen.get(base) {
    None => {
      if used.get(base) is None {
        seen.set(base, ps)
        used.set(base, true)
        return ""
      }
      let mut s = "_op"
      if ps.length() > 0 {
        s = "_with_" + ps[0].name
      }
      let mut k = 0
      while used.get(base + s) is Some(_) && k < ps.length() {
        s = s + "_" + ps[k].name
        k += 1
      }
      while used.get(base + s) is Some(_) {
        s = s + "_alt"
      }
      seen.set(base, ps)
      used.set(base + s, true)
      s
    }
    Some(first) => {
      let i = params_differ_at(first, ps)
      let mut suffix = if i >= ps.length() {
        "_simple"
      } else if ps[i].js_prop != "" {
        "_with_options"
      } else {
        let w = type_word(ps[i])
        if w != "" {
          "_" + w
        } else {
          "_with_" + ps[i].name
        }
      }
      let mut j = i
      while used.get(base + suffix) is Some(_) && j < ps.length() {
        suffix = suffix + "_" + ps[j].name
        j += 1
      }
      if used.get(base + suffix) is Some(_) {
        for p in ps {
          if used.get(base + suffix) is None {
            break
          }
          suffix = suffix + "_" + p.name
        }
      }
      while used.get(base + suffix) is Some(_) {
        suffix = suffix + "_ext"
      }
      used.set(base + suffix, true)
      suffix
    }
  }
}

///|
/// Instance-side names of an interface (methods, attributes). A static
/// operation with the same name becomes `from_<name>` (S3:
/// `Response.json(data)` -> `Response::from_json` beside `response.json()`).
fn instance_names(iface : IrIface) -> Map[String, Bool] {
  let out : Map[String, Bool] = Map([])
  for mem in iface.members {
    match mem.kind {
      Method | Getter | IndexedGetter =>
        if mem.name != "" {
          out.set(renamed_snake(iface.pkg, mem.name), true)
        }
      _ => ()
    }
  }
  out
}

///|
fn static_base(
  iface : IrIface,
  mem : IrMember,
  inst : Map[String, Bool],
) -> String {
  let snake = renamed_snake(iface.pkg, mem.name)
  if mem.kind is StaticMethod && inst.get(snake) is Some(_) {
    "from_" + snake
  } else {
    snake
  }
}

///|
fn promise_inner(mbt : String) -> String? {
  let prefix = "@JsRuntime.Promise["
  if mbt.has_prefix(prefix) && mbt.has_suffix("]") {
    Some(mbt[prefix.length():mbt.length() - 1].to_owned())
  } else {
    None
  }
}

///|
fn member_raises(iface : IrIface, mem : IrMember) -> Bool {
  ignore(iface)
  match mem.kind {
    Method | StaticMethod => true
    Constructor
    | Getter
    | Setter
    | Attribute
    | Constant
    | Iterable
    | IndexedGetter => false
  }
}

///|
fn ctor_raises(_iface : IrIface) -> Bool {
  true
}

///|
fn emit_sync_raise_stmt(
  buf : StringBuilder,
  expr : String,
  ffi_core : String,
) -> Unit {
  if ffi_core == "Unit" {
    buf.write_string(
      "  ignore(@JsRuntime.try_sync(fn() {\n    \{expr}\n    @JsRuntime.undefined()\n  }))\n",
    )
  } else {
    buf.write_string("  \{from_ffi_expr(try_sync_wrap(expr), ffi_core)}\n")
  }
}

///|
fn raise_jserror_s(async_wait : Bool, raises : Bool) -> String {
  if async_wait || raises {
    " raise @JsRuntime.JsError"
  } else {
    ""
  }
}

///|
fn try_sync_wrap(expr : String) -> String {
  "@JsRuntime.from_any(@JsRuntime.try_sync(fn() { @JsRuntime.as_any(\{expr}) }))"
}

///|
fn js_as_bytes(expr : String) -> String {
  "((x) => (x == null ? x : x instanceof Uint8Array ? x : ArrayBuffer.isView(x) ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength) : new Uint8Array(x)))(\{expr})"
}

///|
fn js_coerce(expr : String, ret : String) -> String {
  let inner = promise_inner(ret)
  let raw_inner = match inner {
    Some(t) => t
    None => ret
  }
  let q = raw_inner.has_suffix("?")
  let core = strip_qmark(raw_inner)
  match inner {
    Some(_) =>
      if core == "Bytes" || core == "FixedArray[Byte]" {
        "\{expr}.then((x) => (x == null ? x : x instanceof Uint8Array ? x : ArrayBuffer.isView(x) ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength) : new Uint8Array(x)))"
      } else if is_int32_ty(core) {
        if q {
          "\{expr}.then((x) => (x == null ? undefined : (x | 0)))"
        } else {
          "\{expr}.then((x) => (x | 0))"
        }
      } else if is_fixed_array_seq_ty(core) && is_int32_ty(seq_inner(core)) {
        if q {
          "\{expr}.then((x) => (x == null ? undefined : x.map((v) => v | 0)))"
        } else {
          "\{expr}.then((x) => (x == null ? [] : x.map((v) => v | 0)))"
        }
      } else {
        expr
      }
    None =>
      if is_int32_ty(core) {
        if q {
          "((x) => (x == null ? undefined : (x | 0)))(\{expr})"
        } else {
          "((\{expr}) | 0)"
        }
      } else if is_fixed_array_seq_ty(core) && is_int32_ty(seq_inner(core)) {
        if q {
          "((x) => (x == null ? undefined : x.map((v) => v | 0)))(\{expr})"
        } else {
          "((x) => (x == null ? [] : x.map((v) => v | 0)))(\{expr})"
        }
      } else if core == "Bytes" || core == "FixedArray[Byte]" {
        js_as_bytes(expr)
      } else {
        expr
      }
  }
}

///|
fn emit_namespace_fn(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  suffix : String,
  name_prefix : String,
) -> Unit {
  let fname = name_prefix + method_pub_name(iface, mem, suffix)
  let ps = mem.params
  let (generics, param_tvar) = collect_fn_generics(ps, iface.pkg)
  let args = moon_args_list(ps, "", param_tvar)
  let ret = mbt_return_type(mem.ret)
  if iface.name == "JSON" && mem.name == "parse" && mem.params.length() >= 1 {
    let pn = mem.params[0].name
    buf.write_string(
      "\{method_doc(iface, mem)}pub fn \{fname}(\{args}) -> \{ret} raise @JsRuntime.JsError {\n",
    )
    buf.write_string("  @JsRuntime.json_parse(\{pn})\n}\n\n")
    return
  }
  if iface.name == "JSON" && mem.name == "stringify" && mem.params.length() >= 1 {
    let pn = mem.params[0].name
    buf.write_string(
      "\{method_doc(iface, mem)}pub fn \{fname}(\{args}) -> \{ret} raise @JsRuntime.JsError {\n",
    )
    buf.write_string("  @JsRuntime.json_stringify(\{pn})\n}\n\n")
    return
  }
  let dict = dict_params(ps)
  let js_ns = js_host_name(iface)
  let js_mod = read_config(iface.pkg).js_module
  let use_mod = js_mod != ""
  let is_cp_promisify = iface.pkg == "NodeChildProcess" &&
    (mem.name == "exec" || mem.name == "execFile")
  let ns_sym_iface = if iface.name == "navigator" {
    "ns_" + iface.name
  } else {
    iface.name
  }
  let sym = ffi_sym(iface.pkg, ns_sym_iface, fname)
  let decl_prefix = if is_cp_promisify {
    "__m : @JsRuntime.Any, __u : @JsRuntime.Any"
  } else if use_mod {
    "__m : @JsRuntime.Any"
  } else {
    ""
  }
  let decl = ffi_decl_args(ps, decl_prefix, iface.pkg)
  buf.write_string(
    "///|\nextern \"js\" fn \{sym}(\{decl}) -> \{ffi_ret_ty(ret)} =\n",
  )
  let js_params = if is_cp_promisify {
    if ps.is_empty() {
      "(__m, __u)"
    } else {
      "(__m, __u, \{js_args_list(ps)})"
    }
  } else if use_mod {
    if ps.is_empty() {
      "(__m)"
    } else {
      "(__m, \{js_args_list(ps)})"
    }
  } else if ps.is_empty() {
    "()"
  } else {
    "(\{js_args_list(ps)})"
  }
  let js_ns_recv = if use_mod {
    if iface.pkg == "BunFfi" && iface.name == "FfiRead" {
      "__m.read"
    } else if js_ns[0].to_int().unsafe_to_char().is_ascii_uppercase() {
      "__m.\{js_ns}"
    } else {
      "__m"
    }
  } else {
    js_ns
  }
  if dict.length() > 0 {
    let js_call = js_omit_trailing_undef("\{js_ns_recv}.\{mem.name}", ps)
    buf.write_string("  #| \{js_params} =>")
    emit_js_dict_return(buf, ps, js_coerce(js_call, ret))
  } else if iface.name == "Array" && mem.name == "of" && ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_coerce("Array.from(\{ps[0].name})", ret)}\n\n",
    )
  } else if iface.name == "Array" &&
    mem.name != "isArray" &&
    mem.name != "from" &&
    mem.name != "of" &&
    ps.length() >= 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_coerce(array_instance_js(ps[0].name, mem.name, ps), ret)}\n\n",
    )
  } else if iface.pkg == "NodeFs" &&
    mem.name == "readFileSync" &&
    ret == "String" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.readFileSync(\{ps[0].name}, \"utf8\")\n\n",
    )
  } else if iface.pkg == "NodeFs" &&
    mem.name == "readFileSyncBytes" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_coerce("\{js_ns_recv}.readFileSync(\{ps[0].name})", ret)}\n\n",
    )
  } else if iface.pkg == "NodeFs" &&
    mem.name == "writeFileSyncBytes" &&
    ps.length() == 2 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.writeFileSync(\{ps[0].name}, \{ps[1].name})\n\n",
    )
  } else if iface.pkg == "NodeFs" &&
    mem.name == "appendFileSyncBytes" &&
    ps.length() == 2 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.appendFileSync(\{ps[0].name}, \{ps[1].name})\n\n",
    )
  } else if iface.pkg == "NodeFs" &&
    mem.name == "readdirEntriesSync" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.readdirSync(\{ps[0].name}, { withFileTypes: true })\n\n",
    )
  } else if iface.pkg == "NodeFsPromises" &&
    mem.name == "readFile" &&
    ret == "@JsRuntime.Promise[String]" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.readFile(\{ps[0].name}, \"utf8\")\n\n",
    )
  } else if iface.pkg == "NodeFsPromises" &&
    mem.name == "readFileBytes" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_coerce("\{js_ns_recv}.readFile(\{ps[0].name})", ret)}\n\n",
    )
  } else if iface.pkg == "NodeFsPromises" &&
    mem.name == "writeFileBytes" &&
    ps.length() == 2 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.writeFile(\{ps[0].name}, \{ps[1].name})\n\n",
    )
  } else if iface.pkg == "NodeFsPromises" &&
    mem.name == "appendFileBytes" &&
    ps.length() == 2 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.appendFile(\{ps[0].name}, \{ps[1].name})\n\n",
    )
  } else if iface.pkg == "NodeFsPromises" &&
    mem.name == "readdirEntries" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.readdir(\{ps[0].name}, { withFileTypes: true })\n\n",
    )
  } else if iface.pkg == "NodeBuffer" &&
    mem.name == "fromBytes" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.from(\{ps[0].name})\n\n",
    )
  } else if iface.pkg == "NodeBuffer" && mem.name == "fromString" {
    let js_call = js_omit_trailing_undef("\{js_ns_recv}.from", ps)
    buf.write_string("  #| \{js_params} => \{js_call}\n\n")
  } else if iface.pkg == "NodeCrypto" &&
    mem.name == "createHmacBytes" &&
    ps.length() == 2 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.createHmac(\{ps[0].name}, \{ps[1].name})\n\n",
    )
  } else if iface.pkg == "NodeCrypto" &&
    mem.name == "signOneShot" &&
    ps.length() == 3 {
    buf.write_string(
      "  #| \{js_params} => \{js_coerce("\{js_ns_recv}.sign(\{ps[0].name} == null ? undefined : \{ps[0].name}, \{ps[1].name}, \{ps[2].name})", ret)}\n\n",
    )
  } else if iface.pkg == "NodeCrypto" &&
    mem.name == "verifyOneShot" &&
    ps.length() == 4 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.verify(\{ps[0].name} == null ? undefined : \{ps[0].name}, \{ps[1].name}, \{ps[2].name}, \{ps[3].name})\n\n",
    )
  } else if iface.pkg == "NodeChildProcess" &&
    mem.name == "execSync" &&
    ret == "String" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.execSync(\{ps[0].name}, { encoding: \"utf8\" })\n\n",
    )
  } else if iface.pkg == "NodeChildProcess" &&
    mem.name == "execSyncBytes" &&
    ps.length() == 1 {
    buf.write_string(
      "  #| \{js_params} => \{js_coerce("\{js_ns_recv}.execSync(\{ps[0].name})", ret)}\n\n",
    )
  } else if iface.pkg == "NodeChildProcess" &&
    mem.name == "execFileSync" &&
    ret == "String" &&
    ps.length() == 2 {
    buf.write_string(
      "  #| \{js_params} => \{js_ns_recv}.execFileSync(\{ps[0].name}, \{ps[1].name} == null ? undefined : \{ps[1].name}, { encoding: \"utf8\" })\n\n",
    )
  } else if iface.pkg == "NodeChildProcess" &&
    mem.name == "execFileSyncBytes" &&
    ps.length() == 2 {
    let js_call = js_omit_trailing_undef("\{js_ns_recv}.execFileSync", ps)
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  } else if iface.pkg == "NodeChildProcess" && mem.name == "spawnRaw" {
    let js_call = js_omit_trailing_undef("\{js_ns_recv}.spawn", ps)
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  } else if is_cp_promisify {
    let js_call = js_omit_trailing_undef("__u.promisify(__m.\{mem.name})", ps)
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  } else if iface.pkg == "BunFfi" && mem.name == "toBuffer" {
    let js_call = js_omit_trailing_undef("\{js_ns_recv}.\{mem.name}", ps)
    buf.write_string(
      "  #| \{js_params} => ((x) => (x == null ? x : x instanceof Uint8Array ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength).slice() : ArrayBuffer.isView(x) ? new Uint8Array(x.buffer, x.byteOffset, x.byteLength).slice() : new Uint8Array(x).slice()))(\{js_call})\n\n",
    )
  } else if (use_mod || iface.pkg == "Bun") && has_optional_param(ps) {
    let js_call = js_omit_trailing_undef("\{js_ns_recv}.\{mem.name}", ps)
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  } else {
    let js_call = if ps.is_empty() {
      "\{js_ns_recv}.\{mem.name}()"
    } else {
      "\{js_ns_recv}.\{mem.name}(\{js_call_args_list(ps)})"
    }
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  }
  let inner = promise_inner(mem.ret.mbt)
  let async_s = if inner is Some(_) { "async " } else { "" }
  let ffi_core = match inner {
    Some(inn) => inn
    None => ret
  }
  let pub_ret = as_pub_ret_ty(ffi_core)
  let sync_raise = inner is None
  let raise_s = raise_jserror_s(inner is Some(_), sync_raise)
  buf.write_string(
    "\{method_doc(iface, mem)}pub \{async_s}fn\{generics} \{fname}(\{args}) -> \{pub_ret}\{raise_s}",
  )
  let call_args = dict_call_args(ps, iface.pkg)
  let call = if is_cp_promisify {
    if call_args == "" {
      "\{sym}(node_module(), node_util_module())"
    } else {
      "\{sym}(node_module(), node_util_module(), \{call_args})"
    }
  } else if use_mod {
    if call_args == "" {
      "\{sym}(node_module())"
    } else {
      "\{sym}(node_module(), \{call_args})"
    }
  } else {
    "\{sym}(\{call_args})"
  }
  let waited = match inner {
    Some(_) => "@JsRuntime.try_promise(fn() { \{call} }).wait()"
    None => call
  }
  buf.write_string(" {\n")
  if sync_raise {
    emit_sync_raise_stmt(buf, waited, ffi_core)
  } else {
    buf.write_string("  \{from_ffi_expr(waited, ffi_core)}\n")
  }
  buf.write_string("}\n\n")
}

///|
fn emit_namespace_getter(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  name_prefix : String,
) -> Unit {
  let fname = name_prefix + renamed_snake(iface.pkg, mem.name)
  let ret = mbt_return_type(mem.ret)
  let js_mod = read_config(iface.pkg).js_module
  let use_mod = js_mod != ""
  let js_ns = js_host_name(iface)
  let ns_sym_iface = if iface.name == "navigator" {
    "ns_" + iface.name
  } else {
    iface.name
  }
  let sym = ffi_sym(iface.pkg, ns_sym_iface, "get_" + fname)
  let host = if use_mod {
    let recv = if iface.pkg == "BunFfi" && iface.name == "FfiRead" {
      "__m.read"
    } else if js_ns[0].to_int().unsafe_to_char().is_ascii_uppercase() {
      "__m.\{js_ns}"
    } else {
      "__m"
    }
    "\{recv}.\{mem.name}"
  } else {
    "\{js_ns}.\{mem.name}"
  }
  if use_mod {
    buf.write_string(
      "///|\nextern \"js\" fn \{sym}(__m : @JsRuntime.Any) -> \{ffi_ret_ty(ret)} =\n  #| (__m) => \{js_coerce(host, ret)}\n\n",
    )
  } else {
    buf.write_string(
      "///|\nextern \"js\" fn \{sym}() -> \{ffi_ret_ty(ret)} =\n  #| () => \{js_coerce(host, ret)}\n\n",
    )
  }
  let inner = promise_inner(mem.ret.mbt)
  let ffi_core = match inner {
    Some(inn) => inn
    None => ret
  }
  let async_s = if inner is Some(_) { "async " } else { "" }
  let raise_s = raise_jserror_s(inner is Some(_), false)
  let raw_call = if use_mod { "\{sym}(node_module())" } else { "\{sym}()" }
  let call = match inner {
    Some(_) => "@JsRuntime.try_promise(fn() { \{raw_call} }).wait()"
    None => raw_call
  }
  buf.write_string(
    "\{getter_doc(iface, mem)}pub \{async_s}fn \{fname}() -> \{as_pub_ret_ty(ffi_core)}\{raise_s} {\n  \{from_ffi_expr(call, ffi_core)}\n}\n\n",
  )
}

///|
fn emit_global_fn(buf : StringBuilder, iface : IrIface, mem : IrMember) -> Unit {
  let fname = to_snake_case(mem.name)
  if fname == "fetch" {
    emit_fetch_global(buf, mem)
    return
  }
  let ret = mbt_return_type(mem.ret)
  let ps = mem.params
  let (generics, param_tvar) = collect_fn_generics(ps, iface.pkg)
  let js_name = mem.name
  let inner = promise_inner(mem.ret.mbt)
  let ffi_ret = ret
  let ns_sym_iface = if iface.name == "navigator" {
    "ns_" + iface.name
  } else {
    iface.name
  }
  let sym = ffi_sym(iface.pkg, ns_sym_iface, fname)
  let decl = ffi_decl_args(ps, "", iface.pkg)
  buf.write_string(
    "///|\nextern \"js\" fn \{sym}(\{decl}) -> \{ffi_ret_ty(ffi_ret)} =\n  #| ",
  )
  let call = if ps.is_empty() {
    "\{js_name}()"
  } else {
    "\{js_name}(\{js_args_list(ps)})"
  }
  if ps.is_empty() {
    buf.write_string("() => \{js_coerce(call, ret)}\n\n")
  } else {
    buf.write_string("(\{js_args_list(ps)}) => \{js_coerce(call, ret)}\n\n")
  }
  let moon_args = moon_args_list(ps, "", param_tvar)
  let call_args = ffi_args_list(ps, "", iface.pkg)
  match inner {
    Some(inn) =>
      buf.write_string(
        "\{method_doc(iface, mem)}pub async fn\{generics} \{fname}(\{moon_args}) -> \{as_pub_ret_ty(inn)} raise @JsRuntime.JsError {\n  \{from_ffi_expr("\{sym}(\{call_args}).wait()", inn)}\n}\n\n",
      )
    None => {
      buf.write_string(
        "\{method_doc(iface, mem)}pub fn\{generics} \{fname}(\{moon_args}) -> \{as_pub_ret_ty(ret)} raise @JsRuntime.JsError {\n",
      )
      emit_sync_raise_stmt(buf, "\{sym}(\{call_args})", ret)
      buf.write_string("}\n\n")
    }
  }
}

///|
fn emit_fetch_global(buf : StringBuilder, mem : IrMember) -> Unit {
  ignore(mem)
  buf.write_string(
    "///|\nextern \"js\" fn fetch_fetch_fetch(input : RawRequestInfo, method_ : @JsRuntime.Any, headers : @JsRuntime.Any, body : @JsRuntime.Any, mode : @JsRuntime.Any, credentials : @JsRuntime.Any, cache : @JsRuntime.Any, redirect : @JsRuntime.Any, referrer : @JsRuntime.Any, referrer_policy : @JsRuntime.Any, integrity : @JsRuntime.Any, keepalive : @JsRuntime.Any, duplex : @JsRuntime.Any, priority : @JsRuntime.Any, signal : @JsRuntime.Any) -> @JsRuntime.Promise[Response] =\n  #| (input, method_, headers, body, mode, credentials, cache, redirect, referrer, referrer_policy, integrity, keepalive, duplex, priority, signal) => {\n  #|   const _i = { signal: signal };\n  #|   if (method_ !== undefined) _i.method = method_;\n  #|   if (headers !== undefined) _i.headers = headers;\n  #|   if (body !== undefined) _i.body = body;\n  #|   if (mode !== undefined) _i.mode = mode;\n  #|   if (credentials !== undefined) _i.credentials = credentials;\n  #|   if (cache !== undefined) _i.cache = cache;\n  #|   if (redirect !== undefined) _i.redirect = redirect;\n  #|   if (referrer !== undefined) _i.referrer = referrer;\n  #|   if (referrer_policy !== undefined) _i.referrerPolicy = referrer_policy;\n  #|   if (integrity !== undefined) _i.integrity = integrity;\n  #|   if (keepalive !== undefined) _i.keepalive = keepalive;\n  #|   if (duplex !== undefined) _i.duplex = duplex;\n  #|   if (priority !== undefined) _i.priority = priority;\n  #|   return fetch(input, _i);\n  #| }\n\n",
  )
  buf.write_string(
    "///|\n/// Calls the global `fetch()`. The request is aborted when the MoonBit task is\n/// cancelled (or `signal` aborts).\n/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/fetch\npub async fn[T : ToRequestInfo] fetch(input : T, method_? : String, headers? : HeadersInit, body? : BodyInit, mode? : RequestMode, credentials? : RequestCredentials, cache? : RequestCache, redirect? : RequestRedirect, referrer? : String, referrer_policy? : String, integrity? : String, keepalive? : Bool, duplex? : RequestDuplex, priority? : RequestPriority, signal? : @Abort.AbortSignal) -> Response raise @JsRuntime.JsError {\n  @JsRuntime.run_js_promise(fn(auto_sig) {\n    let combined = match signal {\n      None => auto_sig\n      Some(user) => {\n        let auto : @Abort.AbortSignal = @JsRuntime.from_any(auto_sig)\n        try {\n          @Abort.AbortSignal::any([user, auto]).as_any()\n        } catch {\n          _ => auto_sig\n        }\n      }\n    }\n    fetch_fetch_fetch(input.to_request_info(), @JsRuntime.from_option_undef(method_), @JsRuntime.from_option_undef(headers.map(fn(h) { h.to_headers_init() })), @JsRuntime.from_option_undef(body.map(fn(b) { b.to_body_init() })), @JsRuntime.from_option_undef(mode.map(fn(v) { v.to_string() })), @JsRuntime.from_option_undef(credentials.map(fn(v) { v.to_string() })), @JsRuntime.from_option_undef(cache.map(fn(v) { v.to_string() })), @JsRuntime.from_option_undef(redirect.map(fn(v) { v.to_string() })), @JsRuntime.from_option_undef(referrer), @JsRuntime.from_option_undef(referrer_policy), @JsRuntime.from_option_undef(integrity), @JsRuntime.from_option_undef(keepalive), @JsRuntime.from_option_undef(duplex.map(fn(v) { v.to_string() })), @JsRuntime.from_option_undef(priority.map(fn(v) { v.to_string() })), combined)\n  })\n}\n\n",
  )
  buf.write_string(
    "///|\nextern \"js\" fn fetch_fetch_request(req : Request, signal : @JsRuntime.Any) -> @JsRuntime.Promise[Response] =\n  #| (req, signal) => fetch(req, { signal: signal })\n\n",
  )
  buf.write_string(
    "///|\n/// Calls the global `fetch(request)`. The request is aborted when the MoonBit\n/// task is cancelled (or `signal` / `req.signal()` aborts).\n/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/Window/fetch\npub async fn fetch_request(req : Request, signal? : @Abort.AbortSignal) -> Response raise @JsRuntime.JsError {\n  @JsRuntime.run_js_promise(fn(auto_sig) {\n    let combined = match signal {\n      None => {\n        let auto : @Abort.AbortSignal = @JsRuntime.from_any(auto_sig)\n        try {\n          @Abort.AbortSignal::any([req.signal(), auto]).as_any()\n        } catch {\n          _ => auto_sig\n        }\n      }\n      Some(user) => {\n        let auto : @Abort.AbortSignal = @JsRuntime.from_any(auto_sig)\n        try {\n          @Abort.AbortSignal::any([user, req.signal(), auto]).as_any()\n        } catch {\n          _ => auto_sig\n        }\n      }\n    }\n    fetch_fetch_request(req, combined)\n  })\n}\n\n",
  )
}

///|
fn emit_host_accessors(buf : StringBuilder, res : IrPackage) -> Unit {
  for api in wintercg_globals() {
    if pkg(api) != res.name {
      continue
    }
    let g = name(api)
    if g == "fetch" || g == "console" {
      continue
    }
    let tn = mbt_type_name(g)
    let mut found = false
    for iface in res.ifaces {
      if iface.kind is Interface && iface_mbt(iface) == tn {
        found = true
      }
    }
    if !found {
      continue
    }
    let sym = ffi_sym(res.name, g, "global")
    buf.write_string(
      "///|\nextern \"js\" fn \{sym}() -> \{tn} =\n  #| () => \{g}\n\n",
    )
    buf.write_string(
      "///|\n/// The global `\{g}` object.\n/// Docs: \{MDN_WEB}Window/\{g}\npub fn \{g}() -> \{tn} {\n  \{sym}()\n}\n\n",
    )
  }
}

///|
fn js_host_name(iface : IrIface) -> String {
  if iface.pkg == "WebAssembly" && iface.name != "WebAssembly" {
    "WebAssembly.\{iface.name}"
  } else if iface.pkg == "Intl" && iface.name != "Intl" {
    "Intl.\{iface.name}"
  } else if iface.pkg == "Temporal" && iface.name != "Temporal" {
    "Temporal.\{iface.name}"
  } else if iface.pkg == "ServiceWorker" &&
    iface.name == "ServiceWorkerContainer" {
    "navigator.serviceWorker"
  } else if iface.name == "StorageManager" {
    "navigator.storage"
  } else if iface.name == "LockManager" {
    "navigator.locks"
  } else if iface.pkg == "NodeWorkerThreads" && iface.name == "ThreadWorker" {
    "Worker"
  } else if iface.pkg == "NodeCluster" && iface.name == "ClusterWorker" {
    "Worker"
  } else if iface.pkg == "NodeReadline" && iface.name == "ReadlineInterface" {
    "Interface"
  } else if iface.pkg == "NodeDiagnosticsChannel" &&
    iface.name == "DiagnosticsChannel" {
    "Channel"
  } else if iface.pkg == "BunFfi" && iface.name == "FfiRead" {
    "read"
  } else if iface.pkg == "Bun" && iface.name == "bunDns" {
    "Bun.dns"
  } else if iface.pkg == "Bun" && iface.name == "BunHash" {
    "Bun.hash"
  } else if iface.pkg == "Bun" && iface.name == "BunCsrf" {
    "Bun.CSRF"
  } else if iface.pkg == "Bun" && iface.name != "Bun" {
    "Bun.\{iface.name}"
  } else if iface.name == "Permissions" {
    "navigator.permissions"
  } else if iface.name == "cookieStore" {
    "cookieStore"
  } else {
    iface.name
  }
}

///|
fn js_ctor_expr(iface : IrIface) -> String {
  let js_name = js_host_name(iface)
  let js_mod = read_config(iface.pkg).js_module
  if js_mod != "" {
    "__m.\{js_name}"
  } else {
    js_name
  }
}

///|
fn js_ctor_call(js_name : String, args : String) -> String {
  let call = if args == "" { "\{js_name}()" } else { "\{js_name}(\{args})" }
  match js_name {
    "Symbol" | "BigInt" => call
    _ =>
      if js_name.has_prefix("require(") || js_name.has_prefix("__m.") {
        "new (\{js_name})(\{args})"
      } else {
        "new \{call}"
      }
  }
}

///|
fn emit_constructor(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  suffix : String,
) -> Unit {
  let tn = iface_mbt(iface)
  let js_mod = read_config(iface.pkg).js_module
  let use_mod = js_mod != ""
  let js_name = js_ctor_expr(iface)
  let ctor_name = ctor_pub_name(iface, suffix)
  let sym = ffi_sym(iface.pkg, iface.name, "new" + suffix)
  let ps = mem.params
  let (generics, param_tvar) = collect_fn_generics(ps, iface.pkg)
  let raises = ctor_raises(iface)
  let raise_s = raise_jserror_s(false, raises)
  let dict = dict_params(ps)
  if ps.is_empty() {
    if use_mod {
      buf.write_string(
        "///|\nextern \"js\" fn \{sym}(__m : @JsRuntime.Any) -> \{tn} =\n  #| (__m) => \{js_ctor_call(js_name, "")}\n\n",
      )
    } else {
      buf.write_string(
        "///|\nextern \"js\" fn \{sym}() -> \{tn} =\n  #| () => \{js_ctor_call(js_name, "")}\n\n",
      )
    }
    let call = if use_mod { "\{sym}(node_module())" } else { "\{sym}()" }
    if raises {
      buf.write_string(
        "\{ctor_doc(iface)}pub fn \{tn}::\{ctor_name}() -> \{tn}\{raise_s} {\n  \{try_sync_wrap(call)}\n}\n\n",
      )
    } else {
      buf.write_string(
        "\{ctor_doc(iface)}pub fn \{tn}::\{ctor_name}() -> \{tn} {\n  \{call}\n}\n\n",
      )
    }
  } else {
    let js_args = js_args_list(ps)
    let js_params = if use_mod { "__m, \{js_args}" } else { js_args }
    let decl = ffi_decl_args(
      ps,
      if use_mod {
        "__m : @JsRuntime.Any"
      } else {
        ""
      },
      iface.pkg,
    )
    buf.write_string("///|\nextern \"js\" fn \{sym}(\{decl}) -> \{tn} =\n")
    if dict.length() > 0 {
      buf.write_string("  #| (\{js_params}) =>")
      let head = js_ctor_head(js_name)
      let invoke_call = if iface.name == "URLPattern" &&
        ps.length() >= 2 &&
        ps[1].name == "base_url" {
        let a0 = ps[0].name
        let a1 = ps[1].name
        "(\{a1} === undefined ? (_i === undefined ? \{head}(\{a0}) : \{head}(\{a0}, _i)) : (_i === undefined ? \{head}(\{a0}, \{a1}) : \{head}(\{a0}, \{a1}, _i)))"
      } else {
        js_omit_trailing_undef(head, ps)
      }
      emit_js_dict_return(buf, ps, invoke_call)
    } else if (use_mod || iface.pkg == "Bun" || iface.name == "Symbol") &&
      has_optional_param(ps) {
      let js_call = js_omit_trailing_undef(js_ctor_head(js_name), ps)
      buf.write_string("  #| (\{js_params}) => \{js_call}\n\n")
    } else {
      buf.write_string(
        "  #| (\{js_params}) => \{js_ctor_call(js_name, js_call_args_list(ps))}\n\n",
      )
    }
    let moon_args = moon_args_list(ps, "", param_tvar)
    buf.write_string(
      "\{ctor_doc(iface)}pub fn\{generics} \{tn}::\{ctor_name}(\{moon_args}) -> \{tn}\{raise_s}",
    )
    let call_args = dict_call_args(ps, iface.pkg)
    let call = if use_mod {
      "\{sym}(node_module(), \{call_args})"
    } else {
      "\{sym}(\{call_args})"
    }
    if raises {
      buf.write_string(" {\n  \{try_sync_wrap(call)}\n}\n\n")
    } else {
      buf.write_string(" {\n  \{call}\n}\n\n")
    }
  }
}

///|
fn emit_method(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  suffix : String,
) -> Unit {
  let tn = iface_mbt(iface)
  let snake = method_pub_name(iface, mem, suffix)
  let static_m = mem.kind is StaticMethod
  let js_mod = read_config(iface.pkg).js_module
  let use_mod = static_m && js_mod != ""
  let sym = ffi_sym(iface.pkg, iface.name, snake)
  let ret = mbt_return_type(mem.ret)
  let ps = mem.params
  let (generics, param_tvar) = collect_fn_generics(ps, iface.pkg)
  let recv = "\{iface.name.to_lower()}_self"
  let ffi_params = if use_mod {
    ffi_decl_args(ps, "__m : @JsRuntime.Any", iface.pkg)
  } else if static_m {
    ffi_decl_args(ps, "", iface.pkg)
  } else {
    ffi_decl_args(ps, "\{recv} : \{tn}", iface.pkg)
  }
  let js_target = if use_mod {
    "__m.\{js_host_name(iface)}"
  } else if static_m {
    js_host_name(iface)
  } else {
    recv
  }
  let js_params = if use_mod {
    if ps.is_empty() {
      "(__m)"
    } else {
      "(__m, \{js_args_list(ps)})"
    }
  } else if static_m {
    if ps.is_empty() {
      "()"
    } else {
      "(\{js_args_list(ps)})"
    }
  } else if ps.is_empty() {
    "(\{recv})"
  } else {
    "(\{recv}, \{js_args_list(ps)})"
  }
  let dict = dict_params(ps)
  buf.write_string(
    "///|\nextern \"js\" fn \{sym}(\{ffi_params}) -> \{ffi_ret_ty(ret)} =\n",
  )
  if dict.length() > 0 {
    buf.write_string("  #| \{js_params} =>")
    emit_js_dict_return(
      buf,
      ps,
      js_coerce(js_omit_trailing_undef("\{js_target}.\{mem.name}", ps), ret),
    )
  } else if (js_mod != "" || iface.pkg == "Bun") && has_optional_param(ps) {
    let js_call = js_omit_trailing_undef("\{js_target}.\{mem.name}", ps)
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  } else if iface.pkg == "NodeModule" && mem.name == "findEntry" {
    let js_call = "\{js_target}.\{mem.name}(\{js_call_args_list(ps)})"
    buf.write_string(
      "  #| \{js_params} => ((x) => (x == null || x.generatedLine === undefined ? undefined : x))(\{js_call})\n\n",
    )
  } else if iface.pkg == "NodeModule" && mem.name == "findOrigin" {
    let js_call = "\{js_target}.\{mem.name}(\{js_call_args_list(ps)})"
    buf.write_string(
      "  #| \{js_params} => ((x) => (x == null || x.fileName === undefined ? undefined : x))(\{js_call})\n\n",
    )
  } else {
    let js_call = if ps.is_empty() {
      "\{js_target}.\{mem.name}()"
    } else {
      "\{js_target}.\{mem.name}(\{js_call_args_list(ps)})"
    }
    buf.write_string("  #| \{js_params} => \{js_coerce(js_call, ret)}\n\n")
  }
  let inner = promise_inner(mem.ret.mbt)
  let raises = member_raises(iface, mem)
  let raise_s = raise_jserror_s(inner is Some(_), raises)
  let async_s = if inner is Some(_) { "async " } else { "" }
  let ffi_core = match inner {
    Some(inn) => inn
    None => ret
  }
  let pub_ret = as_pub_ret_ty(ffi_core)
  let self_prefix = if static_m { "" } else { "self : \{tn}" }
  let moon_args = if static_m {
    moon_args_list(ps, "", param_tvar)
  } else if ps.is_empty() {
    self_prefix
  } else {
    "\{self_prefix}, \{moon_args_list(ps, "", param_tvar)}"
  }
  buf.write_string(
    "\{method_doc(iface, mem)}pub \{async_s}fn\{generics} \{tn}::\{snake}(\{moon_args}) -> \{pub_ret}\{raise_s} {\n",
  )
  let sync_raise = raises && inner is None
  let args = dict_call_args(ps, iface.pkg)
  let call = if use_mod {
    if args == "" {
      "\{sym}(node_module())"
    } else {
      "\{sym}(node_module(), \{args})"
    }
  } else if static_m {
    "\{sym}(\{args})"
  } else if args == "" {
    "\{sym}(self)"
  } else {
    "\{sym}(self, \{args})"
  }
  let waited = match inner {
    Some(_) => "@JsRuntime.try_promise(fn() { \{call} }).wait()"
    None => call
  }
  if sync_raise {
    emit_sync_raise_stmt(buf, waited, ffi_core)
  } else {
    buf.write_string("  \{from_ffi_expr(waited, ffi_core)}\n")
  }
  buf.write_string("}\n\n")
}

///|
fn emit_indexed_getter(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  fname : String,
  emit_alias : Bool,
) -> Unit {
  let tn = iface_mbt(iface)
  let sym = ffi_sym(iface.pkg, iface.name, "idx_" + fname)
  let ret = mbt_return_type(mem.ret)
  let recv = "\{iface.name.to_lower()}_self"
  let p0 = mem.params[0]
  let js_body = if mem.name == "" {
    "(\{recv}, \{p0.name}) => \{js_coerce("\{recv}[\{p0.name}]", ret)}"
  } else {
    "(\{recv}, \{p0.name}) => \{js_coerce("\{recv}.\{mem.name}(\{p0.name})", ret)}"
  }
  buf.write_string(
    "///|\nextern \"js\" fn \{sym}(\{recv} : \{tn}, \{p0.name} : Int) -> \{ffi_ret_ty(ret)} =\n  #| \{js_body}\n\n",
  )
  let doc = if mem.name == "" {
    doc_block("Indexed access on `\{iface.name}`.", iface_docs_url(iface))
  } else {
    method_doc(iface, mem)
  }
  buf.write_string(doc)
  if emit_alias {
    buf.write_string("#alias(\"_[_]\")\n")
  }
  buf.write_string(
    "pub fn \{tn}::\{fname}(self : \{tn}, \{p0.name} : Int) -> \{as_pub_ret_ty(ret)} {\n  \{from_ffi_expr("\{sym}(self, \{p0.name})", ret)}\n}\n\n",
  )
}

///|
fn emit_constant(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  snake : String,
) -> Unit {
  let tn = iface_mbt(iface)
  let ret = mbt_return_type(mem.ret)
  let js_mod = read_config(iface.pkg).js_module
  let use_mod = js_mod != ""
  let js = js_host_name(iface)
  let sym = ffi_sym(iface.pkg, iface.name, "const_" + snake)
  if use_mod {
    buf.write_string(
      "///|\nextern \"js\" fn \{sym}(__m : @JsRuntime.Any) -> \{ffi_ret_ty(ret)} =\n  #| (__m) => \{js_coerce("__m.\{js}.\{mem.name}", ret)}\n\n",
    )
    buf.write_string(
      "\{constant_doc(iface, mem)}pub fn \{tn}::\{snake}() -> \{as_pub_ret_ty(ret)} {\n  \{from_ffi_expr("\{sym}(node_module())", ret)}\n}\n\n",
    )
  } else {
    buf.write_string(
      "///|\nextern \"js\" fn \{sym}() -> \{ffi_ret_ty(ret)} =\n  #| () => \{js_coerce("\{js}.\{mem.name}", ret)}\n\n",
    )
    buf.write_string(
      "\{constant_doc(iface, mem)}pub fn \{tn}::\{snake}() -> \{as_pub_ret_ty(ret)} {\n  \{from_ffi_expr("\{sym}()", ret)}\n}\n\n",
    )
  }
}

///|
fn emit_getter(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  snake : String,
) -> Unit {
  let tn = iface_mbt(iface)
  let sym = ffi_sym(iface.pkg, iface.name, "get_" + snake)
  let ret = mbt_return_type(mem.ret)
  let recv = "\{iface.name.to_lower()}_self"
  buf.write_string(
    "///|\nextern \"js\" fn \{sym}(\{recv} : \{tn}) -> \{ffi_ret_ty(ret)} =\n  #| (\{recv}) => \{js_coerce("\{recv}.\{mem.name}", ret)}\n\n",
  )
  let inner = promise_inner(mem.ret.mbt)
  let ffi_core = match inner {
    Some(inn) => inn
    None => ret
  }
  let async_s = if inner is Some(_) { "async " } else { "" }
  let raise_s = raise_jserror_s(inner is Some(_), false)
  let call = match inner {
    Some(_) => "@JsRuntime.try_promise(fn() { \{sym}(self) }).wait()"
    None => "\{sym}(self)"
  }
  buf.write_string(
    "\{getter_doc(iface, mem)}pub \{async_s}fn \{tn}::\{snake}(self : \{tn}) -> \{as_pub_ret_ty(ffi_core)}\{raise_s} {\n  \{from_ffi_expr(call, ffi_core)}\n}\n\n",
  )
}

///|
fn emit_setter(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  fn_name : String,
) -> Unit {
  let tn = iface_mbt(iface)
  let sym = ffi_sym(iface.pkg, iface.name, fn_name)
  let ty = mbt_type_for_param(mem.params[0].ty)
  let recv = "\{iface.name.to_lower()}_self"
  if ty.contains("->") {
    let wrap = if ty.has_prefix("() ->") {
      "@JsRuntime.from_fn0(value)"
    } else {
      "@JsRuntime.from_fn1(value)"
    }
    buf.write_string(
      "///|\nextern \"js\" fn \{sym}(\{recv} : \{tn}, value : @JsRuntime.Any) -> Unit =\n  #| (\{recv}, value) => { \{recv}.\{mem.name} = value; }\n\n",
    )
    buf.write_string(
      "\{setter_doc(iface, mem)}pub fn \{tn}::\{fn_name}(self : \{tn}, value : \{ty}) -> Unit {\n  \{sym}(self, \{wrap})\n}\n\n",
    )
    return
  }
  let ffi_ty = if is_enum_mbt(ty) is Some(_) {
    "String"
  } else if witness_raw_type(ty, iface.pkg) is Some(raw_ty) {
    raw_ty
  } else if ty == "Int64" || ty == "UInt" {
    "@JsRuntime.Any"
  } else if is_fixed_array_seq_ty(ty) {
    let inn = seq_inner(ty)
    if is_enum_mbt(inn) is Some(_) {
      "FixedArray[String]"
    } else if witness_raw_type(inn, iface.pkg) is Some(raw_inn) {
      "FixedArray[\{raw_inn}]"
    } else {
      ty
    }
  } else {
    ty
  }
  buf.write_string(
    "///|\nextern \"js\" fn \{sym}(\{recv} : \{tn}, value : \{ffi_ty}) -> Unit =\n  #| (\{recv}, value) => { \{recv}.\{mem.name} = value; }\n\n",
  )
  buf.write_string(
    "\{setter_doc(iface, mem)}pub fn \{tn}::\{fn_name}(self : \{tn}, value : \{as_pub_input_ty(ty)}) -> Unit {\n  \{sym}(self, \{to_ffi_val("value", ty, iface.pkg)})\n}\n\n",
  )
}

///|
fn member_skip_reason(cfg : PackageConfig, mem : IrMember) -> String {
  if mem.skip_reason != "" {
    return mem.skip_reason
  }
  if config_skips(cfg, mem.name) {
    return "config skiplist"
  }
  if mem.ret.ir_skipped() {
    return mem.ret.skip_reason
  }
  for p in mem.params {
    if p.ty.ir_skipped() {
      return p.ty.skip_reason
    }
  }
  "unmapped"
}

///|
fn emit_skip_comment(
  buf : StringBuilder,
  iface : String,
  mem : String,
  reason : String,
) -> Unit {
  let r = if reason == "" { "unmapped" } else { reason }
  buf.write_string("// skip \{iface}.\{mem}: \{r}\n")
}

///|
fn iface_cmp(a : IrIface, b : IrIface) -> Int32 {
  a.name.compare(b.name)
}

///|
fn namespace_count(res : IrPackage) -> Int32 {
  let mut n = 0
  for i in res.ifaces {
    if i.kind is Namespace {
      n += 1
    }
  }
  n
}

///|
fn namespace_fn_prefix(iface : IrIface, ns_count : Int32) -> String {
  if iface.name == iface.pkg || iface.name == "bunFfi" {
    ""
  } else if iface.pkg == "Bun" && iface.name == "bunDns" {
    "dns_"
  } else if iface.pkg == "Bun" && iface.name == "BunHash" {
    "hash_"
  } else if iface.pkg == "Bun" && iface.name == "BunCsrf" {
    "csrf_"
  } else if iface.pkg == "BunFfi" && iface.name == "FfiRead" {
    "read_"
  } else if ns_count > 1 {
    to_snake_case(iface.name) + "_"
  } else {
    ""
  }
}

///|
fn alloc_unique_member_name(
  base : String,
  pub_used : Map[String, Bool],
) -> String {
  if pub_used.get(base) is None {
    pub_used.set(base, true)
    return base
  }
  let mut cand = base + "_prop"
  while pub_used.get(cand) is Some(_) {
    cand = cand + "_ext"
  }
  pub_used.set(cand, true)
  cand
}

///|
pub fn emit_package_sources(res : IrPackage) -> String {
  let buf = StringBuilder()
  buf.write_string("// Generated by JsTools. Do not edit.\n\n")
  let cfg = read_config(res.name)
  let is_dom = pkg_rank(res.name) > 0
  let typed_mbt_src = read_utf8_file("\{res.name}/typed.mbt").unwrap_or("")
  emit_idl_enums(buf, res)
  emit_typed_bags(buf, res)
  emit_package_unions_and_traits(buf, res)
  emit_is_traits(buf, res)
  let ns_count = namespace_count(res)
  let sorted = res.ifaces.copy()
  sorted.sort_by(iface_cmp)
  for iface in sorted {
    match iface.kind {
      Namespace => {
        let pub_seen : Map[String, Array[IrParam]] = Map([])
        let pub_used : Map[String, Bool] = Map([])
        let npre = namespace_fn_prefix(iface, ns_count)
        for mem in iface.members {
          if config_skips(cfg, mem.name) || member_skipped(mem) {
            emit_skip_comment(
              buf,
              iface.name,
              mem.name,
              member_skip_reason(cfg, mem),
            )
          } else if mem.kind is StaticMethod || mem.kind is Method {
            let suf = next_name_suffix(
              pub_seen,
              pub_used,
              npre + renamed_snake(iface.pkg, mem.name),
              mem.params,
            )
            emit_namespace_fn(buf, iface, mem, suf, npre)
          } else if mem.kind is Getter || mem.kind is Constant {
            emit_namespace_getter(buf, iface, mem, npre)
          }
        }
      }
      Interface => {
        emit_iface_type(buf, iface, typed_mbt_src)
        let pub_seen : Map[String, Array[IrParam]] = Map([])
        let pub_used : Map[String, Bool] = Map([])
        if is_event_target_subclass(iface) &&
          !has_member_named(iface, "on") &&
          !typed_mbt_src.contains("pub fn \{iface_mbt(iface)}::on(") {
          pub_used.set("on", true)
        }
        if is_dom {
          pub_used.set("as_any", true)
          if cast_ctor_expr(iface) != "" && !has_member_named(iface, "cast") {
            pub_used.set("cast", true)
          }
          for t in upcast_targets(iface) {
            let (anc, _) = t
            pub_used.set("as_" + to_snake_case(mbt_type_name(anc)), true)
          }
        }
        let inst = instance_names(iface)
        let mut emitted_idx_alias = false
        for mem in iface.members {
          if config_skips(cfg, mem.name) || member_skipped(mem) {
            emit_skip_comment(
              buf,
              iface.name,
              mem.name,
              member_skip_reason(cfg, mem),
            )
            continue
          }
          match mem.kind {
            Constructor => {
              let suf = next_name_suffix(pub_seen, pub_used, "new", mem.params)
              emit_constructor(buf, iface, mem, suf)
            }
            Method | StaticMethod => {
              let suf = next_name_suffix(
                pub_seen,
                pub_used,
                static_base(iface, mem, inst),
                mem.params,
              )
              emit_method(buf, iface, mem, suf)
            }
            IndexedGetter => {
              let base = if mem.name == "" {
                "item"
              } else {
                renamed_snake(iface.pkg, mem.name)
              }
              let fname = alloc_unique_member_name(base, pub_used)
              emit_indexed_getter(buf, iface, mem, fname, !emitted_idx_alias)
              emitted_idx_alias = true
            }
            Getter => {
              let base = renamed_snake(iface.pkg, mem.name)
              let fname = if is_dom {
                alloc_unique_member_name(base, pub_used)
              } else {
                base
              }
              emit_getter(buf, iface, mem, fname)
            }
            Setter => {
              let base = "set_" + renamed_snake(iface.pkg, mem.name)
              let fname = if is_dom {
                alloc_unique_member_name(base, pub_used)
              } else {
                base
              }
              emit_setter(buf, iface, mem, fname)
            }
            Constant => {
              let base = renamed_snake(iface.pkg, mem.name)
              let fname = if is_dom {
                alloc_unique_member_name(base, pub_used)
              } else {
                base
              }
              emit_constant(buf, iface, mem, fname)
            }
            Iterable => emit_iterable(buf, iface, mem, pub_used)
            Attribute => ()
          }
        }
      }
      Mixin => ()
      Global =>
        for mem in iface.members {
          if config_skips(cfg, mem.name) || member_skipped(mem) {
            emit_skip_comment(
              buf,
              iface.name,
              mem.name,
              member_skip_reason(cfg, mem),
            )
          } else if mem.kind is StaticMethod || mem.kind is Method {
            emit_global_fn(buf, iface, mem)
          }
        }
    }
  }
  emit_host_accessors(buf, res)
  let emitted = buf.to_string()
  if cfg.js_module != "" && emitted.contains("node_module()") {
    buf.write_string(
      "///|\nextern \"js\" fn ffi_require_node_module() -> @JsRuntime.Any =\n  #| () => (typeof process === \"object\" && process !== null && typeof process.getBuiltinModule === \"function\" ? process.getBuiltinModule(\"\{cfg.js_module}\") : (typeof require === \"function\" ? require(\"\{cfg.js_module}\") : undefined))\n\n",
    )
    buf.write_string(
      "///|\nlet node_module_cache : Ref[@JsRuntime.Any] = { val: @JsRuntime.undefined() }\n\n",
    )
    buf.write_string(
      "///|\nfn node_module() -> @JsRuntime.Any {\n  let cur = node_module_cache.val\n  if @JsRuntime.is_undefined(cur) {\n    let m = ffi_require_node_module()\n    node_module_cache.val = m\n    m\n  } else {\n    cur\n  }\n}\n\n",
    )
  }
  if res.name == "NodeChildProcess" && emitted.contains("node_util_module()") {
    buf.write_string(
      "///|\nextern \"js\" fn ffi_require_node_util() -> @JsRuntime.Any =\n  #| () => (typeof process === \"object\" && process !== null && typeof process.getBuiltinModule === \"function\" ? process.getBuiltinModule(\"node:util\") : (typeof require === \"function\" ? require(\"node:util\") : undefined))\n\n",
    )
    buf.write_string(
      "///|\nlet node_util_cache : Ref[@JsRuntime.Any] = { val: @JsRuntime.undefined() }\n\n",
    )
    buf.write_string(
      "///|\nfn node_util_module() -> @JsRuntime.Any {\n  let cur = node_util_cache.val\n  if @JsRuntime.is_undefined(cur) {\n    let m = ffi_require_node_util()\n    node_util_cache.val = m\n    m\n  } else {\n    cur\n  }\n}\n\n",
    )
  }
  if is_guarded_pkg(res.name) {
    let (guarded, n) = apply_feature_guards(buf.to_string())
    let out = StringBuilder()
    out.write_string(guarded)
    emit_feature_detection(out, res.name, n)
    out.to_string()
  } else {
    buf.to_string()
  }
}

///|
pub fn emit_moon_pkg(
  mod_name : String,
  pkg : String,
  extra_imports : Array[String],
  uses_runtime : Bool,
  uses_debug~ : Bool = false,
  allow_async~ : Bool = false,
) -> String {
  let buf = StringBuilder()
  buf.write_string("// Generated by JsTools. Do not edit.\n\n")
  let has_imp = uses_runtime ||
    uses_debug ||
    extra_imports.length() > 0 ||
    pkg == "Streams"
  if has_imp {
    buf.write_string("import {\n")
    if uses_debug {
      buf.write_string("  \"moonbitlang/core/debug\",\n")
    }
    if pkg == "Streams" {
      buf.write_string("  \"moonbitlang/core/async/io\",\n")
    }
    if uses_runtime {
      buf.write_string("  \"\{mod_name}/JsRuntime\",\n")
    }
    for imp in extra_imports {
      buf.write_string("  \"\{mod_name}/\{imp}\",\n")
    }
    buf.write_string("}\n\n")
  }
  buf.write_string("supported_targets = \"js\"\n")
  if pkg == "Streams" {
    buf.write_string(
      "\noptions(\n  \"allow-experimental-packages\": true,\n)\n",
    )
  } else if allow_async {
    buf.write_string(
      "\noptions(\n  \"allow-experimental-packages\": [ \"moonbitlang/core/async\" ],\n)\n",
    )
  }
  buf.to_string()
}

///|
fn collect_at_packages(s : String, imports : Map[String, Bool]) -> Unit {
  for part in s.split("@") {
    match part.split_once(".") {
      Some((dep, _)) => if dep != "" { imports.set(dep.to_owned(), true) }
      None => ()
    }
  }
}

///|
pub fn collect_cross_imports(res : IrPackage) -> Array[String] {
  let out = type_imports(res)
  for p in upcast_imports(res) {
    if !has_pkg(out, p) {
      out.push(p)
    }
  }
  out.sort()
  out
}

///|
/// Packages referenced by member types (`@Pkg.T`).
pub fn type_imports(res : IrPackage) -> Array[String] {
  let imports : Map[String, Bool] = Map([])
  if res.name == "Fetch" {
    imports.set("Blob", true)
    imports.set("Url", true)
    imports.set("Streams", true)
  }
  for iface in res.ifaces {
    for mem in iface.members {
      fn scan_ty(ty : IrType) -> Unit {
        collect_at_packages(ty.mbt, imports)
      }
      scan_ty(mem.ret)
      for p in mem.params {
        scan_ty(p.ty)
      }
    }
  }
  let out : Array[String] = []
  for k, _ in imports {
    if k != res.name && k != "JsRuntime" && can_import_pkg(res.name, k) {
      out.push(k)
    }
  }
  out.sort()
  out
}

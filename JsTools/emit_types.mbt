///|
/// Interface type blocks: the `#external` type, `as_any`, upcasts to every
/// IDL ancestor (S10, also across packages when that adds no import cycle),
/// `Is<Base>` traits for local bases, checked `T::cast`, and `iter`/`iter2`
/// for iterable / maplike / setlike interfaces (S6).

///|
/// Bound IDL ancestors of `name`, nearest first.
fn ancestor_chain(name : String) -> Array[String] {
  let out : Array[String] = []
  let pkgs = allowlist_iface_pkg()
  let mut cur = iface_parent.get(name).unwrap_or("")
  while cur != "" && out.length() < 8 {
    if pkgs.get(cur) is None {
      break
    }
    out.push(cur)
    cur = iface_parent.get(cur).unwrap_or("")
  }
  out
}

///|
fn type_import_closure(pkg : String, seen : Map[String, Bool]) -> Unit {
  if seen.get(pkg) is Some(_) {
    return
  }
  seen.set(pkg, true)
  match resolve_world.val {
    Some(w) =>
      for d in type_imports(resolve_package(w, pkg)) {
        type_import_closure(d, seen)
      }
    None => ()
  }
}

///|
/// May `cur` import `anc_pkg` for an upcast without creating a cycle?
fn upcast_import_ok(cur : String, anc_pkg : String) -> Bool {
  if pkg_rank(cur) > 0 {
    return can_import_pkg(cur, anc_pkg)
  }
  if pkg_rank(anc_pkg) > 0 {
    return false
  }
  let seen : Map[String, Bool] = Map([])
  type_import_closure(anc_pkg, seen)
  seen.get(cur) is None
}

///|
/// Ancestors of `iface` that get an `as_<base>()` upcast: local ones, and
/// cross-package ones whose package does not (transitively) import us.
fn upcast_targets(iface : IrIface) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  let pkgs = allowlist_iface_pkg()
  for anc in ancestor_chain(iface.name) {
    let p = pkgs.get(anc).unwrap_or("")
    if p == iface.pkg || (p != "" && upcast_import_ok(iface.pkg, p)) {
      out.push((anc, p))
    }
  }
  out
}

///|
fn upcast_imports(res : IrPackage) -> Array[String] {
  let out : Array[String] = []
  for iface in res.ifaces {
    if iface.kind is Interface {
      for t in upcast_targets(iface) {
        let (_, p) = t
        if p != res.name && !has_pkg(out, p) {
          out.push(p)
        }
      }
    }
  }
  out
}

///|
/// Local interfaces that some interface of this package inherits from.
fn local_bases(res : IrPackage) -> Array[String] {
  let out : Array[String] = []
  for iface in res.ifaces {
    if iface.kind is Interface {
      for t in upcast_targets(iface) {
        let (anc, p) = t
        if p == res.name && !has_pkg(out, anc) {
          for i in res.ifaces {
            if i.name == anc && i.kind is Interface {
              out.push(anc)
            }
          }
        }
      }
    }
  }
  out.sort()
  out
}

///|
fn find_iface(res : IrPackage, name : String) -> IrIface? {
  for i in res.ifaces {
    if i.name == name {
      return Some(i)
    }
  }
  None
}

///|
fn emit_is_traits(buf : StringBuilder, res : IrPackage) -> Unit {
  for anc in local_bases(res) {
    let anc_iface = find_iface(res, anc).unwrap()
    let tn = mbt_type_name(anc)
    let snake = to_snake_case(tn)
    buf.write_string(
      "\{glue_doc(anc_iface, "Implemented by `\{tn}` and every interface inheriting from it.")}pub(open) trait Is\{tn} {\n  as_\{snake}(Self) -> \{tn}\n}\n\n",
    )
    buf.write_string(
      "\{glue_doc(anc_iface, "Identity upcast (see `Is\{tn}`).")}pub fn \{tn}::as_\{snake}(self : \{tn}) -> \{tn} {\n  self\n}\n\n",
    )
    buf.write_string(
      "\{glue_doc(anc_iface, "`\{tn}` is its own `Is\{tn}`.")}pub impl Is\{tn} for \{tn} with as_\{snake}(self : \{tn}) {\n  self\n}\n\n",
    )
  }
}

///|
/// The JS constructor `T::cast` tests with `instanceof`, or `""` when the
/// interface has no usable global constructor.
fn cast_ctor_expr(iface : IrIface) -> String {
  let c = iface.name[0].to_int()
  if c < 65 || c > 90 {
    return ""
  }
  match iface.name {
    "Symbol" | "BigInt" => return ""
    _ => ()
  }
  let js_mod = read_config(iface.pkg).js_module
  if js_mod != "" {
    match iface.name {
      "IntervalHistogram" | "TracingChannel" => ""
      _ => "__m.\{js_host_name(iface)}"
    }
  } else if iface.pkg == "Bun" {
    match iface.name {
      "Glob"
      | "Transpiler"
      | "CryptoHasher"
      | "ArrayBufferSink"
      | "Cookie"
      | "CookieMap"
      | "FileSystemRouter"
      | "Archive" => "globalThis.\{js_host_name(iface)}"
      _ => ""
    }
  } else {
    match iface.pkg {
      "Intl" | "Temporal" | "WebAssembly" => js_host_name(iface)
      _ => "globalThis.\{iface.name}"
    }
  }
}

///|
fn has_member_named(iface : IrIface, snake : String) -> Bool {
  for m in iface.members {
    if renamed_snake(iface.pkg, m.name) == snake {
      return true
    }
  }
  false
}

///|
fn is_event_target_subclass(iface : IrIface) -> Bool {
  if !(iface.kind is Interface) ||
    iface.pkg == "Event" ||
    !upcast_import_ok(iface.pkg, "Event") {
    return false
  }
  ancestor_chain(iface.name).contains("EventTarget")
}

///|
fn emit_iface_type(
  buf : StringBuilder,
  iface : IrIface,
  typed_mbt_src : String,
) -> Unit {
  let tn = iface_mbt(iface)
  buf.write_string("\{type_doc(iface)}#external\npub type \{tn}\n\n")
  buf.write_string(
    "\{glue_doc(iface, "View this `\{tn}` as an untyped `@JsRuntime.Any`.")}pub fn \{tn}::as_any(self : \{tn}) -> @JsRuntime.Any = \"%identity\"\n\n",
  )
  buf.write_string(
    "\{glue_doc(iface, "`\{tn}` implements `@JsRuntime.JsValue`.")}pub impl @JsRuntime.JsValue for \{tn} with as_any(self : \{tn}) {\n  self.as_any()\n}\n\n",
  )
  let pkgs = allowlist_iface_pkg()
  for t in upcast_targets(iface) {
    let (anc, p) = t
    let anc_tn = mbt_type_name(anc)
    let snake = to_snake_case(anc_tn)
    if has_member_named(iface, "as_" + snake) {
      continue
    }
    let qual = if p == iface.pkg { anc_tn } else { "@\{p}.\{anc_tn}" }
    buf.write_string(
      "\{glue_doc(iface, "Upcast to `\{anc}` (IDL inheritance).")}pub fn \{tn}::as_\{snake}(self : \{tn}) -> \{qual} = \"%identity\"\n\n",
    )
    if p == iface.pkg && pkgs.get(anc) is Some(_) {
      buf.write_string(
        "\{glue_doc(iface, "`\{tn}` inherits from `\{anc}`.")}pub impl Is\{anc_tn} for \{tn} with as_\{snake}(self : \{tn}) {\n  @JsRuntime.from_any(self.as_any())\n}\n\n",
      )
    }
  }
  if is_event_target_subclass(iface) &&
    !has_member_named(iface, "on") &&
    !typed_mbt_src.contains("pub fn \{tn}::on(") {
    buf.write_string(
      "\{glue_doc(iface, "Subscribe to `type_` events on this `\{tn}` with a typed closure, returning a cancellable `@JsRuntime.Subscription`.")}pub fn \{tn}::on(self : \{tn}, type_ : String, handler : (@Event.Event) -> Unit, capture? : Bool, once? : Bool, passive? : Bool) -> @JsRuntime.Subscription {\n  self.as_event_target().on(\n    type_,\n    handler,\n    once=once.unwrap_or(false),\n    capture=capture.unwrap_or(false),\n    passive=passive.unwrap_or(false),\n  )\n}\n\n",
    )
  }
  let ctor = cast_ctor_expr(iface)
  if ctor != "" && !has_member_named(iface, "cast") {
    let sym = ffi_sym(iface.pkg, iface.name, "cast")
    let js_mod = read_config(iface.pkg).js_module
    if js_mod != "" {
      buf.write_string(
        "///|\nextern \"js\" fn \{sym}(__m : @JsRuntime.Any, v : @JsRuntime.Any) -> Bool =\n  #| (__m, v) => { try { const C = __m.\{js_host_name(iface)}; return typeof C === \"function\" && v instanceof C; } catch (_) { return false; } }\n\n",
      )
      buf.write_string(
        "\{glue_doc(iface, "Checked downcast: `Some` when the value is `instanceof \{js_display(iface)}` (`None` on hosts without it).")}pub fn[S : @JsRuntime.JsValue] \{tn}::cast(value : S) -> \{tn}? {\n  if !is_available() {\n    return None\n  }\n  let raw = value.as_any()\n  if \{sym}(node_module(), raw) {\n    Some(@JsRuntime.from_any(raw))\n  } else {\n    None\n  }\n}\n\n",
      )
    } else {
      buf.write_string(
        "///|\nextern \"js\" fn \{sym}(v : @JsRuntime.Any) -> Bool =\n  #| (v) => { try { const C = \{ctor}; return typeof C === \"function\" && v instanceof C; } catch (_) { return false; } }\n\n",
      )
      buf.write_string(
        "\{glue_doc(iface, "Checked downcast: `Some` when the value is `instanceof \{js_display(iface)}` (`None` on hosts without it).")}pub fn[S : @JsRuntime.JsValue] \{tn}::cast(value : S) -> \{tn}? {\n  let raw = value.as_any()\n  if \{sym}(raw) {\n    Some(@JsRuntime.from_any(raw))\n  } else {\n    None\n  }\n}\n\n",
      )
    }
  }
}

///|
fn emit_iterable(
  buf : StringBuilder,
  iface : IrIface,
  mem : IrMember,
  pub_used : Map[String, Bool],
) -> Unit {
  let tn = iface_mbt(iface)
  let v = as_pub_ret_ty(mbt_return_type(mem.ret))
  if v.contains("FixedArray") ||
    v.contains("Array[") ||
    v == "Bytes" ||
    v == "Int64" {
    emit_skip_comment(
      buf,
      iface.name,
      mem.name,
      "iterable element needs coercion",
    )
    return
  }
  let url = iface_docs_url(iface)
  if mem.params.length() == 1 {
    let k = as_pub_ret_ty(mbt_type_for_param(mem.params[0].ty))
    if pub_used.get("iter2") is Some(_) || has_member_named(iface, "iter2") {
      return
    }
    pub_used.set("iter2", true)
    buf.write_string(
      "\{doc_block("Iterates the `[key, value]` entries of this `\{js_display(iface)}` (its JS iterator, lazily).", url)}pub fn \{tn}::iter2(self : \{tn}) -> Iter2[\{k}, \{v}] {\n  @JsRuntime.iter2_of(self.as_any())\n}\n\n",
    )
  } else {
    if pub_used.get("iter") is Some(_) || has_member_named(iface, "iter") {
      return
    }
    pub_used.set("iter", true)
    buf.write_string(
      "\{doc_block("Iterates the values of this `\{js_display(iface)}` (its JS iterator, lazily).", url)}pub fn \{tn}::iter(self : \{tn}) -> Iter[\{v}] {\n  @JsRuntime.iter_of(self.as_any())\n}\n\n",
    )
  }
}

///|
fn emit_idl_enums(buf : StringBuilder, res : IrPackage) -> Unit {
  let names = enum_names_for_pkg(res.name)
  let url = res.docs_url
  for ename in names {
    let def = match enum_def_by_name(ename) {
      Some(d) => d
      None => continue
    }
    if def.values.is_empty() {
      continue
    }
    let variants : Array[(String, String)] = []
    let used : Map[String, Bool] = Map([])
    for raw in def.values {
      let mut vn = enum_variant_name(raw)
      if used.get(vn) is Some(_) {
        let mut k = 2
        while used.get("\{vn}_\{k}") is Some(_) {
          k += 1
        }
        vn = "\{vn}_\{k}"
      }
      used.set(vn, true)
      variants.push((vn, raw))
    }
    buf.write_string(
      "\{doc_block("WebIDL enum `\{ename}`.", url)}#derive(Eq, Debug)\npub(all) enum \{ename} {\n",
    )
    for pair in variants {
      let (vn, _) = pair
      buf.write_string("  \{vn}\n")
    }
    buf.write_string("}\n\n")
    buf.write_string(
      "\{doc_block("Expose `Eq` methods on `\{ename}`.", url)}pub extend \{ename} with Eq::{equal, not_equal}\n\n",
    )
    buf.write_string(
      "\{doc_block("Expose `Debug` methods on `\{ename}`.", url)}pub extend \{ename} with @debug.Debug::{to_repr}\n\n",
    )
    buf.write_string(
      "\{doc_block("Format `\{ename}` as its WebIDL string.", url)}pub impl Show for \{ename} with output(self, logger) {\n  logger.write_string(self.to_string())\n}\n\n",
    )
    buf.write_string(
      "\{doc_block("Expose `Show` methods on `\{ename}`.", url)}pub extend \{ename} with Show::{output}\n\n",
    )
    buf.write_string(
      "\{doc_block("Convert `\{ename}` to its JavaScript string value.", url)}pub fn \{ename}::to_string(self : \{ename}) -> String {\n  match self {\n",
    )
    for pair in variants {
      let (vn, raw) = pair
      buf.write_string("    \{vn} => \"\{raw}\"\n")
    }
    buf.write_string("  }\n}\n\n")
    buf.write_string(
      "\{doc_block("Parse `\{ename}` from its JavaScript string value.", url)}pub fn \{ename}::from_string(s : String) -> \{ename}? {\n  match s {\n",
    )
    for pair in variants {
      let (vn, raw) = pair
      buf.write_string("    \"\{raw}\" => Some(\{vn})\n")
    }
    buf.write_string("    _ => None\n  }\n}\n\n")
  }
}

///|
fn bag_field(
  js_name : String,
  mbt_name : String,
  mbt_ty : String,
  optional : Bool,
) -> TypedBagField {
  { js_name, mbt_name, mbt_ty, optional, }
}

///|
fn typed_bags_for_pkg(pkg : String) -> Array[TypedBagDef] {
  match pkg {
    "Streams" =>
      [
        {
          name: "ReadableStreamReadResult",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read",
          fields: [
            bag_field("done", "done", "Bool", false),
            bag_field("value", "value", "@JsRuntime.Any", true),
          ],
        },
      ]
    "Encoding" =>
      [
        {
          name: "TextEncoderEncodeIntoResult",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/TextEncoder/encodeInto",
          fields: [
            bag_field("read", "read", "Double", false),
            bag_field("written", "written", "Double", false),
          ],
        },
      ]
    "StorageManager" =>
      [
        {
          name: "StorageEstimate",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/StorageManager/estimate",
          fields: [
            bag_field("usage", "usage", "Double", true),
            bag_field("quota", "quota", "Double", true),
          ],
        },
      ]
    "Crypto" =>
      [
        {
          name: "CryptoKeyPair",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/generateKey",
          fields: [
            bag_field("publicKey", "public_key", "CryptoKey", false),
            bag_field("privateKey", "private_key", "CryptoKey", false),
          ],
        },
      ]
    "WebAssembly" =>
      [
        {
          name: "WebAssemblyInstantiatedSource",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/WebAssembly/Reference/JavaScript_interface/instantiate_static",
          fields: [
            bag_field("module", "module_", "Module", false),
            bag_field("instance", "instance", "Instance", false),
          ],
        },
        {
          name: "ModuleExportDescriptor",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/WebAssembly/Reference/JavaScript_interface/Module/exports_static",
          fields: [
            bag_field("name", "name", "String", false),
            bag_field("kind", "kind", "String", false),
          ],
        },
        {
          name: "ModuleImportDescriptor",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/WebAssembly/Reference/JavaScript_interface/Module/imports_static",
          fields: [
            bag_field("module", "module_", "String", false),
            bag_field("name", "name", "String", false),
            bag_field("kind", "kind", "String", false),
          ],
        },
      ]
    "Url" =>
      [
        {
          name: "URLPatternComponentResult",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/URLPattern/exec",
          fields: [
            bag_field("input", "input", "String", false),
            bag_field("groups", "groups", "@JsRuntime.Any", false),
          ],
        },
        {
          name: "URLPatternResult",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/URLPattern/exec",
          fields: [
            bag_field("inputs", "inputs", "FixedArray[@JsRuntime.Any]", false),
            bag_field(
              "protocol", "protocol", "URLPatternComponentResult", false,
            ),
            bag_field(
              "username", "username", "URLPatternComponentResult", false,
            ),
            bag_field(
              "password", "password", "URLPatternComponentResult", false,
            ),
            bag_field(
              "hostname", "hostname", "URLPatternComponentResult", false,
            ),
            bag_field("port", "port", "URLPatternComponentResult", false),
            bag_field(
              "pathname", "pathname", "URLPatternComponentResult", false,
            ),
            bag_field("search", "search", "URLPatternComponentResult", false),
            bag_field("hash", "hash", "URLPatternComponentResult", false),
          ],
        },
      ]
    "CookieStore" =>
      [
        {
          name: "CookieListItem",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/CookieStore/get",
          fields: [
            bag_field("name", "name", "String", true),
            bag_field("value", "value", "String", true),
            bag_field("domain", "domain", "String", true),
            bag_field("path", "path", "String", true),
            bag_field("expires", "expires", "Double", true),
            bag_field("secure", "secure", "Bool", true),
            bag_field("sameSite", "same_site", "String", true),
            bag_field("partitioned", "partitioned", "Bool", true),
          ],
        },
      ]
    "LockManager" =>
      [
        {
          name: "LockInfo",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/LockManager/query",
          fields: [
            bag_field("name", "name", "String", true),
            bag_field("mode", "mode", "String", true),
            bag_field("clientId", "client_id", "String", true),
          ],
        },
        {
          name: "LockManagerSnapshot",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/LockManager/query",
          fields: [
            bag_field("held", "held", "FixedArray[LockInfo]", false),
            bag_field("pending", "pending", "FixedArray[LockInfo]", false),
          ],
        },
      ]
    "NodeSqlite" =>
      [
        {
          name: "StatementResultingChanges",
          pkg,
          docs_url: "https://nodejs.org/api/sqlite.html#statementrunnamedparameters-anonymousparameters",
          fields: [
            bag_field("changes", "changes", "Double", false),
            bag_field("lastInsertRowid", "last_insert_rowid", "Double", false),
            bag_field("changes", "changes_i64", "Int64", false),
            bag_field(
              "lastInsertRowid", "last_insert_rowid_i64", "Int64", false,
            ),
          ],
        },
        {
          name: "StatementColumnMetadata",
          pkg,
          docs_url: "https://nodejs.org/api/sqlite.html#statementcolumns",
          fields: [
            bag_field("column", "column", "String", true),
            bag_field("database", "database", "String", true),
            bag_field("name", "name", "String", false),
            bag_field("origin", "origin", "String", true),
            bag_field("table", "table", "String", true),
          ],
        },
      ]
    "NodeModule" =>
      [
        {
          name: "SourceMapEntry",
          pkg,
          docs_url: "https://nodejs.org/api/module.html#sourcemapfindentrylineoffset-columnoffset",
          fields: [
            bag_field("generatedLine", "generated_line", "Int", false),
            bag_field("generatedColumn", "generated_column", "Int", false),
            bag_field("originalSource", "original_source", "String", true),
            bag_field("originalLine", "original_line", "Int", true),
            bag_field("originalColumn", "original_column", "Int", true),
            bag_field("name", "name", "String", true),
          ],
        },
        {
          name: "SourceMapOrigin",
          pkg,
          docs_url: "https://nodejs.org/api/module.html#sourcemapfindoriginlinenumber-columnnumber",
          fields: [
            bag_field("name", "name", "String", true),
            bag_field("fileName", "file_name", "String", false),
            bag_field("lineNumber", "line_number", "Int", false),
            bag_field("columnNumber", "column_number", "Int", false),
          ],
        },
      ]
    "NodePerfHooks" =>
      [
        {
          name: "EventLoopUtilization",
          pkg,
          docs_url: "https://nodejs.org/api/perf_hooks.html#perf_hookseventlooputilizationutilization1-utilization2",
          fields: [
            bag_field("idle", "idle", "Double", false),
            bag_field("active", "active", "Double", false),
            bag_field("utilization", "utilization", "Double", false),
          ],
        },
      ]
    "NodeV8" =>
      [
        {
          name: "HeapInfo",
          pkg,
          docs_url: "https://nodejs.org/api/v8.html#v8getheapstatistics",
          fields: [
            bag_field("total_heap_size", "total_heap_size", "Double", false),
            bag_field("used_heap_size", "used_heap_size", "Double", false),
            bag_field("heap_size_limit", "heap_size_limit", "Double", false),
            bag_field("malloced_memory", "malloced_memory", "Double", false),
            bag_field("external_memory", "external_memory", "Double", false),
          ],
        },
      ]
    "BunSqlite" =>
      [
        {
          name: "SqliteChanges",
          pkg,
          docs_url: "https://bun.sh/docs/api/sqlite",
          fields: [
            bag_field("changes", "changes", "Double", false),
            bag_field("lastInsertRowid", "last_insert_rowid", "Double", false),
            bag_field("changes", "changes_i64", "Int64", false),
            bag_field(
              "lastInsertRowid", "last_insert_rowid_i64", "Int64", false,
            ),
          ],
        },
      ]
    "Bun" =>
      [
        {
          name: "SocketAddress",
          pkg,
          docs_url: "https://bun.sh/docs/api/http",
          fields: [
            bag_field("address", "address", "String", false),
            bag_field("port", "port", "Int", false),
            bag_field("family", "family", "String", false),
          ],
        },
        {
          name: "TranspilerImport",
          pkg,
          docs_url: "https://bun.sh/docs/api/transpiler",
          fields: [
            bag_field("path", "path", "String", false),
            bag_field("kind", "kind", "String", false),
          ],
        },
      ]
    "NodeChildProcess" =>
      [
        {
          name: "ExecResult",
          pkg,
          docs_url: "https://nodejs.org/api/child_process.html#child_processexeccommand-options-callback",
          fields: [
            bag_field("stdout", "stdout", "String", false),
            bag_field("stderr", "stderr", "String", false),
          ],
        },
        {
          name: "SpawnSyncResult",
          pkg,
          docs_url: "https://nodejs.org/api/child_process.html#child_processspawnsynccommand-args-options",
          fields: [
            bag_field("pid", "pid", "Int", false),
            bag_field("status", "status", "Int", true),
            bag_field("signal", "signal", "String", true),
            bag_field("stdout", "stdout", "Bytes", true),
            bag_field("stderr", "stderr", "Bytes", true),
          ],
        },
      ]
    "NodeProcess" =>
      [
        {
          name: "MemoryUsage",
          pkg,
          docs_url: "https://nodejs.org/api/process.html#processmemoryusage",
          fields: [
            bag_field("rss", "rss", "Double", false),
            bag_field("heapTotal", "heap_total", "Double", false),
            bag_field("heapUsed", "heap_used", "Double", false),
            bag_field("external", "external", "Double", false),
            bag_field("arrayBuffers", "array_buffers", "Double", true),
          ],
        },
        {
          name: "ProcessVersions",
          pkg,
          docs_url: "https://nodejs.org/api/process.html#processversions",
          fields: [
            bag_field("node", "node", "String", true),
            bag_field("v8", "v8", "String", true),
            bag_field("uv", "uv", "String", true),
            bag_field("zlib", "zlib", "String", true),
            bag_field("openssl", "openssl", "String", true),
            bag_field("modules", "modules", "String", true),
            bag_field("bun", "bun", "String", true),
          ],
        },
      ]
    "BrowserSystem" =>
      [
        {
          name: "ColorSelectionResult",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/EyeDropper/open",
          fields: [bag_field("sRGBHex", "s_rgb_hex", "String", false)],
        },
        {
          name: "NotificationAction",
          pkg,
          docs_url: "https://developer.mozilla.org/en-US/docs/Web/API/Notification/actions",
          fields: [
            bag_field("action", "action", "String", false),
            bag_field("title", "title", "String", false),
            bag_field("navigate", "navigate", "String", true),
            bag_field("icon", "icon", "String", true),
          ],
        },
      ]
    _ => []
  }
}

///|
fn emit_typed_bags(buf : StringBuilder, res : IrPackage) -> Unit {
  for bag in typed_bags_for_pkg(res.name) {
    let tn = bag.name
    let url = bag.docs_url
    buf.write_string(
      "\{doc_block("Typed handle for JS dictionary `\{tn}`.", url)}#external\npub type \{tn}\n\n",
    )
    buf.write_string(
      "\{doc_block("View this `\{tn}` as an untyped `@JsRuntime.Any`.", url)}pub fn \{tn}::as_any(self : \{tn}) -> @JsRuntime.Any = \"%identity\"\n\n",
    )
    buf.write_string(
      "\{doc_block("`\{tn}` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for \{tn} with as_any(self : \{tn}) {\n  self.as_any()\n}\n\n",
    )
    for f in bag.fields {
      let sym = ffi_sym(res.name, tn, "get_" + f.mbt_name)
      if f.optional {
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> @JsRuntime.Any =\n  #| (x) => (x == null ? undefined : x.\{f.js_name})\n\n",
        )
        if f.mbt_ty == "Bool" {
          buf.write_string(
            "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Bool? {\n  let v = \{sym}(self)\n  if @JsRuntime.is_nullish(v) { None } else { Some(@JsRuntime.to_bool(v)) }\n}\n\n",
          )
        } else if f.mbt_ty == "Int" {
          buf.write_string(
            "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Int? {\n  let v = \{sym}(self)\n  if @JsRuntime.is_nullish(v) { None } else { Some(@JsRuntime.to_int32(v)) }\n}\n\n",
          )
        } else if f.mbt_ty == "Int64" {
          buf.write_string(
            "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Int64? {\n  let v = \{sym}(self)\n  if @JsRuntime.is_nullish(v) { None } else { Some(@JsRuntime.num_to_i64_trunc(v)) }\n}\n\n",
          )
        } else {
          buf.write_string(
            "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> \{f.mbt_ty}? {\n  @JsRuntime.identity_option(\{sym}(self))\n}\n\n",
          )
        }
      } else if f.mbt_ty == "Bool" {
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> Bool =\n  #| (x) => Boolean(x && x.\{f.js_name})\n\n",
        )
        buf.write_string(
          "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Bool {\n  \{sym}(self)\n}\n\n",
        )
      } else if f.mbt_ty == "Int" {
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> @JsRuntime.Any =\n  #| (x) => (x ? x.\{f.js_name} : 0) | 0\n\n",
        )
        buf.write_string(
          "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Int {\n  @JsRuntime.to_int32(\{sym}(self))\n}\n\n",
        )
      } else if f.mbt_ty == "Int64" {
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> @JsRuntime.Any =\n  #| (x) => (x == null ? 0 : x.\{f.js_name})\n\n",
        )
        buf.write_string(
          "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Int64 {\n  @JsRuntime.num_to_i64_trunc(\{sym}(self))\n}\n\n",
        )
      } else if f.mbt_ty == "Double" {
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> Double =\n  #| (x) => (x == null ? 0 : typeof x.\{f.js_name} === \"bigint\" ? Number(x.\{f.js_name}) : x.\{f.js_name})\n\n",
        )
        buf.write_string(
          "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Double {\n  \{sym}(self)\n}\n\n",
        )
      } else if f.mbt_ty.has_prefix("FixedArray[") && f.mbt_ty.has_suffix("]") {
        let inn = f.mbt_ty[11:f.mbt_ty.length() - 1].to_owned()
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> \{f.mbt_ty} =\n  #| (x) => (x && x.\{f.js_name}) || []\n\n",
        )
        buf.write_string(
          "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> Array[\{inn}] {\n  Array::from_fixed_array(\{sym}(self))\n}\n\n",
        )
      } else {
        buf.write_string(
          "///|\nextern \"js\" fn \{sym}(bag : \{tn}) -> \{f.mbt_ty} =\n  #| (x) => x.\{f.js_name}\n\n",
        )
        buf.write_string(
          "\{doc_block("Reads `\{tn}.\{f.js_name}`.", url)}pub fn \{tn}::\{f.mbt_name}(self : \{tn}) -> \{f.mbt_ty} {\n  \{sym}(self)\n}\n\n",
        )
      }
    }
    if tn == "URLPatternComponentResult" {
      buf.write_string(
        "\{doc_block("Read a named capture group from `URLPatternComponentResult.groups`.", url)}pub fn URLPatternComponentResult::get_group(self : URLPatternComponentResult, key : String) -> String? {\n  @JsRuntime.identity_option(self.groups().get(key))\n}\n\n",
      )
    }
  }
}

///|
fn emit_raw_witness(
  buf : StringBuilder,
  raw_name : String,
  doc_desc : String,
  url : String,
  emit_as_any : Bool,
) -> Unit {
  let snake = to_snake_case(raw_name)
  buf.write_string(
    "\{doc_block(doc_desc, url)}#external\npub type \{raw_name}\n\n",
  )
  buf.write_string(
    "///|\nfn \{snake}_from_any(v : @JsRuntime.Any) -> \{raw_name} = \"%identity\"\n\n",
  )
  if emit_as_any {
    buf.write_string(
      "///|\nfn \{raw_name}::as_any(self : \{raw_name}) -> @JsRuntime.Any = \"%identity\"\n\n",
    )
  }
}

///|
fn emit_package_unions_and_traits(buf : StringBuilder, res : IrPackage) -> Unit {
  let url = res.docs_url
  match res.name {
    "Fetch" => {
      emit_raw_witness(
        buf, "RawRequestInfo", "Opaque JS witness produced by `ToRequestInfo`.",
        url, false,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `RequestInfo` (`String`, `Request`).", url)}pub(open) trait ToRequestInfo {\n  to_request_info(Self) -> RawRequestInfo\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`String` implements `ToRequestInfo`.", url)}pub impl ToRequestInfo for String with to_request_info(self : String) {\n  raw_request_info_from_any(@JsRuntime.any(self))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`Request` implements `ToRequestInfo`.", url)}pub impl ToRequestInfo for Request with to_request_info(self : Request) {\n  raw_request_info_from_any(self.as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Expose `ToRequestInfo` method on `Request`.", url)}pub extend Request with ToRequestInfo::{to_request_info}\n\n",
      )
      emit_raw_witness(
        buf, "RawHeadersInit", "Opaque JS witness produced by `ToHeadersInit`.",
        url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `HeadersInit` (`Headers`, key-value pairs, `HeadersInit`).", url)}pub(open) trait ToHeadersInit {\n  to_headers_init(Self) -> RawHeadersInit\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper for optional `HeadersInit` parameters.", url)}pub(all) enum HeadersInit {\n  Headers(Headers)\n  Pairs(Array[(String, String)])\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToHeadersInit` value as `HeadersInit`.", url)}pub fn[T : ToHeadersInit] HeadersInit::from(v : T) -> HeadersInit {\n  Raw(v.to_headers_init().as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`Headers` implements `ToHeadersInit`.", url)}pub impl ToHeadersInit for Headers with to_headers_init(self : Headers) {\n  raw_headers_init_from_any(self.as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Expose `ToHeadersInit` method on `Headers`.", url)}pub extend Headers with ToHeadersInit::{to_headers_init}\n\n",
      )
      buf.write_string(
        "\{doc_block("`Array[(String, String)]` implements `ToHeadersInit`.", url)}pub impl ToHeadersInit for Array[(String, String)] with to_headers_init(self : Array[(String, String)]) {\n  let entries : Array[(String, @JsRuntime.Any)] = []\n  for kv in self {\n    entries.push((kv.0, @JsRuntime.any(kv.1)))\n  }\n  raw_headers_init_from_any(@JsRuntime.from_entries(entries))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`ArrayView[(String, String)]` implements `ToHeadersInit`.", url)}pub impl ToHeadersInit for ArrayView[(String, String)] with to_headers_init(self : ArrayView[(String, String)]) {\n  let entries : Array[(String, @JsRuntime.Any)] = []\n  for kv in self {\n    entries.push((kv.0, @JsRuntime.any(kv.1)))\n  }\n  raw_headers_init_from_any(@JsRuntime.from_entries(entries))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`HeadersInit` implements `ToHeadersInit`.", url)}pub impl ToHeadersInit for HeadersInit with to_headers_init(self : HeadersInit) {\n  raw_headers_init_from_any(match self {\n    Headers(h) => h.as_any()\n    Pairs(ps) => {\n      let entries : Array[(String, @JsRuntime.Any)] = []\n      for kv in ps {\n        entries.push((kv.0, @JsRuntime.any(kv.1)))\n      }\n      @JsRuntime.from_entries(entries)\n    }\n    Raw(a) => a\n  })\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Expose `ToHeadersInit` method on `HeadersInit`.", url)}pub extend HeadersInit with ToHeadersInit::{to_headers_init}\n\n",
      )
      emit_raw_witness(
        buf, "RawBodyInit", "Opaque JS witness produced by `ToBodyInit`.", url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `BodyInit` (`String`, `Bytes`, `Blob`, `File`, `FormData`, `URLSearchParams`, `ReadableStream`).", url)}pub(open) trait ToBodyInit {\n  to_body_init(Self) -> RawBodyInit\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper for optional `BodyInit` parameters.", url)}pub(all) enum BodyInit {\n  Text(String)\n  Bytes(Bytes)\n  Blob(@Blob.Blob)\n  File(@Blob.File)\n  FormData(FormData)\n  Params(@Url.URLSearchParams)\n  Stream(@Streams.ReadableStream)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToBodyInit` value as `BodyInit`.", url)}pub fn[T : ToBodyInit] BodyInit::from(v : T) -> BodyInit {\n  Raw(v.to_body_init().as_any())\n}\n\n",
      )
      for
        pair in [
          ("String", "@JsRuntime.any(self)", false),
          ("Bytes", "@JsRuntime.any(self)", false),
          ("@Blob.Blob", "self.as_any()", false),
          ("@Blob.File", "self.as_any()", false),
          ("FormData", "self.as_any()", true),
          ("@Url.URLSearchParams", "self.as_any()", false),
          ("@Streams.ReadableStream", "self.as_any()", false),
          (
            "BodyInit", "match self {\n    Text(s) => @JsRuntime.any(s)\n    Bytes(b) => @JsRuntime.any(b)\n    Blob(b) => b.as_any()\n    File(f) => f.as_any()\n    FormData(fd) => fd.as_any()\n    Params(p) => p.as_any()\n    Stream(s) => s.as_any()\n    Raw(a) => a\n  }",
            true,
          ),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToBodyInit`.", url)}pub impl ToBodyInit for \{ty} with to_body_init(self : \{ty}) {\n  raw_body_init_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToBodyInit` method on `\{ty}`.", url)}pub extend \{ty} with ToBodyInit::{to_body_init}\n\n",
          )
        }
      }
      buf.write_string(
        "\{doc_block("Value returned by `FormData` (`String` or `@Blob.File`).", url)}#external\npub type FormDataEntry\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `FormDataEntry` as `@JsRuntime.Any`.", url)}pub fn FormDataEntry::as_any(self : FormDataEntry) -> @JsRuntime.Any = \"%identity\"\n\n",
      )
      buf.write_string(
        "\{doc_block("`FormDataEntry` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for FormDataEntry with as_any(self : FormDataEntry) {\n  self.as_any()\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `Some(file)` when this entry is a `@Blob.File`.", url)}pub fn FormDataEntry::as_file(self : FormDataEntry) -> @Blob.File? {\n  @Blob.File::cast(self.as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `true` when this entry is a `@Blob.File`.", url)}pub fn FormDataEntry::is_file(self : FormDataEntry) -> Bool {\n  self.as_file() is Some(_)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `Some(text)` when this entry is a `String`.", url)}pub fn FormDataEntry::as_text(self : FormDataEntry) -> String? {\n  if @JsRuntime.js_typeof(self.as_any()) == \"string\" {\n    Some(@JsRuntime.from_any(self.as_any()))\n  } else {\n    None\n  }\n}\n\n",
      )
    }
    "Blob" => {
      emit_raw_witness(
        buf, "RawBlobPart", "Opaque JS witness produced by `ToBlobPart`.", url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `BlobPart` (`String`, `Bytes`, `FixedArray[Byte]`, `Blob`, `File`).", url)}pub(open) trait ToBlobPart {\n  to_blob_part(Self) -> RawBlobPart\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper for optional `BlobPart` parameters.", url)}pub(all) enum BlobPart {\n  Text(String)\n  Bytes(Bytes)\n  Blob(Blob)\n  File(File)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToBlobPart` value as `BlobPart`.", url)}pub fn[T : ToBlobPart] BlobPart::from(v : T) -> BlobPart {\n  Raw(v.to_blob_part().as_any())\n}\n\n",
      )
      for
        pair in [
          ("String", "@JsRuntime.any(self)", false),
          ("Bytes", "@JsRuntime.any(self)", false),
          ("FixedArray[Byte]", "@JsRuntime.any(self)", false),
          ("Blob", "self.as_any()", true),
          ("File", "self.as_any()", true),
          (
            "BlobPart", "match self {\n    Text(s) => @JsRuntime.any(s)\n    Bytes(b) => @JsRuntime.any(b)\n    Blob(b) => b.as_any()\n    File(f) => f.as_any()\n    Raw(a) => a\n  }",
            true,
          ),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToBlobPart`.", url)}pub impl ToBlobPart for \{ty} with to_blob_part(self : \{ty}) {\n  raw_blob_part_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToBlobPart` method on `\{ty}`.", url)}pub extend \{ty} with ToBlobPart::{to_blob_part}\n\n",
          )
        }
      }
    }
    "Crypto" => {
      emit_raw_witness(
        buf, "RawAlgorithmIdentifier", "Opaque JS witness produced by `ToAlgorithmIdentifier`.",
        url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `AlgorithmIdentifier` (`String` or algorithm object).", url)}pub(open) trait ToAlgorithmIdentifier {\n  to_algorithm_identifier(Self) -> RawAlgorithmIdentifier\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper / escape hatch for WebCrypto `AlgorithmIdentifier` values.", url)}pub(all) enum AlgorithmIdentifier {\n  Name(String)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToAlgorithmIdentifier` value as `AlgorithmIdentifier`.", url)}pub fn[T : ToAlgorithmIdentifier] AlgorithmIdentifier::from(v : T) -> AlgorithmIdentifier {\n  Raw(v.to_algorithm_identifier().as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`String` implements `ToAlgorithmIdentifier`.", url)}pub impl ToAlgorithmIdentifier for String with to_algorithm_identifier(self : String) {\n  raw_algorithm_identifier_from_any(@JsRuntime.any(self))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`AlgorithmIdentifier` implements `ToAlgorithmIdentifier`.", url)}pub impl ToAlgorithmIdentifier for AlgorithmIdentifier with to_algorithm_identifier(self : AlgorithmIdentifier) {\n  raw_algorithm_identifier_from_any(match self {\n    Name(s) => @JsRuntime.any(s)\n    Raw(a) => a\n  })\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Expose `ToAlgorithmIdentifier` method on `AlgorithmIdentifier`.", url)}pub extend AlgorithmIdentifier with ToAlgorithmIdentifier::{to_algorithm_identifier}\n\n",
      )
      buf.write_string(
        "\{doc_block("Result of `SubtleCrypto.generateKey()` (`CryptoKey` or `CryptoKeyPair`).", url)}#external\npub type GeneratedKey\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `GeneratedKey` as `@JsRuntime.Any`.", url)}pub fn GeneratedKey::as_any(self : GeneratedKey) -> @JsRuntime.Any = \"%identity\"\n\n",
      )
      buf.write_string(
        "\{doc_block("`GeneratedKey` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for GeneratedKey with as_any(self : GeneratedKey) {\n  self.as_any()\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `true` when this generated result is a `CryptoKeyPair`.", url)}pub fn GeneratedKey::is_key_pair(self : GeneratedKey) -> Bool {\n  let raw = self.as_any()\n  @JsRuntime.is_object(raw) && raw.has_prop(\"publicKey\")\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Extract the `CryptoKey` when `is_key_pair()` is `false`.", url)}pub fn GeneratedKey::as_key(self : GeneratedKey) -> CryptoKey? {\n  if self.is_key_pair() { None } else { Some(@JsRuntime.from_any(self.as_any())) }\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Extract the `CryptoKeyPair` when `is_key_pair()` is `true`.", url)}pub fn GeneratedKey::as_pair(self : GeneratedKey) -> CryptoKeyPair? {\n  if self.is_key_pair() { Some(@JsRuntime.from_any(self.as_any())) } else { None }\n}\n\n",
      )
    }
    "ArrayBuffer" => {
      emit_raw_witness(
        buf, "RawBufferSource", "Opaque JS witness produced by `ToBufferSource`.",
        url, false,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `BufferSource` (`Bytes`, `ArrayBuffer`, `DataView`, TypedArrays).", url)}pub(open) trait ToBufferSource {\n  to_buffer_source(Self) -> RawBufferSource\n}\n\n",
      )
      for
        pair in [
          ("Bytes", "@JsRuntime.any(self)", false),
          ("FixedArray[Byte]", "@JsRuntime.any(self)", false),
          ("ArrayBuffer", "self.as_any()", true),
          ("SharedArrayBuffer", "self.as_any()", true),
          ("DataView", "self.as_any()", true),
          ("Int8Array", "self.as_any()", true),
          ("Uint8ClampedArray", "self.as_any()", true),
          ("Int16Array", "self.as_any()", true),
          ("Uint16Array", "self.as_any()", true),
          ("Int32Array", "self.as_any()", true),
          ("Uint32Array", "self.as_any()", true),
          ("Float32Array", "self.as_any()", true),
          ("Float64Array", "self.as_any()", true),
          ("BigInt64Array", "self.as_any()", true),
          ("BigUint64Array", "self.as_any()", true),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToBufferSource`.", url)}pub impl ToBufferSource for \{ty} with to_buffer_source(self : \{ty}) {\n  raw_buffer_source_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToBufferSource` method on `\{ty}`.", url)}pub extend \{ty} with ToBufferSource::{to_buffer_source}\n\n",
          )
        }
      }
    }
    "Url" => {
      emit_raw_witness(
        buf, "RawURLPatternInput", "Opaque JS witness produced by `ToURLPatternInput`.",
        url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as `URLPatternInput` (`String` or `URLPatternInit`).", url)}pub(open) trait ToURLPatternInput {\n  to_url_pattern_input(Self) -> RawURLPatternInput\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper for optional `URLPatternInput` parameters.", url)}pub(all) enum URLPatternInput {\n  Pattern(String)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToURLPatternInput` value as `URLPatternInput`.", url)}pub fn[T : ToURLPatternInput] URLPatternInput::from(v : T) -> URLPatternInput {\n  Raw(v.to_url_pattern_input().as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`String` implements `ToURLPatternInput`.", url)}pub impl ToURLPatternInput for String with to_url_pattern_input(self : String) {\n  raw_url_pattern_input_from_any(@JsRuntime.any(self))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`URLPatternInput` implements `ToURLPatternInput`.", url)}pub impl ToURLPatternInput for URLPatternInput with to_url_pattern_input(self : URLPatternInput) {\n  raw_url_pattern_input_from_any(match self {\n    Pattern(s) => @JsRuntime.any(s)\n    Raw(a) => a\n  })\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Expose `ToURLPatternInput` method on `URLPatternInput`.", url)}pub extend URLPatternInput with ToURLPatternInput::{to_url_pattern_input}\n\n",
      )
    }
    "Dom" => {
      emit_raw_witness(
        buf, "RawDomNode", "Opaque JS witness produced by `ToDomNode`.", url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as DOM child nodes (`String`, `Node`, `Element`, etc.).", url)}pub(open) trait ToDomNode {\n  to_dom_node(Self) -> RawDomNode\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper for mixed DOM child node arguments.", url)}pub(all) enum DomNodeArg {\n  Text(String)\n  Node(Node)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToDomNode` value as `DomNodeArg`.", url)}pub fn[T : ToDomNode] DomNodeArg::from(v : T) -> DomNodeArg {\n  Raw(v.to_dom_node().as_any())\n}\n\n",
      )
      for
        pair in [
          ("String", "@JsRuntime.any(self)", false),
          ("Node", "self.as_any()", true),
          ("Element", "self.as_any()", true),
          ("Text", "self.as_any()", true),
          ("Comment", "self.as_any()", true),
          ("DocumentFragment", "self.as_any()", true),
          ("Document", "self.as_any()", true),
          (
            "DomNodeArg", "match self {\n    Text(s) => @JsRuntime.any(s)\n    Node(n) => n.as_any()\n    Raw(a) => a\n  }",
            true,
          ),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToDomNode`.", url)}pub impl ToDomNode for \{ty} with to_dom_node(self : \{ty}) {\n  raw_dom_node_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToDomNode` method on `\{ty}`.", url)}pub extend \{ty} with ToDomNode::{to_dom_node}\n\n",
          )
        }
      }
    }
    "Event" => {
      buf.write_string(
        "\{doc_block("Typed handle for a DOM `EventListener` callback or `{ handleEvent }` object.", url)}#external\npub type EventListener\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `EventListener` as an untyped `@JsRuntime.Any`.", url)}pub fn EventListener::as_any(self : EventListener) -> @JsRuntime.Any = \"%identity\"\n\n",
      )
      buf.write_string(
        "\{doc_block("`EventListener` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for EventListener with as_any(self : EventListener) {\n  self.as_any()\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap a typed `(Event) -> Unit` closure as an `EventListener`.", url)}pub fn EventListener::from_fn(handler : (Event) -> Unit) -> EventListener {\n  @JsRuntime.from_any(@JsRuntime.from_fn1(handler))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap a zero-argument `() -> Unit` closure as an `EventListener`.", url)}pub fn EventListener::from_fn0(handler : () -> Unit) -> EventListener {\n  @JsRuntime.from_any(@JsRuntime.from_fn0(handler))\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap a raw JS callable or `{ handleEvent }` object as an `EventListener`.", url)}pub fn EventListener::from_raw(raw : @JsRuntime.Any) -> EventListener = \"%identity\"\n\n",
      )
    }
    "Permissions" => {
      buf.write_string(
        "\{doc_block("Opaque handle to a JavaScript `Permissions` object (`navigator.permissions`).", url)}#external\npub type Permissions\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `Permissions` handle as an untyped `@JsRuntime.Any`.", url)}pub fn Permissions::as_any(self : Permissions) -> @JsRuntime.Any = \"%identity\"\n\n",
      )
      buf.write_string(
        "\{doc_block("`Permissions` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for Permissions with as_any(self : Permissions) {\n  self.as_any()\n}\n\n",
      )
      buf.write_string(
        "///|\nextern \"js\" fn permissions_permissions_cast(v : @JsRuntime.Any) -> Bool =\n  #| (v) => { try { const C = globalThis.Permissions; return typeof C === \"function\" && v instanceof C; } catch (_) { return false; } }\n\n",
      )
      buf.write_string(
        "\{doc_block("Checked downcast: `Some` when the value is `instanceof Permissions` (`None` on hosts without it).", url)}pub fn[S : @JsRuntime.JsValue] Permissions::cast(value : S) -> Permissions? {\n  let raw = value.as_any()\n  if permissions_permissions_cast(raw) {\n    Some(@JsRuntime.from_any(raw))\n  } else {\n    None\n  }\n}\n\n",
      )
      buf.write_string(
        "///|\nextern \"js\" fn permissions_permissions_method_query(permissions_self : Permissions, name : @JsRuntime.Any) -> @JsRuntime.Promise[PermissionStatus] =\n  #| (permissions_self, name) => permissions_self.query({ name })\n\n",
      )
      buf.write_string(
        "\{doc_block("Calls `Permissions.prototype.query({ name })`.", url)}pub async fn Permissions::query(self : Permissions, name~ : String) -> PermissionStatus raise @JsRuntime.JsError {\n  @JsRuntime.try_promise(fn() { permissions_permissions_method_query(self, @JsRuntime.any(name)) }).wait()\n}\n\n",
      )
    }
    "NodeStream" => {
      emit_raw_witness(
        buf, "RawStreamChunk", "Opaque JS witness produced by `ToStreamChunk`.",
        url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as a Node stream chunk (`String`, `Bytes`, `FixedArray[Byte]`, `StreamChunk`).", url)}pub(open) trait ToStreamChunk {\n  to_stream_chunk(Self) -> RawStreamChunk\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Typed handle for a Node stream chunk (`String`, `Buffer`/`Uint8Array`, or object-mode value).", url)}#external\npub type StreamChunk\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `StreamChunk` as an untyped `@JsRuntime.Any`.", url)}pub fn StreamChunk::as_any(self : StreamChunk) -> @JsRuntime.Any = \"%identity\"\n\n",
      )
      buf.write_string(
        "\{doc_block("`StreamChunk` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for StreamChunk with as_any(self : StreamChunk) {\n  self.as_any()\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToStreamChunk` value as a `StreamChunk`.", url)}pub fn[T : ToStreamChunk] StreamChunk::from(v : T) -> StreamChunk {\n  @JsRuntime.from_any(v.to_stream_chunk().as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `true` when this chunk is a JS `string`.", url)}pub fn StreamChunk::is_text(self : StreamChunk) -> Bool {\n  @JsRuntime.js_typeof(self.as_any()) == \"string\"\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `true` when this chunk is a `Uint8Array` / Node `Buffer`.", url)}pub fn StreamChunk::is_bytes(self : StreamChunk) -> Bool {\n  @JsRuntime.js_instanceof(self.as_any(), @JsRuntime.global_this()[\"Uint8Array\"])\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `Some(text)` when this chunk is a JS `string`.", url)}pub fn StreamChunk::as_text(self : StreamChunk) -> String? {\n  if self.is_text() {\n    Some(@JsRuntime.from_any(self.as_any()))\n  } else {\n    None\n  }\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Decode this chunk (`Buffer`, `Uint8Array`, or UTF-8 `string`) as `Bytes`.", url)}pub fn StreamChunk::as_bytes(self : StreamChunk) -> Bytes {\n  @JsRuntime.bytes_from_chunk(self.as_any())\n}\n\n",
      )
      for
        pair in [
          ("String", "@JsRuntime.any(self)", false),
          ("Bytes", "@JsRuntime.bytes_to_uint8_array(self)", false),
          ("FixedArray[Byte]", "@JsRuntime.any(self)", false),
          ("StreamChunk", "self.as_any()", true),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToStreamChunk`.", url)}pub impl ToStreamChunk for \{ty} with to_stream_chunk(self : \{ty}) {\n  raw_stream_chunk_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToStreamChunk` method on `\{ty}`.", url)}pub extend \{ty} with ToStreamChunk::{to_stream_chunk}\n\n",
          )
        }
      }
      emit_raw_witness(
        buf, "RawStreamListener", "Opaque JS witness produced by `StreamListener`.",
        url, false,
      )
      buf.write_string(
        "\{doc_block("Typed listener passed to Node stream `on(event, listener)`.", url)}pub(all) enum StreamListener {\n  Chunk((StreamChunk) -> Unit)\n  Unit(() -> Unit)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Convert this `StreamListener` into its JS callback witness.", url)}pub fn StreamListener::to_stream_listener(self : StreamListener) -> RawStreamListener {\n  raw_stream_listener_from_any(match self {\n    Chunk(f) => @JsRuntime.from_fn1(f)\n    Unit(f) => @JsRuntime.from_fn0(f)\n    Raw(a) => a\n  })\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `StreamListener` as an untyped `@JsRuntime.Any`.", url)}pub fn StreamListener::as_any(self : StreamListener) -> @JsRuntime.Any {\n  match self {\n    Chunk(f) => @JsRuntime.from_fn1(f)\n    Unit(f) => @JsRuntime.from_fn0(f)\n    Raw(a) => a\n  }\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("`StreamListener` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for StreamListener with as_any(self : StreamListener) {\n  self.as_any()\n}\n\n",
      )
    }
    "IndexedDB" => {
      emit_raw_witness(
        buf, "RawIDBKey", "Opaque JS witness produced by `ToIDBKey`.", url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as an IndexedDB valid key (`String`, `Int`, `Double`, `Bytes`, `IDBKey`).", url)}pub(open) trait ToIDBKey {\n  to_idb_key(Self) -> RawIDBKey\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Typed handle for an IndexedDB key (`String`, number, `Bytes`, `Date`, or key array).", url)}#external\npub type IDBKey\n\n",
      )
      buf.write_string(
        "\{doc_block("View this `IDBKey` as an untyped `@JsRuntime.Any`.", url)}pub fn IDBKey::as_any(self : IDBKey) -> @JsRuntime.Any = \"%identity\"\n\n",
      )
      buf.write_string(
        "\{doc_block("`IDBKey` implements `@JsRuntime.JsValue`.", url)}pub impl @JsRuntime.JsValue for IDBKey with as_any(self : IDBKey) {\n  self.as_any()\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToIDBKey` value as an `IDBKey`.", url)}pub fn[T : ToIDBKey] IDBKey::from(v : T) -> IDBKey {\n  @JsRuntime.from_any(v.to_idb_key().as_any())\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `Some(text)` when this key is a `String`.", url)}pub fn IDBKey::as_string(self : IDBKey) -> String? {\n  if @JsRuntime.js_typeof(self.as_any()) == \"string\" {\n    Some(@JsRuntime.from_any(self.as_any()))\n  } else {\n    None\n  }\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `Some(num)` when this key is a JS `number`.", url)}pub fn IDBKey::as_number(self : IDBKey) -> Double? {\n  if @JsRuntime.js_typeof(self.as_any()) == \"number\" {\n    Some(@JsRuntime.from_any(self.as_any()))\n  } else {\n    None\n  }\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Return `Some(bytes)` when this key is an `ArrayBuffer` or `Uint8Array`.", url)}pub fn IDBKey::as_bytes(self : IDBKey) -> Bytes? {\n  Some(@JsRuntime.bytes_from_array_buffer(self.as_any())) catch {\n    _ =>\n      Some(@JsRuntime.bytes_from_uint8_array(self.as_any())) catch {\n        _ => None\n      }\n  }\n}\n\n",
      )
      for
        pair in [
          ("String", "@JsRuntime.any(self)", false),
          ("Int", "@JsRuntime.any(self)", false),
          ("Double", "@JsRuntime.any(self)", false),
          ("Bytes", "@JsRuntime.bytes_to_uint8_array(self)", false),
          ("IDBKey", "self.as_any()", true),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToIDBKey`.", url)}pub impl ToIDBKey for \{ty} with to_idb_key(self : \{ty}) {\n  raw_idb_key_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToIDBKey` method on `\{ty}`.", url)}pub extend \{ty} with ToIDBKey::{to_idb_key}\n\n",
          )
        }
      }
      emit_raw_witness(
        buf, "RawIDBQuery", "Opaque JS witness produced by `ToIDBQuery`.", url, true,
      )
      buf.write_string(
        "\{doc_block("Values accepted as an IndexedDB query (`IDBKey`, `IDBKeyRange`, `String`, `Int`, `Double`, `Bytes`, `IDBQuery`).", url)}pub(open) trait ToIDBQuery {\n  to_idb_query(Self) -> RawIDBQuery\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Concrete wrapper for optional IndexedDB query parameters.", url)}pub(all) enum IDBQuery {\n  Key(IDBKey)\n  Range(IDBKeyRange)\n  Text(String)\n  Number(Double)\n  Raw(@JsRuntime.Any)\n}\n\n",
      )
      buf.write_string(
        "\{doc_block("Wrap any `ToIDBQuery` value as an `IDBQuery`.", url)}pub fn[T : ToIDBQuery] IDBQuery::from(v : T) -> IDBQuery {\n  Raw(v.to_idb_query().as_any())\n}\n\n",
      )
      for
        pair in [
          ("String", "@JsRuntime.any(self)", false),
          ("Int", "@JsRuntime.any(self)", false),
          ("Double", "@JsRuntime.any(self)", false),
          ("Bytes", "@JsRuntime.bytes_to_uint8_array(self)", false),
          ("IDBKey", "self.as_any()", true),
          ("IDBKeyRange", "self.as_any()", true),
          (
            "IDBQuery", "match self {\n    Key(k) => k.as_any()\n    Range(r) => r.as_any()\n    Text(s) => @JsRuntime.any(s)\n    Number(n) => @JsRuntime.any(n)\n    Raw(a) => a\n  }",
            true,
          ),
        ] {
        let (ty, expr, is_local) = pair
        buf.write_string(
          "\{doc_block("`\{ty}` implements `ToIDBQuery`.", url)}pub impl ToIDBQuery for \{ty} with to_idb_query(self : \{ty}) {\n  raw_idb_query_from_any(\{expr})\n}\n\n",
        )
        if is_local {
          buf.write_string(
            "\{doc_block("Expose `ToIDBQuery` method on `\{ty}`.", url)}pub extend \{ty} with ToIDBQuery::{to_idb_query}\n\n",
          )
        }
      }
    }
    _ => ()
  }
}

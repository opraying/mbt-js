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
    "require(\"\{js_mod}\").\{js_host_name(iface)}"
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
fn emit_iface_type(buf : StringBuilder, iface : IrIface) -> Unit {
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
  let v = as_pub_ty(mbt_return_type(mem.ret))
  if v.contains("FixedArray") || v.contains("Array[") || v == "Bytes" || v == "Int64" {
    emit_skip_comment(buf, iface.name, mem.name, "iterable element needs coercion")
    return
  }
  let url = iface_docs_url(iface)
  if mem.params.length() == 1 {
    let k = as_pub_ty(mbt_type_for_param(mem.params[0].ty))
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

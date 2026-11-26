///|
/// Intermediate representation between Web IDL / ECMA IR and MoonBit emission.

///|
pub(all) struct IrType {
  mbt : String
  nullable : Bool
  skip_reason : String
}

///|
pub fn ir_ok(mbt : String, nullable : Bool) -> IrType {
  { mbt, nullable, skip_reason: "", }
}

///|
pub fn ir_skip(reason : String) -> IrType {
  { mbt: "", nullable: false, skip_reason: reason, }
}

///|
pub fn IrType::ir_skipped(self : IrType) -> Bool {
  self.skip_reason != ""
}

///|
pub(all) struct IrParam {
  name : String
  ty : IrType
  optional : Bool
  variadic : Bool
  js_prop : String
  dict_group : Int32
}

///|
pub fn ir_param(name : String, ty : IrType, optional : Bool) -> IrParam {
  { name, ty, optional, variadic: false, js_prop: "", dict_group: 0, }
}

///|
pub fn ir_variadic_param(name : String, ty : IrType) -> IrParam {
  { name, ty, optional: false, variadic: true, js_prop: "", dict_group: 0, }
}

///|
pub fn ir_dict_param(js_name : String, ty : IrType) -> IrParam {
  {
    name: escape_mbt_ident(js_name),
    ty,
    optional: true,
    variadic: false,
    js_prop: js_name,
    dict_group: 1,
  }
}

///|
pub fn ir_req_dict_param(js_name : String, ty : IrType) -> IrParam {
  {
    name: escape_mbt_ident(js_name),
    ty,
    optional: false,
    variadic: false,
    js_prop: js_name,
    dict_group: 1,
  }
}

///|
fn unique_param_name(base : String, used : Map[String, Bool]) -> String {
  if used.get(base) is None {
    used.set(base, true)
    return base
  }
  let mut i = 2
  while used.get("\{base}_\{i}") is Some(_) {
    i += 1
  }
  let n = "\{base}_\{i}"
  used.set(n, true)
  n
}

///|
/// MoonBit labels are snake_case (`blobParts` -> `blob_parts`; the JS
/// property name stays in `js_prop`). Colliding labels are suffixed.
pub fn uniquify_param_names(ps : Array[IrParam]) -> Array[IrParam] {
  let used : Map[String, Bool] = Map([])
  let out : Array[IrParam] = []
  for p in ps {
    let n = unique_param_name(to_snake_case(p.name), used)
    out.push({
      name: n,
      ty: p.ty,
      optional: p.optional,
      variadic: p.variadic,
      js_prop: p.js_prop,
      dict_group: p.dict_group,
    })
  }
  out
}

///|
pub(all) enum IrMemberKind {
  Constructor
  Method
  StaticMethod
  Getter
  Setter
  Attribute
  Constant
  /// `iterable<V>` / `setlike<V>` (no params) or `iterable<K, V>` /
  /// `maplike<K, V>` (`params[0]` carries K); `ret` carries V.
  Iterable
  IndexedGetter
}

///|
pub(all) struct IrMember {
  kind : IrMemberKind
  name : String
  params : Array[IrParam]
  ret : IrType
  read_only : Bool
  skip_reason : String
}

///|
pub fn member_skipped(m : IrMember) -> Bool {
  if m.skip_reason != "" {
    return true
  }
  match m.kind {
    Getter | Setter | Attribute | Constant => m.ret.ir_skipped()
    Method | StaticMethod | Constructor | Iterable | IndexedGetter =>
      m.ret.ir_skipped() || has_skipped_param(m.params)
  }
}

///|
fn has_skipped_param(ps : Array[IrParam]) -> Bool {
  for p in ps {
    if p.ty.ir_skipped() {
      return true
    }
  }
  false
}

///|
pub(all) enum IrIfaceKind {
  Interface
  Namespace
  Mixin
  Global
}

///|
pub(all) struct IrIface {
  name : String
  kind : IrIfaceKind
  pkg : String
  inheritance : String
  members : Array[IrMember]
  docs_url : String
}

///|
pub(all) struct IrPackage {
  name : String
  ifaces : Array[IrIface]
  docs_url : String
}

///|
pub(all) struct IdlEnumDef {
  name : String
  values : Array[String]
  owner_pkg : String
}

///|
pub(all) struct TypedBagField {
  js_name : String
  mbt_name : String
  mbt_ty : String
  optional : Bool
}

///|
pub(all) struct TypedBagDef {
  name : String
  pkg : String
  docs_url : String
  fields : Array[TypedBagField]
}

///|
pub(all) struct IrWorld {
  ifaces : Map[String, IrIface]
}

///|
pub fn world_iface(w : IrWorld, name : String) -> IrIface? {
  w.ifaces.get(name)
}

///|
pub fn pkg_for_iface(w : IrWorld, name : String) -> String {
  match w.ifaces.get(name) {
    Some(i) => i.pkg
    None => ""
  }
}

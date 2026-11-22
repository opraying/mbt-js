///|
test "keys of object with a contains a" {
  let obj = @JsRuntime.from_entries([("a", @JsRuntime.any(1))])
  let names = @Object.Object::keys(obj)
  inspect(names.contains("a"), content="true")
}

///|
test "has_own true for a false for nope" {
  let obj = @JsRuntime.from_entries([("a", @JsRuntime.any(1))])
  assert_eq(@Object.Object::has_own(obj, "a"), true)
  assert_eq(@Object.Object::has_own(obj, "nope"), false)
}

///|
test "assign copies a property onto a target" {
  let target = @JsRuntime.new_object()
  let source = @JsRuntime.from_entries([("a", @JsRuntime.any(1))])
  ignore(@Object.Object::assign(target, source))
  assert_eq(@Object.Object::has_own(target, "a"), true)
  let n : Int = target.get("a").cast()
  assert_eq(n, 1)
}

///|
test "entries fromEntries freeze getPrototypeOf" {
  let obj = @JsRuntime.from_entries([("a", @JsRuntime.any(1))])
  let ents = @Object.Object::entries(obj)
  assert_eq(ents.length(), 1)
  let back = @Object.Object::from_entries(
    @JsRuntime.json_parse("[[\"a\",1]]"),
  )
  assert_eq(@Object.Object::has_own(back, "a"), true)
  let frozen = @Object.Object::freeze(obj)
  ignore(frozen)
  ignore(@Object.Object::get_prototype_of(obj))
  assert_eq(@Object.Object::is_frozen(frozen), true)
}

///|
test "seal isSealed isExtensible" {
  let obj = @JsRuntime.from_entries([("a", @JsRuntime.any(1))])
  assert_eq(@Object.Object::is_extensible(obj), true)
  let closed = @Object.Object::seal(obj)
  ignore(closed)
  assert_eq(@Object.Object::is_sealed(obj), true)
}

///|
test "create and getOwnPropertyNames" {
  let obj = @Object.Object::create(@JsRuntime.new_object())
  ignore(obj)
  let names = @Object.Object::get_own_property_names(
    @JsRuntime.from_entries([("a", @JsRuntime.any(1))]),
  )
  inspect(names.contains("a"), content="true")
}

///|
test "preventExtensions defineProperty" {
  let locked = @JsRuntime.new_object()
  ignore(@Object.Object::prevent_extensions(locked))
  let obj = @JsRuntime.new_object()
  ignore(
    @Object.Object::define_property(
      obj,
      "b",
      @JsRuntime.json_parse("{\"value\":1}"),
    ),
  )
  ignore(@Object.Object::get_own_property_descriptor(obj, "b"))
  inspect(@Object.Object::is_(obj, obj), content="true")
  ignore(@Object.Object::set_prototype_of(obj, @JsRuntime.null()))
}

///|
test "is_array and from convert to MoonBit Array" {
  assert_eq(@Array.is_array(@JsRuntime.new_array()), true)
  assert_eq(@Array.is_array(@JsRuntime.any(1)), false)
  let chars = @Array.from(@JsRuntime.any("xy"))
  assert_eq(chars.length(), 2)
  let s : String = chars[0].cast()
  assert_eq(s, "x")
}

///|
test "of join includes at slice on host arrays" {
  let js = @Array.of([@JsRuntime.any("a"), @JsRuntime.any("b")])
  assert_eq(js.length(), 2)
  let host = @JsRuntime.json_parse("[\"a\",\"b\",\"c\"]")
  assert_eq(@Array.join(host, sep=","), "a,b,c")
  assert_eq(@Array.includes(host, @JsRuntime.any("b")), true)
  let sliced = @Array.slice(host, 1, end=3)
  assert_eq(sliced.length(), 2)
}

///|
test "concat index_of push pop reverse map filter" {
  let host = @JsRuntime.json_parse("[1,2]")
  let cat = @Array.concat(host, @JsRuntime.json_parse("[3]"))
  assert_eq(cat.length(), 3)
  assert_eq(@Array.index_of(host, @JsRuntime.json_parse("2")), 1)
  ignore(@Array.push(host, @JsRuntime.any(9)))
  ignore(@Array.pop(host))
  ignore(@Array.reverse(host))
  let doubled = @Array.map(
    @JsRuntime.json_parse("[1,2]"),
    @JsRuntime.from_fn1(fn(x : @JsRuntime.Any) { x }),
  )
  assert_eq(doubled.length(), 2)
  let kept = @Array.filter(
    @JsRuntime.json_parse("[1,2]"),
    @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true }),
  )
  assert_eq(kept.length(), 2)
}

///|
test "find some every reduce sort splice shift unshift flat forEach lastIndexOf" {
  let host = @JsRuntime.json_parse("[1,2,3]")
  ignore(
    @Array.find(host, @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true })),
  )
  assert_eq(
    @Array.find_index(
      host,
      @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true }),
    ),
    0,
  )
  assert_eq(
    @Array.some(host, @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true })),
    true,
  )
  assert_eq(
    @Array.every(host, @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true })),
    true,
  )
  ignore(
    @Array.reduce(
      host,
      @JsRuntime.from_fn2(fn(a : @JsRuntime.Any, _b : @JsRuntime.Any) { a }),
    ),
  )
  ignore(@Array.sort(@JsRuntime.json_parse("[3,1,2]")))
  ignore(@Array.splice(@JsRuntime.json_parse("[1,2,3]"), 0, delete_count=1))
  let shiftable = @JsRuntime.json_parse("[1,2]")
  ignore(@Array.shift(shiftable))
  ignore(@Array.unshift(shiftable, @JsRuntime.any(0)))
  let nested = @JsRuntime.json_parse("[[1],[2]]")
  assert_eq(@Array.flat(nested).length(), 2)
  @Array.for_each(host, @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { () }))
  assert_eq(
    @Array.last_index_of(
      @JsRuntime.json_parse("[1,2,3]"),
      @JsRuntime.json_parse("3"),
    ),
    2,
  )
}

///|
test "toSorted toReversed with toSpliced" {
  let sorted = @Array.to_sorted(@JsRuntime.json_parse("[3,1,2]"))
  assert_eq(sorted.length(), 3)
  let rev = @Array.to_reversed(@JsRuntime.json_parse("[1,2]"))
  assert_eq(rev.length(), 2)
  let replaced = @Array.with_(
    @JsRuntime.json_parse("[1,2,3]"),
    1,
    @JsRuntime.any(9),
  )
  assert_eq(replaced.length(), 3)
  let spliced = @Array.to_spliced(
    @JsRuntime.json_parse("[1,2,3]"),
    1,
    delete_count=1,
  )
  assert_eq(spliced.length(), 2)
  ignore(@Array.fill(@JsRuntime.json_parse("[1,2]"), @JsRuntime.any(0)))
  ignore(@Array.copy_within(@JsRuntime.json_parse("[1,2,3]"), 0, 1))
  let mapped = @Array.flat_map(
    @JsRuntime.json_parse("[1]"),
    @JsRuntime.from_fn1(fn(x : @JsRuntime.Any) { x }),
  )
  assert_eq(mapped.length(), 1)
  ignore(
    @Array.find_last(
      @JsRuntime.json_parse("[1,2]"),
      @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true }),
    ),
  )
  assert_eq(
    @Array.find_last_index(
      @JsRuntime.json_parse("[1,2]"),
      @JsRuntime.from_fn1(fn(_x : @JsRuntime.Any) { true }),
    ),
    1,
  )
  ignore(
    @Array.reduce_right(
      @JsRuntime.json_parse("[1,2]"),
      @JsRuntime.from_fn2(fn(a : @JsRuntime.Any, _b : @JsRuntime.Any) { a }),
    ),
  )
}

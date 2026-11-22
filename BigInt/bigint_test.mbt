///|
test "as_int_n wraps at the given width" {
  assert_eq(@BigInt.as_int_n(8, 127N), 127N)
  assert_eq(@BigInt.as_int_n(8, 128N), -128N)
  assert_eq(@BigInt.as_uint_n(8, 256N), 0N)
  assert_eq(@BigInt.as_uint_n(8, 255N), 255N)
}

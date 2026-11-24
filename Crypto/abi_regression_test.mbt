///|
async test "Crypto ToAlgorithmIdentifier, ArrayView usages, and GeneratedKey pair/key" {
  let subtle = @Crypto.crypto().subtle()
  // ToAlgorithmIdentifier with String and Any, plus ArrayView usages slice
  let digest_str = subtle.digest("SHA-256", b"abc")
  assert_eq(digest_str.length(), 32)
  let algo_any = @JsRuntime.from_entries([("name", @JsRuntime.any("SHA-256"))])
  assert_eq(
    subtle.digest(@Crypto.AlgorithmIdentifier::Raw(algo_any), b"abc"),
    digest_str,
  )

  let usages : Array[String] = ["drop", "sign", "verify", "extra"]
  let ec_algo = @JsRuntime.from_entries([
    ("name", @JsRuntime.any("ECDSA")),
    ("namedCurve", @JsRuntime.any("P-256")),
  ])
  let gen : @Crypto.GeneratedKey = subtle.generate_key(
    @Crypto.AlgorithmIdentifier::Raw(ec_algo),
    true,
    usages[1:3],
  )
  assert_true(gen.is_key_pair())
  assert_true(gen.as_key() is None)
  let pair = gen.as_pair().unwrap()
  ignore(pair.public_key())
  ignore(pair.private_key())
}

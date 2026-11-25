///|
test "gzip_sync round trip" {
  let raw = b"hello-mbt-js"
  let z = @NodeZlib.gzip_sync(raw)
  let out = @NodeZlib.gunzip_sync(z)
  assert_eq(out, raw)
  let d = @NodeZlib.deflate_sync(raw)
  let inf = @NodeZlib.inflate_sync(d)
  assert_eq(inf, raw)
  let br = @NodeZlib.brotli_compress_sync(raw)
  let br_out = @NodeZlib.brotli_decompress_sync(br)
  assert_eq(br_out, raw)
  let zs = @NodeZlib.zstd_compress_sync(raw)
  let zs_out = @NodeZlib.zstd_decompress_sync(zs)
  assert_eq(zs_out, raw)
}

///|
async test "Streams CompressionStream and ReadableStreamReadResult typed roundtrip" {
  let cs = @Streams.CompressionStream::new(@Streams.CompressionFormat::Gzip)
  let ds = @Streams.DecompressionStream::new(@Streams.CompressionFormat::Gzip)
  let input = @Streams.ReadableStream::from_bytes(b"hello-streams-j4")
  let compressed = input.pipe_through(
    readable=cs.readable(),
    writable=cs.writable(),
  )
  let decompressed = compressed.pipe_through(
    readable=ds.readable(),
    writable=ds.writable(),
  )
  let reader = decompressed.get_reader()
  let out : Array[Byte] = []
  while true {
    let res : @Streams.ReadableStreamReadResult = reader.read()
    if res.done() {
      break
    }
    match res.value() {
      Some(v) => {
        let chunk : Bytes = v.cast()
        for b in chunk {
          out.push(b)
        }
      }
      None => ()
    }
  }
  assert_eq(Bytes::from_array(out[:]), b"hello-streams-j4")
}

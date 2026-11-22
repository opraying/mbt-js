///|
test "readable stream from skipped when missing" {
  let rs = @JsRuntime.global_this().get("ReadableStream")
  if @JsRuntime.is_undefined(rs) || @JsRuntime.is_undefined(rs.get("from")) {
    ()
  } else {
    ignore(@Streams.ReadableStream::from(@JsRuntime.json_parse("[1]")))
  }
}

///|
fn empty_readable() -> @Streams.ReadableStream raise @JsRuntime.JsError {
  @Streams.ReadableStream::new()
}

///|
fn identity_transform() -> @Streams.TransformStream raise @JsRuntime.JsError {
  @Streams.TransformStream::new()
}

///|
test "empty ReadableStream is unlocked" {
  let stream = empty_readable()
  assert_false(stream.locked())
}

///|
test "TransformStream readable and writable exist" {
  let transform = identity_transform()
  let readable = transform.readable()
  let writable = transform.writable()
  assert_false(readable.locked())
  assert_false(writable.locked())
}

///|
async test "get_reader read on empty stream" {
  let stream = empty_readable()
  let reader = stream.get_reader()
  ignore(reader.read())
}

///|
test "pipe_through transform" {
  let transform = identity_transform()
  let stream = empty_readable()
  ignore(
    stream.pipe_through(
      readable=transform.readable(),
      writable=transform.writable(),
    ),
  )
}

///|
test "queuing strategy constructors" {
  let count = @Streams.CountQueuingStrategy::new(high_water_mark=1.0)
  ignore(count.as_any())
  let bytes = @Streams.ByteLengthQueuingStrategy::new(
    high_water_mark=1.0,
  )
  ignore(bytes.as_any())
}

///|
test "tee cancel and writer" {
  let stream = empty_readable()
  ignore(stream.tee())
  let ws = @Streams.WritableStream::new()
  let writer = ws.get_writer()
  ignore(writer.desired_size())
  ignore(@Streams.ReadableStreamBYOBReader::release_lock)
  let _byob : @Streams.ReadableStreamBYOBReader? = None
}

///|
async test "cancel and writer write close" {
  let stream = empty_readable()
  stream.cancel()
  let ws = @Streams.WritableStream::new()
  let writer = ws.get_writer()
  try {
    writer.write(chunk=@JsRuntime.any("x"))
    writer.close()
  } catch {
    _ => {
      try {
        writer.release_lock()
      } catch {
        _ => ()
      }
    }
  }
}
///|
async test "ReadableStream::next drains chunks then None" {
  let src = @JsRuntime.json_parse("[1, 2, 3]")
  let stream = @Streams.ReadableStream::from(src)
  let got : Array[Int] = []
  while stream.next() is Some(v) {
    got.push(v.cast())
  }
  assert_eq(got, [1, 2, 3])
  assert_true(stream.locked())
}

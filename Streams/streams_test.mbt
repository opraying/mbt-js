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
async test "tee cancel and writer" {
  let stream = empty_readable()
  ignore(stream.tee())
  let ws = @Streams.WritableStream::new()
  let writer = ws.get_writer()
  assert_eq(writer.desired_size(), Some(1.0))
  ignore(writer.abort())
  assert_eq(writer.desired_size(), None)
  ignore(@Streams.ReadableStreamBYOBReader::release_lock)
  let _byob : @Streams.ReadableStreamBYOBReader? = None
}

///|
async test "ReadableStreamBYOBReader reads into FixedArray[Byte] and view is nullable" {
  let underlying = @JsRuntime.from_entries([
    ("type", @JsRuntime.any("bytes")),
    (
      "pull",
      @JsRuntime.from_fn1(fn(ctrl : @Streams.ReadableByteStreamController) {
        try {
          assert_true(ctrl.desired_size() is Some(_))
          match ctrl.byob_request() {
            Some(req) => {
              match req.view() {
                Some(v) => assert_true(v.length() >= 2)
                None => assert_true(false)
              }
              req.respond(2)
              // After respond(), req.view() is null -> None
              assert_true(req.view() is None)
            }
            None => ()
          }
          ctrl.close()
        } catch {
          _ => ()
        }
      }),
    ),
  ])
  let stream = @Streams.ReadableStream::new(underlying_source=underlying)
  let reader = @Streams.ReadableStreamBYOBReader::new(stream)
  let buf = FixedArray::make(4, b'\x00')
  let res = reader.read(buf)
  let done : Bool = res["done"].cast()
  assert_false(done)
  reader.release_lock()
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

///|
async test "ReadableStream from_bytes, next_bytes, collect_bytes" {
  let s1 = @Streams.ReadableStream::from_bytes(b"hello")
  assert_eq(s1.next_bytes(), Some(b"hello"))
  assert_eq(s1.next_bytes(), None)
  let s2 = @Streams.ReadableStream::from_bytes(b"stream-bytes")
  assert_eq(s2.collect_bytes(), b"stream-bytes")
}

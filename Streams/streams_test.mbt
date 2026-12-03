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
  let bytes = @Streams.ByteLengthQueuingStrategy::new(high_water_mark=1.0)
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
              req.respond(2.0)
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
  assert_false(res.done())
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
    _ => writer.release_lock() catch { _ => () }
  }
}

///|
async test "ReadableStream::next drains chunks then None" {
  let rs = @JsRuntime.global_this().get("ReadableStream")
  let stream = if !@JsRuntime.is_undefined(rs) &&
    !@JsRuntime.is_undefined(rs.get("from")) {
    let src = @JsRuntime.json_parse("[1, 2, 3]")
    @Streams.ReadableStream::from(src)
  } else {
    let underlying = @JsRuntime.from_entries([
      (
        "start",
        @JsRuntime.from_fn1(fn(
          ctrl : @Streams.ReadableStreamDefaultController,
        ) {
          try {
            ctrl.enqueue(chunk=@JsRuntime.any(1))
            ctrl.enqueue(chunk=@JsRuntime.any(2))
            ctrl.enqueue(chunk=@JsRuntime.any(3))
            ctrl.close()
          } catch {
            _ => ()
          }
        }),
      ),
    ])
    @Streams.ReadableStream::new(underlying_source=underlying)
  }
  let got : Array[Int32] = []
  while stream.next() is Some(v) {
    assert_true(stream.locked())
    got.push(v.cast())
  }
  assert_eq(got, [1, 2, 3])
  assert_false(stream.locked())
}

///|
async test "ReadableStream from_bytes, next_bytes, collect_bytes" {
  let s1 = @Streams.ReadableStream::from_bytes(b"hello")
  assert_eq(s1.next_bytes(), Some(b"hello"))
  assert_eq(s1.next_bytes(), None)
  let s2 = @Streams.ReadableStream::from_bytes(b"stream-bytes")
  assert_eq(s2.collect_bytes(), b"stream-bytes")
}

///|
fn stream_from_chunks(
  chunks : Array[Bytes],
) -> @Streams.ReadableStream raise @JsRuntime.JsError {
  let underlying = @JsRuntime.from_entries([
    (
      "start",
      @JsRuntime.from_fn1(fn(ctrl : @Streams.ReadableStreamDefaultController) {
        try {
          for chunk in chunks {
            ctrl.enqueue(chunk=@JsRuntime.bytes_to_uint8_array(chunk))
          }
          ctrl.close()
        } catch {
          _ => ()
        }
      }),
    ),
  ])
  @Streams.ReadableStream::new(underlying_source=underlying)
}

///|
async test "StreamReader read_all across multiple and empty chunks" {
  let stream = stream_from_chunks([b"hel", b"", b"lo ", b"world"])
  let reader = stream.to_binary_reader()
  assert_eq(reader.read_all(), b"hello world")
  assert_eq(reader.read(), None)
}

///|
async test "StreamReader read_exactly spans chunks and buffers remainder" {
  let stream = stream_from_chunks([b"ab", b"cdefgh", b"ij"])
  let reader = @Streams.StreamReader::new(stream)
  assert_eq(reader.read_exactly(3), b"abc")
  assert_eq(reader.read_exactly(4), b"defg")
  assert_eq(reader.read_exactly(3), b"hij")
  let eof_hit = try {
    ignore(reader.read_exactly(1))
    false
  } catch {
    @io.UnexpectedEof => true
    err => raise err
  }
  assert_true(eof_hit)
}

///|
async test "StreamReader read_until with and without delimiter across chunks" {
  let stream = stream_from_chunks([b"alpha-", b"-beta--ga", b"mma"])
  let reader = @Streams.StreamReader::new(stream)
  assert_eq(reader.read_until(b"--"), Some(b"alpha"))
  assert_eq(reader.read_until(b"--", include_delimiter=true), Some(b"beta--"))
  assert_eq(reader.read_until(b"--"), Some(b"gamma"))
  assert_eq(reader.read_until(b"--"), None)
}

///|
async test "StreamWriter write and write_reader on TransformStream" {
  let transform = @Streams.TransformStream::new()
  let mut got = b""
  @async.with_task_group(root => {
    root.spawn_bg(() => {
      let writer = transform.writable().to_binary_writer()
      let slice_src = b"xxhello-yy"
      writer.write(slice_src[2:8])
      writer.flush_partial_data()
      let src_reader = stream_from_chunks([b"wor", b"ld!"]).to_binary_reader()
      writer.write_reader(src_reader)
      writer.close()
    })
    root.spawn_bg(() => {
      let reader = transform.readable().to_binary_reader()
      got = reader.read_all()
    })
  })
  assert_eq(got, b"hello-world!")
}

///|
async test "StreamReader and StreamWriter interoperate with Utf8Reader and Utf8Writer" {
  let transform = @Streams.TransformStream::new()
  let mut text = ""
  @async.with_task_group(root => {
    root.spawn_bg(() => {
      let writer = transform.writable().to_binary_writer()
      @io.Utf8Writer(writer).write("line1\nline2")
      writer.close()
    })
    root.spawn_bg(() => {
      let reader = transform.readable().to_binary_reader()
      text = @io.Utf8Reader(reader).read_all()
    })
  })
  assert_eq(text, "line1\nline2")
}

///|
extern "js" fn test_freeze_object(obj : @JsRuntime.Any) -> Unit =
  #| (obj) => { Object.freeze(obj); }

///|
async test "ReadableStream::next works on frozen stream and releases lock on EOF and error" {
  let frozen = @Streams.ReadableStream::from_bytes(b"frozen-ok")
  test_freeze_object(frozen.as_any())
  assert_eq(frozen.next_bytes(), Some(b"frozen-ok"))
  assert_true(frozen.locked())
  assert_eq(frozen.next_bytes(), None)
  assert_false(frozen.locked())

  // Erroring stream must also release its lock and clean up the WeakMap entry
  let failing = @Streams.ReadableStream::new(
    underlying_source=@JsRuntime.from_entries([
      (
        "pull",
        @JsRuntime.from_fn1(fn(
          ctrl : @Streams.ReadableStreamDefaultController,
        ) {
          ctrl.error(e=@JsRuntime.any("boom")) catch {
            _ => ()
          }
        }),
      ),
    ]),
  )
  let failed = try {
    ignore(failing.next())
    false
  } catch {
    _ => true
  }
  assert_true(failed)
  assert_false(failing.locked())
}

///|
async test "StreamReader single-copy handles exact, large overflow, and ArrayBuffer chunks" {
  let stream = @Streams.ReadableStream::new(
    underlying_source=@JsRuntime.from_entries([
      (
        "start",
        @JsRuntime.from_fn1(fn(
          ctrl : @Streams.ReadableStreamDefaultController,
        ) {
          try {
            ctrl.enqueue(chunk=@JsRuntime.bytes_to_uint8_array(b"0123456789"))
            ctrl.enqueue(chunk=@JsRuntime.bytes_to_array_buffer(b"ABCD"))
            ctrl.close()
          } catch {
            _ => ()
          }
        }),
      ),
    ]),
  )
  let reader = stream.to_binary_reader()
  let buf = FixedArray::make(4, b'\x00')
  let n1 = reader.read_into(buf.mut_view())
  assert_eq(n1, 4)
  assert_eq(@JsRuntime.bytes_from_fixed_array(buf), b"0123")
  assert_eq(reader.read_exactly(6), b"456789")
  assert_eq(reader.read_all(), b"ABCD")
  assert_eq(reader.read(), None)
}

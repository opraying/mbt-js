///|
/// - **Overlay**: stdlib-traits
let default_readers : @JsRuntime.Any = @JsRuntime.weak_map_new()

///|
/// The next chunk of this stream, or `None` once it is done (S6: async
/// iteration). The first call takes the stream's default reader (locking the
/// stream, like `for await`) and later calls reuse it, releasing the lock on
/// EOF, error, or async cancellation.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read
pub async fn ReadableStream::next(
  self : ReadableStream,
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  let raw = self.as_any()
  let reader : ReadableStreamDefaultReader = match
    @JsRuntime.identity_option(@JsRuntime.weak_map_get(default_readers, raw)) {
    Some(r) => @JsRuntime.from_any(r)
    None => {
      let r = self.get_reader()
      @JsRuntime.weak_map_set(default_readers, raw, r.as_any())
      r
    }
  }
  let cleanup = fn() {
    ignore(@JsRuntime.weak_map_delete(default_readers, raw))
    reader.release_lock() catch {
      _ => ()
    }
  }
  errdefer cleanup()
  let res = reader.next()
  if res is None {
    cleanup()
  }
  res
}

///|
/// `read()` as an option: `Some(chunk)`, or `None` when the stream is done.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read
pub async fn ReadableStreamDefaultReader::next(
  self : ReadableStreamDefaultReader,
) -> @JsRuntime.Any? raise @JsRuntime.JsError {
  let r = self.read()
  if r.done() {
    None
  } else {
    Some(r.as_any()["value"])
  }
}

///|
/// Read the next chunk of this `ReadableStream` as `Bytes`, or `None` at EOF.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader/read
pub async fn ReadableStream::next_bytes(
  self : ReadableStream,
) -> Bytes? raise @JsRuntime.JsError {
  match self.next() {
    None => None
    Some(chunk) =>
      Some(
        @JsRuntime.bytes_from_uint8_array(chunk) catch {
          _ => @JsRuntime.bytes_from_array_buffer(chunk)
        },
      )
  }
}

///|
/// Drain all byte chunks from this `ReadableStream` into a single `Bytes`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStream
pub async fn ReadableStream::collect_bytes(
  self : ReadableStream,
) -> Bytes raise @JsRuntime.JsError {
  let chunks : Array[Bytes] = []
  while self.next_bytes() is Some(chunk) {
    chunks.push(chunk)
  }
  @JsRuntime.concat_bytes(chunks)
}

///|
/// Create a `ReadableStream` that yields `data` as a single `Uint8Array` chunk
/// and closes.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStream/ReadableStream
pub fn ReadableStream::from_bytes(
  data : Bytes,
) -> ReadableStream raise @JsRuntime.JsError {
  let underlying = @JsRuntime.from_entries([
    (
      "start",
      @JsRuntime.from_fn1(fn(ctrl : ReadableStreamDefaultController) {
        try {
          if data.length() > 0 {
            ctrl.enqueue(chunk=@JsRuntime.bytes_to_uint8_array(data))
          }
          ctrl.close()
        } catch {
          _ => ()
        }
      }),
    ),
  ])
  ReadableStream::new(underlying_source=underlying)
}

///|
/// `@io.BinaryReader` adapter over a Web `ReadableStream` /
/// `ReadableStreamDefaultReader`. Buffers partial `Uint8Array` chunks across
/// `raw_read_impl` calls and returns `0` on EOF.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/ReadableStreamDefaultReader
pub struct StreamReader {
  priv reader : ReadableStreamDefaultReader
  priv ctrl : @io.BinaryReaderController
  priv mut pending : Bytes
  priv mut pending_offset : Int32
  priv mut eof : Bool
}

///|
/// Acquire the stream's default reader and wrap it as an `@io.BinaryReader`.
pub fn StreamReader::new(
  stream : ReadableStream,
) -> StreamReader raise @JsRuntime.JsError {
  StreamReader::from_reader(stream.get_reader())
}

///|
/// Wrap an existing `ReadableStreamDefaultReader` as an `@io.BinaryReader`.
pub fn StreamReader::from_reader(
  reader : ReadableStreamDefaultReader,
) -> StreamReader {
  {
    reader,
    ctrl: @io.BinaryReaderController::BinaryReaderController(),
    pending: b"",
    pending_offset: 0,
    eof: false,
  }
}

///|
/// Acquire this `ReadableStream`'s default reader as an `@io.BinaryReader`.
pub fn ReadableStream::to_binary_reader(
  self : ReadableStream,
) -> StreamReader raise @JsRuntime.JsError {
  StreamReader::new(self)
}

///|
/// Access the underlying `ReadableStreamDefaultReader`.
pub fn StreamReader::reader(self : StreamReader) -> ReadableStreamDefaultReader {
  self.reader
}

///|
/// Release the lock on the underlying `ReadableStreamDefaultReader`.
pub fn StreamReader::release_lock(
  self : StreamReader,
) -> Unit raise @JsRuntime.JsError {
  self.reader.release_lock()
}

///|
/// Cancel the underlying `ReadableStreamDefaultReader`.
pub async fn StreamReader::cancel(
  self : StreamReader,
  reason? : @JsRuntime.Any,
) -> Unit raise @JsRuntime.JsError {
  self.reader.cancel(reason?)
}

///|
pub impl @io.BinaryReader for StreamReader

///|
impl @io.BinaryReaderImpl for StreamReader with fn name(_self) {
  "Streams.StreamReader"
}

///|
impl @io.BinaryReaderImpl for StreamReader with fn get_controller(self) {
  self.ctrl
}

///|
impl @io.BinaryReaderImpl for StreamReader with fn raw_read_impl(
  self,
  buf,
  offset~,
  max_len~,
) {
  guard max_len > 0 else { return 0 }
  let avail = self.pending.length() - self.pending_offset
  if avail > 0 {
    let n = if avail < max_len { avail } else { max_len }
    buf.blit_from_bytes(offset, self.pending, self.pending_offset, n)
    self.pending_offset += n
    if self.pending_offset >= self.pending.length() {
      self.pending = b""
      self.pending_offset = 0
    }
    return n
  }
  if self.eof {
    return 0
  }
  for ;; {
    match self.reader.next() {
      None => {
        self.eof = true
        return 0
      }
      Some(chunk_any) => {
        let total = @JsRuntime.blit_chunk_into_fixed_array(
          chunk_any, buf, offset, max_len,
        )
        if total == 0 {
          continue
        }
        let n = if total <= max_len { total } else { max_len }
        if n < total {
          self.pending = @JsRuntime.slice_chunk_tail(chunk_any, n)
          self.pending_offset = 0
        }
        return n
      }
    }
  }
}

///|
pub extend StreamReader with @io.BinaryReader::{
  read_into,
  read,
  read_at_least,
  peek,
  peek_at_least,
  read_exactly,
  drop_exactly,
  peek_exactly,
  read_all,
  drop_all,
  read_until,
  peek_until,
}

///|
/// `@io.BinaryWriter` adapter over a Web `WritableStream` /
/// `WritableStreamDefaultWriter`.
/// Docs: https://developer.mozilla.org/en-US/docs/Web/API/WritableStreamDefaultWriter
pub struct StreamWriter {
  priv writer : WritableStreamDefaultWriter
  priv ctrl : @io.BinaryWriterController
}

///|
/// Acquire the stream's default writer and wrap it as an `@io.BinaryWriter`.
pub fn StreamWriter::new(
  stream : WritableStream,
) -> StreamWriter raise @JsRuntime.JsError {
  StreamWriter::from_writer(stream.get_writer())
}

///|
/// Wrap an existing `WritableStreamDefaultWriter` as an `@io.BinaryWriter`.
pub fn StreamWriter::from_writer(
  writer : WritableStreamDefaultWriter,
) -> StreamWriter {
  { writer, ctrl: @io.BinaryWriterController::BinaryWriterController(), }
}

///|
/// Acquire this `WritableStream`'s default writer as an `@io.BinaryWriter`.
pub fn WritableStream::to_binary_writer(
  self : WritableStream,
) -> StreamWriter raise @JsRuntime.JsError {
  StreamWriter::new(self)
}

///|
/// Access the underlying `WritableStreamDefaultWriter`.
pub fn StreamWriter::writer(self : StreamWriter) -> WritableStreamDefaultWriter {
  self.writer
}

///|
/// Close the underlying `WritableStreamDefaultWriter`.
pub async fn StreamWriter::close(
  self : StreamWriter,
) -> Unit raise @JsRuntime.JsError {
  self.writer.close()
}

///|
/// Abort the underlying `WritableStreamDefaultWriter`.
pub async fn StreamWriter::abort(
  self : StreamWriter,
  reason? : @JsRuntime.Any,
) -> Unit raise @JsRuntime.JsError {
  self.writer.abort(reason?)
}

///|
/// Release the lock on the underlying `WritableStreamDefaultWriter`.
pub fn StreamWriter::release_lock(
  self : StreamWriter,
) -> Unit raise @JsRuntime.JsError {
  self.writer.release_lock()
}

///|
pub impl @io.BinaryWriter for StreamWriter

///|
impl @io.BinaryWriterImpl for StreamWriter with fn name(_self) {
  "Streams.StreamWriter"
}

///|
impl @io.BinaryWriterImpl for StreamWriter with fn get_controller(self) {
  self.ctrl
}

///|
impl @io.BinaryWriterImpl for StreamWriter with fn raw_write_impl(
  self,
  data,
  offset~,
  len~,
) {
  guard len > 0 else { return 0 }
  let chunk = @JsRuntime.bytes_view_to_uint8_array(data[offset:offset + len])
  self.writer.write(chunk~)
  len
}

///|
impl @io.BinaryWriterImpl for StreamWriter with fn flush_partial_data(self) {
  self.writer.ready()
}

///|
pub extend StreamWriter with @io.BinaryWriter::{
  write,
  write_reader,
  flush_partial_data,
}

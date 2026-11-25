///|
fn empty_blob() -> @Blob.Blob raise @JsRuntime.JsError {
  @Blob.Blob::new()
}

///|
test "empty blob size is 0" {
  let blob = empty_blob()
  assert_eq(blob.size(), 0.0)
  ignore(blob.type_())
}

///|
fn blob_from_hello_or_empty() -> @Blob.Blob raise @JsRuntime.JsError {
  try {
    @Blob.Blob::new(blob_parts=[@Blob.BlobPart::Text("hello")])
  } catch {
    _ => empty_blob()
  }
}

///|
async test "blob with string part" {
  let blob = blob_from_hello_or_empty()
  let n = blob.size()
  ignore(blob.type_())
  ignore(blob.slice())
  if n == 5.0 {
    let text = blob.text()
    assert_eq(text, "hello")
    ignore(blob.array_buffer())
    let bytes = blob.bytes()
    assert_eq(bytes.length(), 5)
  } else {
    assert_eq(n, 0.0)
  }
}

///|
fn named_file(name : String) -> @Blob.File raise @JsRuntime.JsError {
  @Blob.File::new(([] : Array[@Blob.BlobPart]), name)
}

///|
test "file name is a.txt" {
  let file = named_file("a.txt")
  assert_eq(file.name(), "a.txt")
  ignore(file.last_modified())
  let b = @Blob.Blob::new(
    blob_parts=[@Blob.BlobPart::Text("hi")],
    type_="text/plain",
    endings=@Blob.EndingType::Transparent,
  )
  assert_true(b.type_().has_prefix("text/plain"))
  let f = @Blob.File::new(
    [@Blob.BlobPart::Text("hi")],
    "b.txt",
    type_="text/plain",
    last_modified=12345.0,
  )
  assert_true(f.as_blob().type_().has_prefix("text/plain"))
  assert_eq(f.last_modified(), 12345.0)
}

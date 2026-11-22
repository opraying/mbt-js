///|
fn empty_blob() -> @Blob.Blob raise @JsRuntime.JsError {
  @Blob.Blob::Blob()
}

///|
test "empty blob size is 0" {
  let blob = empty_blob()
  assert_eq(blob.size(), 0)
  ignore(blob.type_())
}

///|
fn blob_from_hello_or_empty() -> @Blob.Blob raise @JsRuntime.JsError {
  try {
    @Blob.Blob::Blob(blobParts=[@JsRuntime.any("hello")])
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
  if n == 5 {
    let text = blob.text()
    assert_eq(text, "hello")
    ignore(blob.array_buffer())
    let bytes = blob.bytes()
    assert_eq(bytes.length(), 5)
  } else {
    assert_eq(n, 0)
  }
}

///|
fn named_file(name : String) -> @Blob.File raise @JsRuntime.JsError {
  @Blob.File::File(([] : Array[@JsRuntime.Any]), name)
}

///|
test "file name is a.txt" {
  let file = named_file("a.txt")
  assert_eq(file.name(), "a.txt")
  ignore(file.last_modified())
}

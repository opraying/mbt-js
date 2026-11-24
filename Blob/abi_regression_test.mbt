///|
test "File last_modified Double, Blob size arithmetic, EndingType, and ArrayView slice" {
  let ts = 1732400000000.0
  let parts : Array[@Blob.BlobPart] = [
    @Blob.BlobPart::Text("skip"),
    @Blob.BlobPart::Text("ab"),
    @Blob.BlobPart::Bytes(b"cde"),
    @Blob.BlobPart::Text("tail"),
  ]
  // ArrayView slice parts[1:3] -> "ab" + "cde" = 5 bytes
  let f = @Blob.File::new(
    parts[1:3],
    "slice.txt",
    type_="text/plain",
    endings=@Blob.EndingType::Native,
    last_modified=ts,
  )
  assert_eq(f.last_modified(), ts)
  assert_eq(f.as_blob().size(), 5.0)
  let b2 = @Blob.Blob::new(
    blob_parts=[@Blob.BlobPart::Text("1234")],
    endings=@Blob.EndingType::Transparent,
  )
  assert_eq(f.as_blob().size() + b2.size(), 9.0)
}

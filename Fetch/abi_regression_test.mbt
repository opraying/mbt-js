///|
async test "Fetch typed Headers, RequestMode, BodyInit, HeadersInit, and ArrayView slices" {
  let pairs : Array[(String, String)] = [
    ("x-drop", "0"),
    ("x-a", "1"),
    ("x-b", "2"),
    ("x-tail", "3"),
  ]
  let h_lit = @Fetch.Headers::from_pairs([("x-lit", "yes")])
  assert_eq(h_lit.get("x-lit"), Some("yes"))
  let h_slice = @Fetch.Headers::from_pairs(pairs[1:3])
  assert_eq(h_slice.get("x-drop"), None)
  assert_eq(h_slice.get("x-a"), Some("1"))
  assert_eq(h_slice.get("x-b"), Some("2"))
  assert_eq(h_slice.get("x-tail"), None)

  let req = @Fetch.Request::new(
    "https://example.com/typed",
    method_="POST",
    mode=@Fetch.RequestMode::Cors,
    headers=@Fetch.HeadersInit::from(h_slice),
    body=@Fetch.BodyInit::Text("payload"),
  )
  assert_eq(req.mode(), @Fetch.RequestMode::Cors)
  assert_eq(req.headers().get("x-a"), Some("1"))

  let res = @Fetch.Response::new(
    body=@Fetch.BodyInit::Text("resp-ok"),
    headers=@Fetch.HeadersInit::from([("x-res", "true")]),
    status=200,
  )
  assert_eq(res.headers().get("x-res"), Some("true"))

  let fetched = @Fetch.fetch("data:text/plain,hello-j4")
  assert_eq(fetched.text(), "hello-j4")
}

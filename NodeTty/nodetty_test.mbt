///|
test "isatty smoke" {
  try {
    ignore(@NodeTty.isatty(1))
    ignore(@NodeTty.isatty(0))
    ignore(@NodeTty.WriteStream::has_colors)
    ignore(@NodeTty.WriteStream::get_color_depth)
    ignore(@NodeTty.WriteStream::is_tty)
    ignore(@NodeTty.ReadStream::is_tty)
    let _r : @NodeTty.ReadStream? = None
    let _w : @NodeTty.WriteStream? = None
  } catch {
    _ => ()
  }
}

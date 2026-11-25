///|
fn ascii_lower_char(ch : Char) -> Char {
  let c = ch.to_int()
  if c >= 65 && c <= 90 {
    Int::unsafe_to_char(c + 32)
  } else {
    ch
  }
}

///|
fn ascii_lower_string(s : String) -> String {
  let out = StringBuilder()
  for ch in s {
    out.write_char(ascii_lower_char(ch))
  }
  out.to_string()
}

///|
fn is_ascii_upper(ch : Char) -> Bool {
  let c = ch.to_int()
  c >= 65 && c <= 90
}

///|
fn is_ascii_lower(ch : Char) -> Bool {
  let c = ch.to_int()
  c >= 97 && c <= 122
}

///|
fn is_ascii_digit(ch : Char) -> Bool {
  let c = ch.to_int()
  c >= 48 && c <= 57
}

///|
/// `NONE`, `CAPTURING_PHASE`, `INDEX_SIZE_ERR` — lowercase the whole token
/// instead of inserting an underscore before every capital.
fn is_screaming_snake(raw : String) -> Bool {
  let mut has_letter = false
  for ch in raw {
    let c = ch.to_int()
    if c >= 65 && c <= 90 {
      has_letter = true
    } else if c == 95 || (c >= 48 && c <= 57) {
      ()
    } else {
      return false
    }
  }
  has_letter
}

///|
pub fn to_snake_case(raw : String) -> String {
  if is_screaming_snake(raw) {
    return fix_known_snake(escape_mbt_ident(ascii_lower_string(raw)))
  }
  // Acronym runs stay one word: `ignoreBOM` -> `ignore_bom`, `baseURL` ->
  // `base_url`, `toISOString` -> `to_iso_string` (an upper-case letter starts
  // a word after a lower-case letter/digit, or before a lower-case letter).
  let out = StringBuilder()
  let mut prev_underscore = true
  let chars = raw.to_array()
  for i, ch in chars {
    if ch == '-' || ch == '_' || ch == ' ' || ch == '.' {
      if !prev_underscore {
        out.write_char('_')
        prev_underscore = true
      }
    } else {
      let c = ch.to_int()
      if c >= 65 && c <= 90 {
        let prev_digit = i > 0 && is_ascii_digit(chars[i - 1])
        let prev_lower = i > 0 && !is_ascii_upper(chars[i - 1]) && chars[i - 1] != '_' && !prev_digit
        let next_lower = i + 1 < chars.length() && is_ascii_lower(chars[i + 1])
        let prev_upper = i > 0 && is_ascii_upper(chars[i - 1])
        if !prev_underscore && (prev_lower || ((prev_upper || prev_digit) && next_lower)) {
          out.write_char('_')
        }
        out.write_char(ascii_lower_char(ch))
        prev_underscore = false
      } else {
        out.write_char(ch)
        prev_underscore = false
      }
    }
  }
  let mut s = out.to_string()
  while s.has_suffix("_") && s.length() > 1 {
    s = s[:s.length() - 1].to_owned()
  }
  let out = if s.is_empty() { "arg" } else { s }
  fix_known_snake(escape_mbt_ident(out))
}

///|
fn fix_known_snake(s : String) -> String {
  if s == "to_j_s_o_n" {
    "to_json"
  } else if s == "j_s_o_n" {
    "json"
  } else if s == "random_u_u_i_d" {
    "random_uuid"
  } else if s == "random_uui_dv7" || s == "random_u_u_i_dv7" {
    "random_uuid_v7"
  } else if s == "random_uui_dv5" || s == "random_u_u_i_dv5" {
    "random_uuid_v5"
  } else if s == "strip_type_script_types" {
    "strip_typescript_types"
  } else if s == "to_i_s_o_string" {
    "to_iso_string"
  } else if s == "to_u_t_c_string" {
    "to_utc_string"
  } else if s == "p_i" {
    "pi"
  } else if s == "m_e_t_h_o_d_s" {
    "methods"
  } else if s == "is_i_p" {
    "is_ip"
  } else if s == "create_object_u_r_l" {
    "create_object_url"
  } else if s == "revoke_object_u_r_l" {
    "revoke_object_url"
  } else if s == "script_u_r_l" {
    "script_url"
  } else if s == "j_s_tag" {
    "js_tag"
  } else if s == "is_t_t_y" {
    "is_tty"
  } else if s == "is_i_pv4" {
    "is_ipv4"
  } else if s == "is_i_pv6" {
    "is_ipv6"
  } else {
    s
  }
}

///|
pub fn escape_mbt_ident(raw : String) -> String {
  match raw {
    "type" | "ref" | "fn" | "priv" | "pub" | "async" | "await" | "raise" | "trait"
    | "assert" | "test" | "match" | "if" | "else" | "loop" | "break" | "continue"
    | "return" | "try" | "catch" | "struct" | "enum" | "let" | "mut" | "guard"
    |     "method" | "impl" | "with" | "as" | "is" | "not" | "and" | "or" | "for"
    | "in" | "self" | "extern" | "main" | "derive" | "where"
    | "defer" | "use" | "move" | "module" | "resume" | "constructor"
    | "errdefer" | "noraise" | "namespace" | "extend" | "using" | "package"
    | "import" | "readonly" | "operator" | "define" =>
      raw + "_"
    "delete" => "delete_"
    _ => raw
  }
}

///|
/// MoonBit type names must start with an uppercase letter. IDL namespaces
/// such as `console` become `Console`.
pub fn mbt_type_name(raw : String) -> String {
  if raw.is_empty() {
    return "T"
  }
  let c = raw[0].to_int()
  let name = if c >= 97 && c <= 122 {
    let up = Int::unsafe_to_char(c - 32)
    up.to_string() + raw[1:].to_owned()
  } else {
    raw
  }
  match name {
    "Error" => "ErrorObject"
    _ => name
  }
}

///|
fn ascii_upper_char(ch : Char) -> Char {
  let c = ch.to_int()
  if c >= 97 && c <= 122 {
    Int::unsafe_to_char(c - 32)
  } else {
    ch
  }
}

///|
/// Convert a WebIDL enum string value (e.g. `"same-origin"`, `""`, `"2d"`)
/// into a valid PascalCase MoonBit enum variant identifier.
pub fn enum_variant_name(raw : String) -> String {
  if raw == "" {
    return "Empty"
  }
  let out = StringBuilder()
  let mut cap_next = true
  for ch in raw {
    if is_ascii_upper(ch) || is_ascii_lower(ch) || is_ascii_digit(ch) {
      if cap_next {
        out.write_char(ascii_upper_char(ch))
        cap_next = false
      } else {
        out.write_char(ch)
      }
    } else {
      cap_next = true
    }
  }
  let s = out.to_string()
  if s == "" {
    return "Empty"
  }
  if is_ascii_digit(s[0].to_int().unsafe_to_char()) {
    "V" + s
  } else {
    s
  }
}
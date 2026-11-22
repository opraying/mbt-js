///|
fn json_object(json : Json) -> Result[Map[String, Json], String] {
  match json {
    Object(m) => Ok(m)
    _ => Err("expected object")
  }
}

///|
fn json_array(json : Json) -> Result[Array[Json], String] {
  match json {
    Array(a) => Ok(a)
    _ => Err("expected array")
  }
}

///|
fn req(obj : Map[String, Json], key : String) -> Result[Json, String] {
  match obj.get(key) {
    Some(v) => Ok(v)
    None => Err("missing \{key}")
  }
}

///|
fn req_string(obj : Map[String, Json], key : String) -> Result[String, String] {
  match req(obj, key) {
    Err(e) => Err(e)
    Ok(String(s)) => Ok(s)
    Ok(_) => Err("\{key} is not a string")
  }
}

///|
fn opt_string(obj : Map[String, Json], key : String) -> String {
  match obj.get(key) {
    Some(String(s)) => s
    _ => ""
  }
}

///|
fn opt_bool(obj : Map[String, Json], key : String) -> Bool {
  match obj.get(key) {
    Some(j) => j is true
    None => false
  }
}

///|
fn parse_json_text(text : String) -> Result[Json, String] {
  try {
    Ok(@json.parse(text))
  } catch {
    e => Err("JSON: \{e}")
  }
}
import gleam/io
import gleam/json
import input
import jsonrpc

pub type Response {
  Response(method: String, json: String)
}

pub fn handle_message(json_string: String) -> String {
  case json_string {
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialize\",\"id\":1,\"params\":{}}" -> {
      "{\"jsonrpc\":\"2.0\",\"result\":{},\"id\":1}"
    }
    _ -> {
      jsonrpc.method_not_found
      |> jsonrpc.error_response(jsonrpc.IntId(1))
      |> jsonrpc.error_response_to_json(fn(_) { json.null() })
      |> json.to_string
    }
  }
}

fn main_loop() -> Nil {
  case input.input("") {
    Error(_) -> Nil
    Ok(line) -> {
      io.println(handle_message(line))
      main_loop()
    }
  }
}

pub fn main() -> Nil {
  main_loop()
}

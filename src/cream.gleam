import gleam/dynamic/decode
import gleam/function
import gleam/io
import gleam/json
import gleam/result
import input
import jsonrpc

pub type Response {
  Response(method: String, json: String)
}

fn handle_request(
  request: jsonrpc.Request(a),
) -> Result(json.Json, jsonrpc.ErrorResponse(b)) {
  case request.method {
    "initialize" -> {
      jsonrpc.response(json.object([]), request.id)
      |> jsonrpc.response_to_json(function.identity)
      |> Ok
    }
    _ -> {
      jsonrpc.method_not_found
      |> jsonrpc.error_response(request.id)
      |> Error
    }
  }
}

pub fn handle_message(json_string: String) -> String {
  json.parse(json_string, jsonrpc.request_decoder(decode.dynamic))
  |> result.map_error(fn(error) {
    jsonrpc.json_error(error)
    |> jsonrpc.error_response(jsonrpc.NullId)
  })
  |> result.try(handle_request)
  |> result.map_error(jsonrpc.error_response_to_json(_, fn(_) { json.null() }))
  |> result.unwrap_both
  |> json.to_string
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

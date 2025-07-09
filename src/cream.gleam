import gleam/function
import gleam/io
import gleam/json
import gleam/result
import input
import jsonrpc

const protocol_version = "2024-11-05"

const server_name = "gleam-mcp"

const server_version = "0.1.0"

pub type InitPhase {
  AwaitingInitialize
  AwaitingInitialized
  Active
}

pub type State {
  State(initialization_phase: InitPhase)
}

pub type Next {
  Output(state: State, output: String)
  Empty(state: State)
}

pub fn main() -> Nil {
  main_loop(State(initialization_phase: AwaitingInitialize))
}

fn main_loop(state) -> Nil {
  case input.input("") {
    Error(_) -> Nil
    Ok(line) -> {
      let next_state = case handle_line(state, line) {
        Output(state, output) -> {
          io.println(output)
          state
        }
        Empty(state) -> {
          state
        }
      }
      main_loop(next_state)
    }
  }
}

pub fn handle_line(state: State, json_string: String) -> Next {
  json.parse(json_string, jsonrpc.message_decoder())
  |> result.map_error(json_parse_error(state, _))
  |> result.map(handle_message(state, _))
  |> result.unwrap_both
}

fn handle_message(state: State, message: jsonrpc.Message) -> Next {
  case message {
    jsonrpc.RequestMessage(request) -> handle_request(state, request)
    jsonrpc.NotificationMessage(notification) ->
      handle_notification(state, notification)
    _ -> todo
  }
}

fn handle_request(state: State, request: jsonrpc.Request(a)) -> Next {
  case request.method {
    "initialize" -> handle_initialize(state, request)
    "ping" -> handle_ping(state, request)
    _ -> {
      jsonrpc.method_not_found
      |> output_json_error_response(state, request.id, request.method)
    }
  }
}

fn handle_notification(
  state: State,
  notification: jsonrpc.Notification(a),
) -> Next {
  case notification.method {
    "initialized" -> handle_initialized(state)
    _ -> todo
  }
}

fn handle_initialize(state: State, request: jsonrpc.Request(a)) -> Next {
  case state.initialization_phase {
    AwaitingInitialize ->
      json.object([
        #("protocolVersion", json.string(protocol_version)),
        #("capabilities", json.object([])),
        #(
          "serverInfo",
          json.object([
            #("name", json.string(server_name)),
            #("version", json.string(server_version)),
          ]),
        ),
      ])
      |> jsonrpc.response(request.id)
      |> output_json_response(State(initialization_phase: AwaitingInitialized))
    _ -> {
      let assert Ok(error) = jsonrpc.server_error(-32_002)
      error
      |> output_json_error_response(
        state,
        request.id,
        "Server already initialized",
      )
    }
  }
}

fn handle_ping(state: State, request: jsonrpc.Request(a)) -> Next {
  case state.initialization_phase {
    // ping is unique in that it can be sent before initialization is complete
    _ -> empty_json_response(request.id) |> output_json_response(state)
  }
}

fn handle_initialized(state: State) -> Next {
  case state.initialization_phase {
    AwaitingInitialized -> Empty(State(initialization_phase: Active))
    _ -> Empty(state)
  }
}

fn json_parse_error(state: State, error: json.DecodeError) -> Next {
  error
  |> jsonrpc.json_error
  |> jsonrpc.error_response(jsonrpc.NullId)
  |> jsonrpc.error_response_to_json(function.identity)
  |> output_json(state)
}

fn empty_json_response(request_id: jsonrpc.Id) {
  jsonrpc.response(json.object([]), request_id)
}

fn output_json_response(
  response: jsonrpc.Response(json.Json),
  state: State,
) -> Next {
  response
  |> jsonrpc.response_to_json(function.identity)
  |> output_json(state)
}

fn output_json_error_response(
  error: jsonrpc.JsonRpcError,
  state: State,
  id: jsonrpc.Id,
  data: String,
) -> Next {
  error
  |> jsonrpc.error_response(id)
  |> jsonrpc.error_response_data(data)
  |> jsonrpc.error_response_to_json(json.string)
  |> output_json(state)
}

fn output_json(json: json.Json, state: State) -> Next {
  json
  |> json.to_string
  |> Output(state, _)
}

//// Construct a new Mcp waiting to receive its first initialize message
//// Construct an already 

import cream/codec
import gleam/dict
import gleam/function
import gleam/json
import gleam/list
import gleam/option
import gleam/result
import jsonrpc

pub const protocol_version = "2024-11-05"

pub const server_name = "gleam-mcp"

pub const server_version = "0.1.0"

pub opaque type Mcp {
  Mcp(initialization_phase: InitPhase, tools: dict.Dict(String, Tool))
}

/// Describe an MCP tool.
pub type Tool {
  Tool(
    /// canonical name of the tool. E.g. filesystem/read
    name: String,
    /// Human visible description of the tool
    description: String,
    /// Schema for whatever gets sent into the tool. This is currently
    /// arbitrary Json until someone writes a legit json_schema library.
    input_schema: json.Json,
    /// Human visible title of the tool
    title: option.Option(String),
    /// Optional Schema for the response data. This is currently
    /// arbitrary Json until someone writes a legit json_schema library.
    output_schema: option.Option(json.Json),
    // TODO: At some point we will need to support metadata
    // annotations: option.Option(dict.Dict(String, json.Json)),
  )
}

pub type Next {
  Output(state: Mcp, output: String)
  Empty(state: Mcp)
}

/// The MCP handshake is:
/// * start up waiting for client to send `initialize` request
/// * receive `initialize` request
/// * respond with initialize response
/// * wait for `initialized` notification
/// * active and ready for other messages
type InitPhase {
  AwaitingInitialize
  AwaitingInitialized
  Active
}

pub fn new(tools: List(Tool)) -> Mcp {
  let tools_dict =
    tools |> list.map(fn(tool) { #(tool.name, tool) }) |> dict.from_list

  Mcp(initialization_phase: AwaitingInitialize, tools: tools_dict)
}

/// Construct a partially initialized MCP.
/// still waiting for the `initialized` notification
///
/// Inteded to simplify unit testing.
@internal
pub fn new_awaiting_initialized() -> Mcp {
  Mcp(AwaitingInitialized, tools: dict.new())
}

/// Construct a fully initialized MCP.
///
/// Intended to simplify unit tesing
@internal
pub fn new_active() -> Mcp {
  Mcp(Active, tools: dict.new())
}

pub fn handle_line(state: Mcp, json_string: String) -> Next {
  json.parse(json_string, jsonrpc.message_decoder())
  |> result.map_error(json_parse_error(state, _))
  |> result.map(handle_message(state, _))
  |> result.unwrap_both
}

fn handle_message(state: Mcp, message: jsonrpc.Message) -> Next {
  case message {
    jsonrpc.RequestMessage(request) -> handle_request(state, request)
    jsonrpc.NotificationMessage(notification) ->
      handle_notification(state, notification)
    _ -> todo
  }
}

fn handle_request(state: Mcp, request: jsonrpc.Request(a)) -> Next {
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
  state: Mcp,
  notification: jsonrpc.Notification(a),
) -> Next {
  case notification.method {
    "initialized" -> handle_initialized(state)
    _ -> todo
  }
}

fn handle_initialize(state: Mcp, request: jsonrpc.Request(a)) -> Next {
  case state.initialization_phase {
    AwaitingInitialize ->
      codec.InitializeResponse(
        protocol_version,
        codec.ServerCapabilities(
          option.None,
          option.None,
          option.None,
          option.None,
        ),
        codec.ServerInfo(server_name, server_version),
      )
      |> codec.initialize_response_to_json
      |> jsonrpc.response(request.id)
      |> output_json_response(
        Mcp(..state, initialization_phase: AwaitingInitialized),
      )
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

fn handle_ping(state: Mcp, request: jsonrpc.Request(a)) -> Next {
  case state.initialization_phase {
    // ping is unique in that it can be sent before initialization is complete
    _ -> empty_json_response(request.id) |> output_json_response(state)
  }
}

fn handle_initialized(state: Mcp) -> Next {
  case state.initialization_phase {
    AwaitingInitialized -> Empty(Mcp(..state, initialization_phase: Active))
    _ -> Empty(state)
  }
}

fn json_parse_error(state: Mcp, error: json.DecodeError) -> Next {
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
  state: Mcp,
) -> Next {
  response
  |> jsonrpc.response_to_json(function.identity)
  |> output_json(state)
}

fn output_json_error_response(
  error: jsonrpc.JsonRpcError,
  state: Mcp,
  id: jsonrpc.Id,
  data: String,
) -> Next {
  error
  |> jsonrpc.error_response(id)
  |> jsonrpc.error_response_data(data)
  |> jsonrpc.error_response_to_json(json.string)
  |> output_json(state)
}

fn output_json(json: json.Json, state: Mcp) -> Next {
  json
  |> json.to_string
  |> Output(state, _)
}

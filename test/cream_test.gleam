import cream
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn handle_initialize_message_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialize\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialize)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(
      cream.State(initialization_phase: cream.AwaitingInitialized),
      "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{},\"serverInfo\":{\"name\":\"gleam-mcp\",\"version\":\"0.1.0\"}}}",
    )
}

pub fn handle_unknown_message_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"unknown\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialize)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(
      state,
      "{\"jsonrpc\":\"2.0\",\"id\":1,\"error\":{\"code\":-32601,\"message\":\"Method not found\",\"data\":\"unknown\"}}",
    )
}

pub fn handle_malformed_json_test() {
  let request = "{\"jsonrpc\":\"2.0\",\"method\":\"initialize\""
  let state = cream.State(initialization_phase: cream.AwaitingInitialize)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(
      state,
      "{\"jsonrpc\":\"2.0\",\"id\":null,\"error\":{\"code\":-32700,\"message\":\"Parse error\"}}",
    )
}

pub fn handle_initialize_when_already_initialized_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialize\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialized)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(
      state,
      "{\"jsonrpc\":\"2.0\",\"id\":1,\"error\":{\"code\":-32002,\"message\":\"Server error\",\"data\":\"Server already initialized\"}}",
    )
}

pub fn handle_initialize_when_active_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialize\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.Active)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(
      state,
      "{\"jsonrpc\":\"2.0\",\"id\":1,\"error\":{\"code\":-32002,\"message\":\"Server error\",\"data\":\"Server already initialized\"}}",
    )
}

pub fn handle_initialized_notification_test() {
  let notification =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialized\",\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialized)
  let response = cream.handle_line(state, notification)

  assert response
    == cream.Empty(cream.State(initialization_phase: cream.Active))
}

pub fn handle_initialized_when_awaiting_initialize_test() {
  let notification =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialized\",\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialize)
  let response = cream.handle_line(state, notification)

  assert response == cream.Empty(state)
}

pub fn handle_initialized_when_already_active_test() {
  let notification =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialized\",\"params\":{}}"
  let state = cream.State(initialization_phase: cream.Active)
  let response = cream.handle_line(state, notification)

  assert response == cream.Empty(state)
}

pub fn handle_ping_awaiting_initialize_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"ping\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialize)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(state, "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{}}")
}

pub fn handle_ping_awaiting_initialized_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"ping\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.AwaitingInitialized)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(state, "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{}}")
}

pub fn handle_ping_active_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"ping\",\"id\":1,\"params\":{}}"
  let state = cream.State(initialization_phase: cream.Active)
  let response = cream.handle_line(state, request)

  assert response
    == cream.Output(state, "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{}}")
}

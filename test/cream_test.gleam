import cream
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn handle_initialize_message_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"initialize\",\"id\":1,\"params\":{}}"
  let response = cream.handle_message(request)

  assert response == "{\"jsonrpc\":\"2.0\",\"result\":{},\"id\":1}"
}

pub fn handle_unknown_message_test() {
  let request =
    "{\"jsonrpc\":\"2.0\",\"method\":\"unknown\",\"id\":1,\"params\":{}}"
  let response = cream.handle_message(request)

  assert response
    == "{\"jsonrpc\":\"2.0\",\"id\":1,\"error\":{\"code\":-32601,\"message\":\"Method not found\"}}"
}

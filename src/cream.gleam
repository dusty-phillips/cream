import cream/handlers
import gleam/io
import input

pub fn main() -> Nil {
  main_loop(handlers.State(initialization_phase: handlers.AwaitingInitialize))
}

fn main_loop(state) -> Nil {
  case input.input("") {
    Error(_) -> Nil
    Ok(line) -> {
      let next_state = case handlers.handle_line(state, line) {
        handlers.Output(state, output) -> {
          io.println(output)
          state
        }
        handlers.Empty(state) -> {
          state
        }
      }
      main_loop(next_state)
    }
  }
}

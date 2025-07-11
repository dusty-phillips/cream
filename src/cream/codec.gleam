import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/option.{type Option}

// ****** InitializeRequest

pub type InitializeRequest {
  InitializeRequest(
    protocol_version: String,
    capabilities: ClientCapabilities,
    client_info: ClientInfo,
  )
}

pub type ClientCapabilities {
  ClientCapabilities(
    roots: Option(RootsCapability),
    sampling: Option(SamplingCapability),
    experimental: Option(ExperimentalCapability),
  )
}

pub type RootsCapability {
  RootsCapability(list_changed: Option(Bool))
}

pub type SamplingCapability {
  SamplingCapability
}

pub type ExperimentalCapability {
  ExperimentalCapability
}

pub type ClientInfo {
  ClientInfo(name: String, version: String)
}

// ****** InitializeResponse

pub type InitializeResponse {
  InitializeResponse(
    protocol_version: String,
    capabilities: ServerCapabilities,
    server_info: ServerInfo,
  )
}

pub type ServerCapabilities {
  ServerCapabilities(
    tools: Option(ToolsCapability),
    resources: Option(ResourcesCapability),
    prompts: Option(PromptsCapability),
    logging: Option(LoggingCapability),
  )
}

pub type ToolsCapability {
  ToolsCapability(list_changed: Option(Bool))
}

pub type ResourcesCapability {
  ResourcesCapability(subscribe: Bool, list_changed: Option(Bool))
}

pub type PromptsCapability {
  PromptsCapability(list_changed: Option(Bool))
}

pub type LoggingCapability {
  LoggingCapability
}

pub type ServerInfo {
  ServerInfo(name: String, version: String)
}

// ****** InitializeRequest codecs

pub fn initialize_request_to_json(
  initialize_request: InitializeRequest,
) -> json.Json {
  let InitializeRequest(protocol_version:, capabilities:, client_info:) =
    initialize_request
  json.object([
    #("protocolVersion", json.string(protocol_version)),
    #("capabilities", client_capabilities_to_json(capabilities)),
    #("clientInfo", client_info_to_json(client_info)),
  ])
}

pub fn initialize_request_decoder() -> decode.Decoder(InitializeRequest) {
  use protocol_version <- decode.field("protocolVersion", decode.string)
  use capabilities <- decode.field(
    "capabilities",
    client_capabilities_decoder(),
  )
  use client_info <- decode.field("clientInfo", client_info_decoder())
  decode.success(InitializeRequest(
    protocol_version:,
    capabilities:,
    client_info:,
  ))
}

pub fn client_capabilities_to_json(
  client_capabilities: ClientCapabilities,
) -> json.Json {
  let ClientCapabilities(roots:, sampling:, experimental:) = client_capabilities

  [
    roots
      |> option.map(fn(value) { #("roots", roots_capability_to_json(value)) }),
    sampling
      |> option.map(fn(value) {
        #("sampling", sampling_capability_to_json(value))
      }),
    experimental
      |> option.map(fn(value) {
        #("experimental", experimental_capability_to_json(value))
      }),
  ]
  |> list.filter_map(option.to_result(_, Nil))
  |> json.object()
}

pub fn client_capabilities_decoder() -> decode.Decoder(ClientCapabilities) {
  use roots <- decode.optional_field(
    "roots",
    option.None,
    roots_capability_decoder() |> decode.map(option.Some),
  )
  use sampling <- decode.optional_field(
    "sampling",
    option.None,
    sampling_capability_decoder() |> decode.map(option.Some),
  )
  use experimental <- decode.optional_field(
    "experimental",
    option.None,
    experimental_capability_decoder() |> decode.map(option.Some),
  )
  decode.success(ClientCapabilities(roots:, sampling:, experimental:))
}

pub fn roots_capability_to_json(roots_capability: RootsCapability) -> json.Json {
  let RootsCapability(list_changed:) = roots_capability
  case list_changed {
    option.None -> json.object([])
    option.Some(value) -> json.object([#("listChanged", json.bool(value))])
  }
}

pub fn roots_capability_decoder() -> decode.Decoder(RootsCapability) {
  use list_changed <- decode.optional_field(
    "listChanged",
    option.None,
    decode.bool |> decode.map(option.Some),
  )
  decode.success(RootsCapability(list_changed:))
}

pub fn sampling_capability_to_json(
  _sampling_capability: SamplingCapability,
) -> json.Json {
  json.object([])
}

pub fn sampling_capability_decoder() -> decode.Decoder(SamplingCapability) {
  use _ <- decode.then(decode.dict(decode.string, decode.dynamic))
  decode.success(SamplingCapability)
}

pub fn experimental_capability_to_json(
  _experimental_capability: ExperimentalCapability,
) -> json.Json {
  json.object([])
}

pub fn experimental_capability_decoder() -> decode.Decoder(
  ExperimentalCapability,
) {
  use _ <- decode.then(decode.dict(decode.string, decode.dynamic))
  decode.success(ExperimentalCapability)
}

pub fn client_info_to_json(client_info: ClientInfo) -> json.Json {
  let ClientInfo(name:, version:) = client_info
  json.object([#("name", json.string(name)), #("version", json.string(version))])
}

pub fn client_info_decoder() -> decode.Decoder(ClientInfo) {
  use name <- decode.field("name", decode.string)
  use version <- decode.field("version", decode.string)
  decode.success(ClientInfo(name:, version:))
}

// ****** InitializeRespone codecs

pub fn initialize_response_to_json(
  initialize_response: InitializeResponse,
) -> json.Json {
  let InitializeResponse(protocol_version:, capabilities:, server_info:) =
    initialize_response
  json.object([
    #("protocolVersion", json.string(protocol_version)),
    #("capabilities", server_capabilities_to_json(capabilities)),
    #("serverInfo", server_info_to_json(server_info)),
  ])
}

pub fn initialize_response_decoder() -> decode.Decoder(InitializeResponse) {
  use protocol_version <- decode.field("protocolVersion", decode.string)
  use capabilities <- decode.field(
    "capabilities",
    server_capabilities_decoder(),
  )
  use server_info <- decode.field("serverInfo", server_info_decoder())
  decode.success(InitializeResponse(
    protocol_version:,
    capabilities:,
    server_info:,
  ))
}

pub fn server_capabilities_to_json(
  server_capabilities: ServerCapabilities,
) -> json.Json {
  let ServerCapabilities(tools:, resources:, prompts:, logging:) =
    server_capabilities

  [
    tools
      |> option.map(fn(value) { #("tools", tools_capability_to_json(value)) }),
    resources
      |> option.map(fn(value) {
        #("resources", resources_capability_to_json(value))
      }),
    prompts
      |> option.map(fn(value) {
        #("prompts", prompts_capability_to_json(value))
      }),
    logging
      |> option.map(fn(value) {
        #("logging", logging_capability_to_json(value))
      }),
  ]
  |> list.filter_map(option.to_result(_, Nil))
  |> json.object()
}

pub fn server_capabilities_decoder() -> decode.Decoder(ServerCapabilities) {
  use tools <- decode.optional_field(
    "tools",
    option.None,
    tools_capability_decoder() |> decode.map(option.Some),
  )
  use resources <- decode.optional_field(
    "resources",
    option.None,
    resources_capability_decoder() |> decode.map(option.Some),
  )
  use prompts <- decode.optional_field(
    "prompts",
    option.None,
    prompts_capability_decoder() |> decode.map(option.Some),
  )
  use logging <- decode.optional_field(
    "logging",
    option.None,
    logging_capability_decoder() |> decode.map(option.Some),
  )
  decode.success(ServerCapabilities(tools:, resources:, prompts:, logging:))
}

pub fn tools_capability_to_json(tools_capability: ToolsCapability) -> json.Json {
  let ToolsCapability(list_changed:) = tools_capability
  case list_changed {
    option.None -> json.object([])
    option.Some(value) -> json.object([#("listChanged", json.bool(value))])
  }
}

pub fn tools_capability_decoder() -> decode.Decoder(ToolsCapability) {
  use list_changed <- decode.optional_field(
    "listChanged",
    option.None,
    decode.bool |> decode.map(option.Some),
  )
  decode.success(ToolsCapability(list_changed:))
}

pub fn prompts_capability_to_json(
  prompts_capability: PromptsCapability,
) -> json.Json {
  let PromptsCapability(list_changed:) = prompts_capability
  case list_changed {
    option.None -> json.object([])
    option.Some(value) -> json.object([#("listChanged", json.bool(value))])
  }
}

pub fn prompts_capability_decoder() -> decode.Decoder(PromptsCapability) {
  use list_changed <- decode.optional_field(
    "listChanged",
    option.None,
    decode.bool |> decode.map(option.Some),
  )
  decode.success(PromptsCapability(list_changed:))
}

pub fn logging_capability_to_json(
  _logging_capability: LoggingCapability,
) -> json.Json {
  json.object([])
}

pub fn logging_capability_decoder() -> decode.Decoder(LoggingCapability) {
  use _ <- decode.then(decode.dict(decode.string, decode.dynamic))
  decode.success(LoggingCapability)
}

pub fn resources_capability_to_json(
  resources_capability: ResourcesCapability,
) -> json.Json {
  let ResourcesCapability(subscribe:, list_changed:) = resources_capability
  [
    option.Some(#("subscribe", json.bool(subscribe))),
    list_changed
      |> option.map(fn(value) { #("listChanged", json.bool(value)) }),
  ]
  |> list.filter_map(option.to_result(_, Nil))
  |> json.object
}

pub fn resources_capability_decoder() -> decode.Decoder(ResourcesCapability) {
  use subscribe <- decode.field("subscribe", decode.bool)
  use list_changed <- decode.optional_field(
    "listChanged",
    option.None,
    decode.bool |> decode.map(option.Some),
  )
  decode.success(ResourcesCapability(subscribe:, list_changed:))
}

pub fn server_info_to_json(server_info: ServerInfo) -> json.Json {
  let ServerInfo(name:, version:) = server_info
  json.object([#("name", json.string(name)), #("version", json.string(version))])
}

pub fn server_info_decoder() -> decode.Decoder(ServerInfo) {
  use name <- decode.field("name", decode.string)
  use version <- decode.field("version", decode.string)
  decode.success(ServerInfo(name:, version:))
}

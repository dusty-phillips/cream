import cream/handlers
import cream/mcp
import gleam/json
import gleam/option
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn server_info_roundtrip_test() {
  let server_info = mcp.ServerInfo(name: "test-server", version: "1.2.3")

  let result =
    server_info
    |> mcp.server_info_to_json
    |> json.to_string
    |> json.parse(mcp.server_info_decoder())

  assert result == Ok(server_info)
}

pub fn server_info_json_format_test() {
  let server_info = mcp.ServerInfo(name: "gleam-mcp", version: "0.1.0")

  let json_string =
    server_info
    |> mcp.server_info_to_json
    |> json.to_string

  assert json_string == "{\"name\":\"gleam-mcp\",\"version\":\"0.1.0\"}"
}

pub fn logging_capability_roundtrip_test() {
  let capability = mcp.LoggingCapability

  let result =
    capability
    |> mcp.logging_capability_to_json
    |> json.to_string
    |> json.parse(mcp.logging_capability_decoder())

  assert result == Ok(capability)
}

pub fn logging_capability_produces_empty_object_test() {
  let capability = mcp.LoggingCapability

  let json_string =
    capability
    |> mcp.logging_capability_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn tools_capability_with_list_changed_roundtrip_test() {
  let capability = mcp.ToolsCapability(list_changed: option.Some(True))

  let result =
    capability
    |> mcp.tools_capability_to_json
    |> json.to_string
    |> json.parse(mcp.tools_capability_decoder())

  assert result == Ok(capability)
}

pub fn tools_capability_with_none_roundtrip_test() {
  let capability = mcp.ToolsCapability(list_changed: option.None)
  let json_value = mcp.tools_capability_to_json(capability)
  let json_string = json.to_string(json_value)

  let assert Ok(decoded) =
    json.parse(json_string, mcp.tools_capability_decoder())
  assert decoded == capability
}

pub fn tools_capability_json_format_test() {
  let capability = mcp.ToolsCapability(list_changed: option.Some(False))

  let json_string =
    capability
    |> mcp.tools_capability_to_json
    |> json.to_string

  assert json_string == "{\"listChanged\":false}"
}

pub fn prompts_capability_roundtrip_test() {
  let capability = mcp.PromptsCapability(list_changed: option.Some(True))

  let result =
    capability
    |> mcp.prompts_capability_to_json
    |> json.to_string
    |> json.parse(mcp.prompts_capability_decoder())

  assert result == Ok(capability)
}

pub fn resources_capability_roundtrip_test() {
  let capability =
    mcp.ResourcesCapability(subscribe: True, list_changed: option.Some(False))

  let result =
    capability
    |> mcp.resources_capability_to_json
    |> json.to_string
    |> json.parse(mcp.resources_capability_decoder())

  assert result == Ok(capability)
}

pub fn resources_capability_json_format_test() {
  let capability =
    mcp.ResourcesCapability(subscribe: False, list_changed: option.Some(True))

  let json_string =
    capability
    |> mcp.resources_capability_to_json
    |> json.to_string

  assert json_string == "{\"subscribe\":false,\"listChanged\":true}"
}

pub fn resources_capability_subscribe_none_roundtrip_test() {
  let capability =
    mcp.ResourcesCapability(subscribe: True, list_changed: option.Some(True))

  let result =
    capability
    |> mcp.resources_capability_to_json
    |> json.to_string
    |> json.parse(mcp.resources_capability_decoder())

  assert result == Ok(capability)
}

pub fn resources_capability_list_changed_none_roundtrip_test() {
  let capability =
    mcp.ResourcesCapability(subscribe: False, list_changed: option.None)

  let result =
    capability
    |> mcp.resources_capability_to_json
    |> json.to_string
    |> json.parse(mcp.resources_capability_decoder())

  assert result == Ok(capability)
}

pub fn resources_capability_both_none_roundtrip_test() {
  let capability =
    mcp.ResourcesCapability(subscribe: False, list_changed: option.None)

  let result =
    capability
    |> mcp.resources_capability_to_json
    |> json.to_string
    |> json.parse(mcp.resources_capability_decoder())

  assert result == Ok(capability)
}

pub fn prompts_capability_with_none_roundtrip_test() {
  let capability = mcp.PromptsCapability(list_changed: option.None)

  let result =
    capability
    |> mcp.prompts_capability_to_json
    |> json.to_string
    |> json.parse(mcp.prompts_capability_decoder())

  assert result == Ok(capability)
}

pub fn prompts_capability_with_none_produces_empty_object_test() {
  let capability = mcp.PromptsCapability(list_changed: option.None)

  let json_string =
    capability
    |> mcp.prompts_capability_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn server_capabilities_empty_roundtrip_test() {
  let capabilities =
    mcp.ServerCapabilities(
      tools: option.None,
      resources: option.None,
      prompts: option.None,
      logging: option.None,
    )

  let result =
    capabilities
    |> mcp.server_capabilities_to_json
    |> json.to_string
    |> json.parse(mcp.server_capabilities_decoder())

  assert result == Ok(capabilities)
}

pub fn server_capabilities_empty_produces_empty_object_test() {
  let capabilities =
    mcp.ServerCapabilities(
      tools: option.None,
      resources: option.None,
      prompts: option.None,
      logging: option.None,
    )

  let json_string =
    capabilities
    |> mcp.server_capabilities_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn server_capabilities_with_logging_only_test() {
  let capabilities =
    mcp.ServerCapabilities(
      tools: option.None,
      resources: option.None,
      prompts: option.None,
      logging: option.Some(mcp.LoggingCapability),
    )

  let json_string =
    capabilities
    |> mcp.server_capabilities_to_json
    |> json.to_string

  assert json_string == "{\"logging\":{}}"

  let result =
    json_string
    |> json.parse(mcp.server_capabilities_decoder())

  assert result == Ok(capabilities)
}

pub fn server_capabilities_with_multiple_capabilities_test() {
  let capabilities =
    mcp.ServerCapabilities(
      tools: option.Some(mcp.ToolsCapability(list_changed: option.Some(True))),
      resources: option.None,
      prompts: option.Some(mcp.PromptsCapability(list_changed: option.None)),
      logging: option.Some(mcp.LoggingCapability),
    )
  let json_value = mcp.server_capabilities_to_json(capabilities)
  let json_string = json.to_string(json_value)

  // Note: Order may vary in JSON object, so we decode and compare
  let result = json.parse(json_string, mcp.server_capabilities_decoder())

  assert result == Ok(capabilities)
}

pub fn initialize_response_roundtrip_minimal_test() {
  let response =
    mcp.InitializeResponse(
      protocol_version: "2024-11-05",
      capabilities: mcp.ServerCapabilities(
        tools: option.None,
        resources: option.None,
        prompts: option.None,
        logging: option.None,
      ),
      server_info: mcp.ServerInfo(name: "test-server", version: "1.0.0"),
    )

  let result =
    response
    |> mcp.initialize_response_to_json
    |> json.to_string
    |> json.parse(mcp.initialize_response_decoder())

  assert result == Ok(response)
}

pub fn initialize_response_roundtrip_full_test() {
  let response =
    mcp.InitializeResponse(
      protocol_version: "2024-11-05",
      capabilities: mcp.ServerCapabilities(
        tools: option.Some(mcp.ToolsCapability(list_changed: option.Some(True))),
        resources: option.Some(mcp.ResourcesCapability(
          subscribe: True,
          list_changed: option.Some(False),
        )),
        prompts: option.Some(
          mcp.PromptsCapability(list_changed: option.Some(False)),
        ),
        logging: option.Some(mcp.LoggingCapability),
      ),
      server_info: mcp.ServerInfo(name: "full-server", version: "2.0.0"),
    )

  let result =
    response
    |> mcp.initialize_response_to_json
    |> json.to_string
    |> json.parse(mcp.initialize_response_decoder())

  assert result == Ok(response)
}

pub fn initialize_response_constants_test() {
  let response =
    mcp.InitializeResponse(
      protocol_version: handlers.protocol_version,
      capabilities: mcp.ServerCapabilities(
        tools: option.None,
        resources: option.None,
        prompts: option.None,
        logging: option.None,
      ),
      server_info: mcp.ServerInfo(
        name: handlers.server_name,
        version: handlers.server_version,
      ),
    )

  let result =
    response
    |> mcp.initialize_response_to_json
    |> json.to_string
    |> json.parse(mcp.initialize_response_decoder())

  assert result == Ok(response)
  assert response.protocol_version == "2024-11-05"
  assert response.server_info.name == "gleam-mcp"
  assert response.server_info.version == "0.1.0"
}

pub fn initialize_response_json_format_empty_capabilities_test() {
  let response =
    mcp.InitializeResponse(
      protocol_version: "2024-11-05",
      capabilities: mcp.ServerCapabilities(
        tools: option.None,
        resources: option.None,
        prompts: option.None,
        logging: option.None,
      ),
      server_info: mcp.ServerInfo(name: "test-server", version: "1.0.0"),
    )

  let json_string =
    response
    |> mcp.initialize_response_to_json
    |> json.to_string

  // Verify camelCase field names and empty capabilities object
  assert json_string
    == "{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{},\"serverInfo\":{\"name\":\"test-server\",\"version\":\"1.0.0\"}}"
}

pub fn initialize_response_json_format_all_capabilities_test() {
  let response =
    mcp.InitializeResponse(
      protocol_version: "2024-11-05",
      capabilities: mcp.ServerCapabilities(
        tools: option.Some(mcp.ToolsCapability(list_changed: option.Some(True))),
        resources: option.Some(mcp.ResourcesCapability(
          subscribe: True,
          list_changed: option.Some(False),
        )),
        prompts: option.Some(
          mcp.PromptsCapability(list_changed: option.Some(False)),
        ),
        logging: option.Some(mcp.LoggingCapability),
      ),
      server_info: mcp.ServerInfo(name: "full-server", version: "2.0.0"),
    )

  let json_string =
    response
    |> mcp.initialize_response_to_json
    |> json.to_string

  // Should round-trip correctly
  let result =
    json_string
    |> json.parse(mcp.initialize_response_decoder())

  assert result == Ok(response)

  // Verify the complete JSON structure
  assert json_string
    == "{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{\"tools\":{\"listChanged\":true},\"resources\":{\"subscribe\":true,\"listChanged\":false},\"prompts\":{\"listChanged\":false},\"logging\":{}},\"serverInfo\":{\"name\":\"full-server\",\"version\":\"2.0.0\"}}"
}

// ****** InitializeRequest Tests

pub fn client_info_roundtrip_test() {
  let client_info = mcp.ClientInfo(name: "test-client", version: "1.2.3")

  let result =
    client_info
    |> mcp.client_info_to_json
    |> json.to_string
    |> json.parse(mcp.client_info_decoder())

  assert result == Ok(client_info)
}

pub fn client_info_json_format_test() {
  let client_info = mcp.ClientInfo(name: "gleam-client", version: "0.1.0")

  let json_string =
    client_info
    |> mcp.client_info_to_json
    |> json.to_string

  assert json_string == "{\"name\":\"gleam-client\",\"version\":\"0.1.0\"}"
}

pub fn roots_capability_with_list_changed_roundtrip_test() {
  let capability = mcp.RootsCapability(list_changed: option.Some(True))

  let result =
    capability
    |> mcp.roots_capability_to_json
    |> json.to_string
    |> json.parse(mcp.roots_capability_decoder())

  assert result == Ok(capability)
}

pub fn roots_capability_with_none_roundtrip_test() {
  let capability = mcp.RootsCapability(list_changed: option.None)

  let result =
    capability
    |> mcp.roots_capability_to_json
    |> json.to_string
    |> json.parse(mcp.roots_capability_decoder())

  assert result == Ok(capability)
}

pub fn roots_capability_with_none_produces_empty_object_test() {
  let capability = mcp.RootsCapability(list_changed: option.None)

  let json_string =
    capability
    |> mcp.roots_capability_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn roots_capability_json_format_test() {
  let capability = mcp.RootsCapability(list_changed: option.Some(False))

  let json_string =
    capability
    |> mcp.roots_capability_to_json
    |> json.to_string

  assert json_string == "{\"listChanged\":false}"
}

pub fn sampling_capability_roundtrip_test() {
  let capability = mcp.SamplingCapability

  let result =
    capability
    |> mcp.sampling_capability_to_json
    |> json.to_string
    |> json.parse(mcp.sampling_capability_decoder())

  assert result == Ok(capability)
}

pub fn sampling_capability_produces_empty_object_test() {
  let capability = mcp.SamplingCapability

  let json_string =
    capability
    |> mcp.sampling_capability_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn experimental_capability_roundtrip_test() {
  let capability = mcp.ExperimentalCapability

  let result =
    capability
    |> mcp.experimental_capability_to_json
    |> json.to_string
    |> json.parse(mcp.experimental_capability_decoder())

  assert result == Ok(capability)
}

pub fn experimental_capability_produces_empty_object_test() {
  let capability = mcp.ExperimentalCapability

  let json_string =
    capability
    |> mcp.experimental_capability_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn client_capabilities_empty_roundtrip_test() {
  let capabilities =
    mcp.ClientCapabilities(
      roots: option.None,
      sampling: option.None,
      experimental: option.None,
    )

  let result =
    capabilities
    |> mcp.client_capabilities_to_json
    |> json.to_string
    |> json.parse(mcp.client_capabilities_decoder())

  assert result == Ok(capabilities)
}

pub fn client_capabilities_empty_produces_empty_object_test() {
  let capabilities =
    mcp.ClientCapabilities(
      roots: option.None,
      sampling: option.None,
      experimental: option.None,
    )

  let json_string =
    capabilities
    |> mcp.client_capabilities_to_json
    |> json.to_string

  assert json_string == "{}"
}

pub fn client_capabilities_with_roots_only_test() {
  let capabilities =
    mcp.ClientCapabilities(
      roots: option.Some(mcp.RootsCapability(list_changed: option.Some(True))),
      sampling: option.None,
      experimental: option.None,
    )

  let json_string =
    capabilities
    |> mcp.client_capabilities_to_json
    |> json.to_string

  assert json_string == "{\"roots\":{\"listChanged\":true}}"

  let result =
    json_string
    |> json.parse(mcp.client_capabilities_decoder())

  assert result == Ok(capabilities)
}

pub fn client_capabilities_with_all_capabilities_test() {
  let capabilities =
    mcp.ClientCapabilities(
      roots: option.Some(mcp.RootsCapability(list_changed: option.Some(False))),
      sampling: option.Some(mcp.SamplingCapability),
      experimental: option.Some(mcp.ExperimentalCapability),
    )

  let result =
    capabilities
    |> mcp.client_capabilities_to_json
    |> json.to_string
    |> json.parse(mcp.client_capabilities_decoder())

  assert result == Ok(capabilities)
}

pub fn initialize_request_roundtrip_minimal_test() {
  let request =
    mcp.InitializeRequest(
      protocol_version: "2024-11-05",
      capabilities: mcp.ClientCapabilities(
        roots: option.None,
        sampling: option.None,
        experimental: option.None,
      ),
      client_info: mcp.ClientInfo(name: "test-client", version: "1.0.0"),
    )

  let result =
    request
    |> mcp.initialize_request_to_json
    |> json.to_string
    |> json.parse(mcp.initialize_request_decoder())

  assert result == Ok(request)
}

pub fn initialize_request_roundtrip_full_test() {
  let request =
    mcp.InitializeRequest(
      protocol_version: "2024-11-05",
      capabilities: mcp.ClientCapabilities(
        roots: option.Some(mcp.RootsCapability(list_changed: option.Some(True))),
        sampling: option.Some(mcp.SamplingCapability),
        experimental: option.Some(mcp.ExperimentalCapability),
      ),
      client_info: mcp.ClientInfo(name: "full-client", version: "2.0.0"),
    )

  let result =
    request
    |> mcp.initialize_request_to_json
    |> json.to_string
    |> json.parse(mcp.initialize_request_decoder())

  assert result == Ok(request)
}

pub fn initialize_request_json_format_empty_capabilities_test() {
  let request =
    mcp.InitializeRequest(
      protocol_version: "2024-11-05",
      capabilities: mcp.ClientCapabilities(
        roots: option.None,
        sampling: option.None,
        experimental: option.None,
      ),
      client_info: mcp.ClientInfo(name: "test-client", version: "1.0.0"),
    )

  let json_string =
    request
    |> mcp.initialize_request_to_json
    |> json.to_string

  // Verify camelCase field names and empty capabilities object
  assert json_string
    == "{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{},\"clientInfo\":{\"name\":\"test-client\",\"version\":\"1.0.0\"}}"
}

pub fn initialize_request_json_format_all_capabilities_test() {
  let request =
    mcp.InitializeRequest(
      protocol_version: "2024-11-05",
      capabilities: mcp.ClientCapabilities(
        roots: option.Some(mcp.RootsCapability(list_changed: option.Some(True))),
        sampling: option.Some(mcp.SamplingCapability),
        experimental: option.Some(mcp.ExperimentalCapability),
      ),
      client_info: mcp.ClientInfo(name: "full-client", version: "2.0.0"),
    )

  let json_string =
    request
    |> mcp.initialize_request_to_json
    |> json.to_string

  // Should round-trip correctly
  let result =
    json_string
    |> json.parse(mcp.initialize_request_decoder())

  assert result == Ok(request)

  // Verify the complete JSON structure
  assert json_string
    == "{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{\"roots\":{\"listChanged\":true},\"sampling\":{},\"experimental\":{}},\"clientInfo\":{\"name\":\"full-client\",\"version\":\"2.0.0\"}}"
}

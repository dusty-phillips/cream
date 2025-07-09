# cream

A Model Context Protocol (MCP) server for the Gleam programming language.

This server provides tools and resources for:

- Looking up available Gleam packages
- Searching Gleam documentation
- Interacting with the Gleam ecosystem

The server implements the MCP specification using stdio transport for communication with MCP clients.

## Development

This project follows Test Driven Development (TDD) practices. Write tests first, then implement the functionality.

```sh
gleam run   # Run the MCP server
gleam test  # Run the tests
gleam check # Type check the project
gleam format # Format source code
```

## MCP Server Usage

The server communicates via stdio and implements the MCP specification. It can be used with any MCP-compatible client.

## Features

- **Package Search**: Tools for discovering Gleam packages
- **Documentation Lookup**: Search and retrieve Gleam documentation
- **Ecosystem Integration**: Interact with the broader Gleam ecosystem

## Architecture

The server uses:

- JSON-RPC for communication protocol
- stdio transport for MCP compliance
- Gleam's type system for robust message handling

## MCP Implementation Status

### Core Protocol

- [x] `initialize` - Server initialization and capability exchange
- [x] `initialized` - Notification that initialization is complete
- [ ] properly format initialize
- [x] `ping` - Connection keepalive
- [ ] `progress` - Progress notifications

### Tools

- [ ] `tools/list` - List available tools
- [ ] `tools/call` - Execute a tool

### Resources

- [ ] `resources/list` - List available resources
- [ ] `resources/read` - Read resource contents
- [ ] `resources/subscribe` - Subscribe to resource changes
- [ ] `resources/unsubscribe` - Unsubscribe from resource changes

### Prompts

- [ ] `prompts/list` - List available prompts
- [ ] `prompts/get` - Get a specific prompt

### Logging

- [ ] `logging/setLevel` - Set logging level

### Gleam-Specific Features (Planned)

- [ ] **Package Search** - Search Hex.pm for Gleam packages
- [ ] **Documentation Lookup** - Fetch documentation for packages/functions
- [ ] **Type Information** - Get type signatures and module information
- [ ] **Code Examples** - Retrieve usage examples from documentation

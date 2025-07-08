# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this project.

## Project Overview

This is a Gleam project named "cream" that implements a Model Context Protocol (MCP) server for the Gleam programming language. The project provides tools and resources for:

- Looking up available Gleam packages
- Searching Gleam documentation
- Interacting with the Gleam ecosystem

The server uses stdio transport and follows the MCP specification for communication with MCP clients.

## Development Commands

### Core Commands

- `gleam run` - Run the main application
- `gleam test` - Run the test suite
- `gleam build` - Build the project
- `gleam check` - Type check the project
- `gleam format` - Format source code

### Development Workflow

- `gleam dev` - Run the development entrypoint
- `gleam format` - Format code before commits
- `gleam check` - Type check without building
- **Always run `gleam format` after finishing edits** - Ensures all files conform to Gleam formatting standards

### Testing (TDD Approach)

- `gleam test` - Run all tests
- **Follow Test Driven Development**: Write one test at a time, implement it until it passes, then move on to the next test
- Tests are written using the gleeunit framework
- Test functions must end with `_test`
- Tests use `assert` for assertions
- Run tests frequently during development

## Project Structure

```
src/
├── cream.gleam          # Main application entry point
test/
├── cream_test.gleam     # Test suite using gleeunit
```

## Dependencies

- `gleam_stdlib` - Standard library functions
- `jsonrpc` - JSON-RPC implementation for MCP communication
- `gleam_json` - JSON parsing and encoding
- `input` - Input/output handling for stdio transport
- `gleeunit` - Testing framework (dev dependency)

## Key Notes

- This is a MCP server implementation in Gleam
- Uses stdio transport for MCP communication
- Follows Test Driven Development practices
- Tests use the gleeunit framework with `_test` suffix convention
- JSON-RPC handles the MCP protocol communication
- Focus on one test at a time during development


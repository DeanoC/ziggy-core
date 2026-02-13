# Ziggy Core

Core protocol, identity, and utility library for ZiggyStarClaw clients.

## Overview

Ziggy Core provides the foundational components needed to build clients for the ZiggyStarClaw platform:

- **Protocol**: WebSocket gateway protocol definitions, message serialization, and request handling
- **Identity**: Device identity management with Ed25519 cryptographic keys
- **Utils**: Logging, profiling (with optional Tracy support), JSON helpers, and more

## Installation

Add to your `build.zig.zon`:

```zig
.{
    .dependencies = .{
        .ziggy_core = .{
            .url = "https://github.com/DeanoC/ziggy-core/archive/refs/tags/v0.1.0.tar.gz",
            .hash = "...",
        },
    },
}
```

Then in your `build.zig`:

```zig
const ziggy_core_dep = b.dependency("ziggy_core", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("ziggy-core", ziggy_core_dep.module("ziggy-core"));
```

## Usage

```zig
const std = @import("std");
const ziggy_core = @import("ziggy-core");

const identity = ziggy_core.identity;
const protocol = ziggy_core.protocol;
const utils = ziggy_core.utils;

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    
    // Load or create device identity
    const ident = try identity.loadOrCreate(allocator, "device.json");
    std.debug.print("Device ID: {s}\n", .{ident.device_id});
    
    // Build a connect request
    const client = protocol.gateway.ConnectClient{
        .id = ident.device_id,
        .version = "1.0.0",
        .platform = "linux",
        .mode = "cli",
    };
    
    const params = protocol.gateway.ConnectParams{
        .minProtocol = protocol.gateway.PROTOCOL_VERSION,
        .maxProtocol = protocol.gateway.PROTOCOL_VERSION,
        .client = client,
        .caps = &.{&"chat", "sessions"},
        .role = "client",
        .scopes = &.{"read", "write"},
    };
    
    const frame = protocol.gateway.ConnectRequestFrame{
        .id = "req-1",
        .params = params,
    };
    
    const json = try protocol.messages.serializeMessage(allocator, frame);
    defer allocator.free(json);
    
    std.debug.print("Request: {s}\n", .{json});
}
```

## Modules

### `ziggy_core.protocol`

Gateway protocol definitions and message handling:

- `gateway.zig` - Connect/Auth structures, protocol version
- `messages.zig` - JSON serialization/deserialization helpers
- `requests.zig` - Request frame building and ID generation
- `chat.zig` - Chat-specific protocol structures
- `constants.zig` - Event name constants

### `ziggy_core.identity`

Device identity management:

```zig
// Load existing or create new identity
const ident = try identity.loadOrCreate(allocator, "device.json");

// Sign a payload
const signature = try identity.signPayload(allocator, ident, payload);

// Store device token
try identity.storeDeviceToken(allocator, "device.json", &ident, token, role, scopes, issued_at);
```

### `ziggy_core.utils`

Utility modules:

- `logger.zig` - Async-safe logging with file support
- `profiler.zig` - Performance profiling (Tracy/WASM markers)
- `json_helpers.zig` - JSON serialization utilities
- `string_utils.zig` - String manipulation helpers
- `secret_prompt.zig` - Secure password input (Windows echo disable)
- `allocator.zig` - Default allocator helpers

## Profiling Features

Enable Tracy profiler integration:

```zig
const ziggy_core_dep = b.dependency("ziggy_core", .{
    .target = target,
    .optimize = optimize,
    .enable_ztracy = true,
});
```

Enable WebAssembly performance markers:

```zig
.enable_wasm_perf_markers = true,
```

## Testing

Run the test suite:

```bash
zig build test
```

Run the example:

```bash
zig build example
```

## License

MIT License - See LICENSE file for details.

## Version

Current version: 0.1.0

Following Semantic Versioning (SemVer).

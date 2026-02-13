const std = @import("std");
const ziggy_core = @import("ziggy-core");

const identity = ziggy_core.identity;
const protocol = ziggy_core.protocol;
const utils = ziggy_core.utils;

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    
    std.debug.print("Ziggy Core v{}.{}.{}\n", .{
        ziggy_core.version.major,
        ziggy_core.version.minor,
        ziggy_core.version.patch,
    });
    
    // Identity example
    std.debug.print("\n=== Identity Example ===\n", .{});
    const ident = try identity.loadOrCreate(allocator, "/tmp/ziggy_core_example.json");
    std.debug.print("Device ID: {s}\n", .{ident.device_id});
    std.debug.print("Public Key (b64): {s}...\n", .{ident.public_key_b64[0..@min(20, ident.public_key_b64.len)]});
    
    // Protocol example
    std.debug.print("\n=== Protocol Example ===\n", .{});
    std.debug.print("Protocol Version: {}\n", .{protocol.gateway.PROTOCOL_VERSION});
    
    const client = protocol.gateway.ConnectClient{
        .id = "example-client",
        .displayName = "Example Client",
        .version = "0.1.0",
        .platform = "native",
        .mode = "example",
    };
    
    const params = protocol.gateway.ConnectParams{
        .minProtocol = protocol.gateway.PROTOCOL_VERSION,
        .maxProtocol = protocol.gateway.PROTOCOL_VERSION,
        .client = client,
        .caps = &.{"chat", "sessions"},
        .role = "client",
        .scopes = &.{"read", "write"},
    };
    
    const connect_frame = protocol.gateway.ConnectRequestFrame{
        .id = "example-req-1",
        .params = params,
    };
    
    const json = try protocol.messages.serializeMessage(allocator, connect_frame);
    defer allocator.free(json);
    std.debug.print("Connect frame JSON:\n{s}\n", .{json});
    
    // Utils example
    std.debug.print("\n=== Utils Example ===\n", .{});
    
    utils.logger.setLevel(.debug);
    utils.logger.info("This is an info message", .{});
    utils.logger.debug("This is a debug message with value: {}", .{42});
    
    // Profiler example
    const zone = utils.profiler.zone(@src(), "example_work");
    std.Thread.sleep(10 * std.time.ns_per_ms); // Simulate some work
    zone.end();
    
    utils.profiler.frameMark();
    
    std.debug.print("\nExample completed successfully!\n", .{});
}

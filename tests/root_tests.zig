const std = @import("std");
const ziggy_core = @import("ziggy-core");

const identity = ziggy_core.identity;
const protocol = ziggy_core.protocol;
const utils = ziggy_core.utils;

test "identity module exports" {
    // Just verify types are exported correctly
    const Identity = identity.Identity;
    _ = Identity{};
}

test "protocol constants" {
    try std.testing.expectEqual(@as(u32, 3), protocol.gateway.PROTOCOL_VERSION);
}

test "protocol gateway types" {
    const ConnectParams = protocol.gateway.ConnectParams;
    const ConnectClient = protocol.gateway.ConnectClient;
    
    const client = ConnectClient{
        .id = "test-device",
        .version = "0.1.0",
        .platform = "test",
        .mode = "test",
    };
    
    const params = ConnectParams{
        .minProtocol = 3,
        .maxProtocol = 3,
        .client = client,
        .caps = &.{},
        .role = "client",
        .scopes = &.{},
    };
    
    try std.testing.expectEqual(@as(u32, 3), params.minProtocol);
    try std.testing.expectEqualStrings("test-device", params.client.id);
}

test "protocol chat types" {
    const ChatSendParams = protocol.chat.ChatSendParams;
    
    const params = ChatSendParams{
        .sessionKey = "test-session",
        .message = "Hello",
        .idempotencyKey = "test-key",
    };
    
    try std.testing.expectEqualStrings("test-session", params.sessionKey);
    try std.testing.expectEqualStrings("Hello", params.message);
}

test "protocol messages" {
    const allocator = std.testing.allocator;
    
    const TestMsg = struct {
        type: []const u8 = "test",
        value: i32,
    };
    
    const msg = TestMsg{ .value = 42 };
    const serialized = try protocol.messages.serializeMessage(allocator, msg);
    defer allocator.free(serialized);
    
    try std.testing.expect(serialized.len > 0);
}

test "protocol requests" {
    const allocator = std.testing.allocator;
    
    const TestParams = struct {
        foo: []const u8,
    };
    
    const params = TestParams{ .foo = "bar" };
    const payload = try protocol.requests.buildRequestPayload(allocator, "test", params);
    defer {
        allocator.free(payload.id);
        allocator.free(payload.payload);
    }
    
    try std.testing.expect(payload.id.len > 0);
    try std.testing.expect(payload.payload.len > 0);
}

test "utils string_utils" {
    try std.testing.expect(utils.string_utils.isBlank(""));
    try std.testing.expect(utils.string_utils.isBlank("   "));
    try std.testing.expect(utils.string_utils.isBlank("\t\n"));
    try std.testing.expect(!utils.string_utils.isBlank("hello"));
    try std.testing.expect(!utils.string_utils.isBlank("  hello  "));
    
    const allocator = std.testing.allocator;
    const duped = try utils.string_utils.dup(allocator, "test");
    defer allocator.free(duped);
    try std.testing.expectEqualStrings("test", duped);
}

test "utils json_helpers" {
    const allocator = std.testing.allocator;
    
    const TestStruct = struct {
        name: []const u8,
        value: i32,
    };
    
    const obj = TestStruct{ .name = "test", .value = 123 };
    const json = try utils.json_helpers.toJsonAlloc(allocator, obj);
    defer allocator.free(json);
    
    try std.testing.expect(json.len > 0);
}

test "utils allocator" {
    const allocator = utils.allocator.defaultAllocator();
    _ = allocator;
}

test "utils logger level" {
    const original = utils.logger.getLevel();
    
    utils.logger.setLevel(.debug);
    try std.testing.expectEqual(utils.logger.Level.debug, utils.logger.getLevel());
    
    utils.logger.setLevel(.err);
    try std.testing.expectEqual(utils.logger.Level.err, utils.logger.getLevel());
    
    utils.logger.setLevel(original);
}

test "utils profiler zone" {
    // Just verify the API compiles and works
    const zone = utils.profiler.zone(@src(), "test_zone");
    zone.end();
    
    utils.profiler.frameMark();
    utils.profiler.plotF("test_plot", 1.0);
    utils.profiler.plotU("test_plot_u", 42);
    utils.profiler.plotI("test_plot_i", -42);
}

test "version" {
    const v = ziggy_core.version;
    try std.testing.expectEqual(@as(u32, 0), v.major);
    try std.testing.expectEqual(@as(u32, 1), v.minor);
    try std.testing.expectEqual(@as(u32, 0), v.patch);
}

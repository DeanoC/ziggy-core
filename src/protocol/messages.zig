const std = @import("std");

pub fn serializeMessage(allocator: std.mem.Allocator, message: anytype) ![]u8 {
    return std.json.Stringify.valueAlloc(allocator, message, .{ .emit_null_optional_fields = false });
}

pub fn deserializeMessage(allocator: std.mem.Allocator, json_data: []const u8, comptime T: type) !std.json.Parsed(T) {
    return try std.json.parseFromSlice(T, allocator, json_data, .{ .ignore_unknown_fields = true });
}

pub fn parsePayload(allocator: std.mem.Allocator, payload: std.json.Value, comptime T: type) !std.json.Parsed(T) {
    return try std.json.parseFromValue(T, allocator, payload, .{ .ignore_unknown_fields = true });
}

const std = @import("std");

pub fn toJsonAlloc(allocator: std.mem.Allocator, value: anytype) ![]u8 {
    return std.json.Stringify.valueAlloc(allocator, value, .{});
}

pub fn parseFromSlice(allocator: std.mem.Allocator, json_data: []const u8, comptime T: type) !std.json.Parsed(T) {
    return try std.json.parseFromSlice(T, allocator, json_data, .{});
}

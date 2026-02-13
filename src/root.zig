//! Ziggy Core Library
//! Core protocol, identity, and utility modules for ZiggyStarClaw clients

pub const protocol = struct {
    pub const chat = @import("protocol/chat.zig");
    pub const constants = @import("protocol/constants.zig");
    pub const gateway = @import("protocol/gateway.zig");
    pub const messages = @import("protocol/messages.zig");
    pub const requests = @import("protocol/requests.zig");
};

pub const identity = @import("client/identity.zig");

pub const client = struct {
    pub const identity = @import("client/identity.zig");
};

pub const utils = struct {
    pub const logger = @import("utils/logger.zig");
    pub const profiler = @import("utils/profiler.zig");
    pub const json_helpers = @import("utils/json_helpers.zig");
    pub const string_utils = @import("utils/string_utils.zig");
    pub const secret_prompt = @import("utils/secret_prompt.zig");
    pub const allocator = @import("utils/allocator.zig");
};

// Version info
pub const version = @import("std").SemanticVersion.parse("0.1.0") catch unreachable;

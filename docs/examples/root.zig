//! Every example the guide embeds. Each file is compiled and run by
//! `zig build test`, so a guide page cannot show code that does not build.

const std = @import("std");

pub const frame = @import("frame.zig");
pub const memory = @import("memory.zig");
pub const plots = @import("plots.zig");
pub const messages = @import("thread.zig");
pub const zone = @import("zone.zig");

test {
    std.testing.refAllDecls(@This());
}

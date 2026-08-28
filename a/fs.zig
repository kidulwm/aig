// a.fs - stable file API across zig releases
// The upstream std.fs -> std.Io.Dir migration in 0.16 broke our tree.
// This module wraps the current upstream API with OUR stable surface.

const std = @import("std");

pub const Dir = std.Io.Dir;
pub const File = std.Io.File;
pub const cwd = std.fs.cwd;
pub const openDir = std.fs.cwd().openDir;
pub const makeDir = std.fs.cwd().makeDir;
pub const deleteFile = std.fs.cwd().deleteFile;
pub const access = std.fs.cwd().access;

// Add more as the Kidul tree needs them. All additions are OURS - they
// never change names, never move, never break. Upstream drift stops here.

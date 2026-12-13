// SPDX-License-Identifier: GPL-3.0-or-later
// a.fs - stable file API across zig releases
//
// Upstream 0.16/0.17 moved every filesystem call behind an explicit Io instance:
// `std.fs.cwd()` is gone, and the surviving shape is `std.Io.Dir.cwd()` plus an
// `Io` argument on each operation. The first cut of this module aliased the OLD
// namespace (`std.fs.cwd`), so it compiled only until something referenced it —
// then `std.a` failed to load with "struct 'fs' has no member named 'cwd'".
//
// This module is OUR surface. One name per operation, io-explicit, and upstream
// drift stops here: when std moves again, this file absorbs it and callers don't
// change. The `*Here` layer uses the Io that start.zig already wires up
// (std.Options.debug_io), so a program that doesn't care about async Io doesn't
// have to thread one through just to stat a file.

const std = @import("std");

pub const Io = std.Io;
pub const Dir = std.Io.Dir;
pub const File = std.Io.File;

/// Convenience only: the statically-initialised Io that std.debug uses.
/// Override with `pub const std_options_debug_io` in root if the program has
/// its own Io and wants a.fs to share it.
pub const default_io = std.Options.debug_io;

pub inline fn cwd() Dir {
    return .cwd();
}

// ---- io-explicit core -------------------------------------------------------

pub inline fn access(io: Io, sub_path: []const u8, options: Dir.AccessOptions) Dir.AccessError!void {
    return cwd().access(io, sub_path, options);
}

pub inline fn openDir(io: Io, sub_path: []const u8, options: Dir.OpenOptions) Dir.OpenError!Dir {
    return cwd().openDir(io, sub_path, options);
}

pub inline fn createDir(io: Io, sub_path: []const u8, permissions: Dir.Permissions) Dir.CreateDirError!void {
    return cwd().createDir(io, sub_path, permissions);
}

pub inline fn createDirPath(io: Io, sub_path: []const u8) Dir.CreateDirPathError!void {
    return cwd().createDirPath(io, sub_path);
}

pub inline fn deleteFile(io: Io, sub_path: []const u8) Dir.DeleteFileError!void {
    return cwd().deleteFile(io, sub_path);
}

pub inline fn deleteDir(io: Io, sub_path: []const u8) Dir.DeleteDirError!void {
    return cwd().deleteDir(io, sub_path);
}

pub inline fn openFile(io: Io, sub_path: []const u8, options: Dir.OpenFileOptions) File.OpenError!File {
    return cwd().openFile(io, sub_path, options);
}

pub inline fn createFile(io: Io, sub_path: []const u8, options: Dir.CreateFileOptions) File.OpenError!File {
    return cwd().createFile(io, sub_path, options);
}

pub inline fn readFile(io: Io, sub_path: []const u8, buffer: []u8) Dir.ReadFileError![]u8 {
    return cwd().readFile(io, sub_path, buffer);
}

pub inline fn writeFile(io: Io, options: Dir.WriteFileOptions) Dir.WriteFileError!void {
    return cwd().writeFile(io, options);
}

// ---- default-io convenience -------------------------------------------------
// Same names plus a Here suffix. No Io in sight for the common case.

pub inline fn accessHere(sub_path: []const u8, options: Dir.AccessOptions) Dir.AccessError!void {
    return access(default_io, sub_path, options);
}

pub inline fn openDirHere(sub_path: []const u8, options: Dir.OpenOptions) Dir.OpenError!Dir {
    return openDir(default_io, sub_path, options);
}

pub inline fn createDirPathHere(sub_path: []const u8) Dir.CreateDirPathError!void {
    return createDirPath(default_io, sub_path);
}

pub inline fn deleteFileHere(sub_path: []const u8) Dir.DeleteFileError!void {
    return deleteFile(default_io, sub_path);
}

pub inline fn readFileHere(sub_path: []const u8, buffer: []u8) Dir.ReadFileError![]u8 {
    return readFile(default_io, sub_path, buffer);
}

pub inline fn writeFileHere(options: Dir.WriteFileOptions) Dir.WriteFileError!void {
    return writeFile(default_io, options);
}

// Add more as the Kidul tree needs them. All additions are OURS - they never
// change names, never move, never break.

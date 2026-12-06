//! The examples' game: an app that runs whichever scene it is handed — a 2D scene as a platformer
//! (`Platformer.zig`), a 3D scene as a walk through it (`Courtyard.zig`). It declares the one canvas it
//! draws to and is handed it, its input and the device, and never makes a window. The runtime runs it
//! on the level (`src/root.zig`); the editor runs the same type on the scene it is editing, of either
//! kind.
//!
//! Which game runs is the scene's kind, read from its file before it is loaded
//! (`engine.scene.loadFormat`): each kind is loaded into its own world, drawn by its own renderer.

const std = @import("std");
const engine = @import("egg-9");
const application = @import("application");

const Platformer = @import("Platformer.zig");
const Courtyard = @import("Courtyard.zig");

const Game = @This();

/// One canvas, `.main` — a window under the runtime, the editor's viewport while it plays — drawn on
/// the GPU, stepped at 60 Hz, closing ends the game, and it starts on the scene its host names.
pub const declaration: application.Declaration = .{
    .canvases = &.{.main},
    .gpu = true,
    .time_step = application.hertz(60),
    .on_close = .quit,
    // A world keeps its drawables resolved from the assets it loaded: a reload would leave them
    // naming destroyed pages.
    .reload_assets = false,
    .start_scene = true,
};

/// The game running, by the kind of the scene it was started on.
running: union(enum) {
    platformer: Platformer,
    courtyard: Courtyard,
},

/// What each callback can fail with: reading the scene's kind, then its game's own.
pub const InitError = engine.scene.LoadFormatError || Platformer.InitError || Courtyard.InitError;
pub const UpdateError = Platformer.UpdateError || Courtyard.UpdateError;
pub const RenderError = Platformer.RenderError || Courtyard.RenderError;

pub fn onInit(self: *Game, ctx: application.Context(declaration), start_scene: engine.asset.SceneHandle) InitError!void {
    // Each game is made in place: its world keeps a pointer to its renderer.
    switch (try engine.scene.loadFormat(ctx.allocator, ctx.assets, start_scene)) {
        .scene2d => {
            self.running = .{ .platformer = undefined };
            try self.running.platformer.init(ctx, start_scene);
        },
        .scene3d => {
            self.running = .{ .courtyard = undefined };
            try self.running.courtyard.init(ctx, start_scene);
        },
    }
}

pub fn onDeinit(self: *Game) void {
    switch (self.running) {
        inline else => |*game| game.deinit(),
    }
}

pub fn onUpdate(self: *Game, input: engine.Input, time_step: std.Io.Duration) UpdateError!application.Request {
    // Asked of the host rather than done: the runtime ends the program, the editor stops playing.
    if (input.wasKeyPressed(.escape)) return .quit;
    switch (self.running) {
        inline else => |*game| try game.update(input, time_step),
    }
    return .none;
}

pub fn onRender(self: *Game, frame: engine.rendering.Frame, step_fraction: f32) RenderError!void {
    switch (self.running) {
        inline else => |*game| try game.render(frame, step_fraction),
    }
}

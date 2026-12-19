//! The examples' game: an app that runs whichever scene it is handed — a 2D scene as a platformer
//! (`Platformer.zig`), a 3D scene as a walk through it (`Walk.zig`). It declares the one canvas it
//! draws to and is handed it, its input and the device, and never makes a window. The runtime runs it
//! on the level (`src/root.zig`); the editor runs the same type on the scene it is editing, of either
//! kind.
//!
//! Which game runs is the scene's kind, read from its file before it is loaded
//! (`engine.scene.loadFormat`): each kind is loaded into its own world, drawn by its own renderer.
//! Tab goes to the next example — the level, the courtyard, the cove, the detail test, then the level
//! again, and the level from any other scene — stopping the game running and starting the next on its
//! scene.
//!
//! Each game running plays its sounds into a bus of its own, made as it starts and destroyed as it
//! stops, so whatever it left playing ends with it.

const std = @import("std");
const engine = @import("egg-9");
const application = @import("application");
const asset_names = @import("asset_names");

const Platformer = @import("Platformer.zig");
const Walk = @import("Walk.zig");

const Game = @This();

/// One canvas, `.main` — a window under the runtime, the editor's viewport while it plays — drawn on
/// the GPU, heard through the host's mixer, stepped at 60 Hz, closing ends the game, and it starts on
/// the scene its host names.
pub const declaration: application.Declaration = .{
    .canvases = &.{.main},
    .gpu = true,
    .audio = true,
    .time_step = application.hertz(60),
    .on_close = .quit,
    // A world keeps its drawables resolved from the assets it loaded: a reload would leave them
    // naming destroyed pages.
    .reload_assets = false,
    .start_scene = true,
};

ctx: application.Context(declaration),
/// The scene the game running was started on.
scene: engine.asset.SceneHandle,
/// The game running, by the kind of `scene`; `null` when starting it failed, until Tab starts another.
running: ?Running,
/// The bus the game running plays into, its world's sounds and its listener; `null` with none running.
bus: ?engine.Audio.Bus.Handle,

const Running = union(enum) {
    platformer: Platformer,
    walk: Walk,
};

/// What each callback can fail with: reading a scene's kind, making its bus and starting its game; then
/// the game's own step, or starting the next on Tab; then drawing.
pub const InitError = engine.scene.LoadFormatError || engine.Audio.Error || Platformer.InitError || Walk.InitError;
pub const UpdateError = Platformer.UpdateError || Walk.UpdateError || InitError;
pub const RenderError = Platformer.RenderError || Walk.RenderError;

/// The examples, in the order Tab goes through them.
const examples = [_]engine.asset.SceneHandle{ asset_names.level, asset_names.courtyard, asset_names.cove, asset_names.detail };

pub fn onInit(self: *Game, ctx: application.Context(declaration), start_scene: engine.asset.SceneHandle) InitError!void {
    self.* = .{ .ctx = ctx, .scene = start_scene, .running = null, .bus = null };
    try self.start(start_scene);
}

pub fn onDeinit(self: *Game) void {
    self.stop();
}

/// The game `scene`'s kind runs, started on it, heard through a bus of its own. Each game is made in
/// place: its world keeps a pointer to its renderer. A game that fails to start leaves none running,
/// and no bus.
fn start(self: *Game, scene: engine.asset.SceneHandle) InitError!void {
    self.scene = scene;
    const format = try engine.scene.loadFormat(self.ctx.allocator, self.ctx.assets, scene);
    const bus = try self.ctx.audio().createBus(.{});
    errdefer destroyBus(self.ctx.audio(), bus);
    const audio = self.ctx.audio().viewAt(bus);
    switch (format) {
        .scene2d => {
            self.running = .{ .platformer = undefined };
            self.running.?.platformer.init(self.ctx, scene, audio) catch |err| {
                self.running = null;
                return err;
            };
        },
        .scene3d => {
            self.running = .{ .walk = undefined };
            self.running.?.walk.init(self.ctx, scene, audio) catch |err| {
                self.running = null;
                return err;
            };
        },
    }
    self.bus = bus;
}

/// The game running stopped, its world and renderer freed, then its bus with whatever still plays in
/// it.
fn stop(self: *Game) void {
    if (self.running) |*running| switch (running.*) {
        inline else => |*game| game.deinit(),
    };
    self.running = null;
    if (self.bus) |bus| destroyBus(self.ctx.audio(), bus);
    self.bus = null;
}

/// `bus` destroyed, with everything playing in it. A mixer whose queue has no room for it just now
/// leaves it, silent once its world's sources stopped, until the host's own ends.
fn destroyBus(audio: engine.Audio, bus: engine.Audio.Bus.Handle) void {
    audio.destroyBus(bus) catch |err| std.log.warn("audio: a stopped game's bus is left: {t}", .{err});
}

pub fn onUpdate(self: *Game, input: engine.Input, time_step: std.Io.Duration) UpdateError!application.Request {
    // Asked of the host rather than done: the runtime ends the program, the editor stops playing.
    if (input.wasKeyPressed(.escape)) return .quit;
    if (input.wasKeyPressed(.tab)) {
        const next = for (examples, 0..) |example, index| {
            if (self.scene.eql(example)) break examples[(index + 1) % examples.len];
        } else examples[0];
        self.stop();
        try self.start(next);
        return .none;
    }
    if (self.running) |*running| switch (running.*) {
        inline else => |*game| try game.update(input, time_step),
    };
    return .none;
}

pub fn onRender(self: *Game, frame: engine.rendering.Frame, step_fraction: f32) RenderError!void {
    if (self.running) |*running| switch (running.*) {
        inline else => |*game| try game.render(frame, step_fraction),
    };
}

//! The examples' program: their game, run by the runtime on the window system, GPU backend and audio
//! output its target has, in one window, starting on the level.
//!
//! The game (`game/`) is the app: it declares the canvas it draws to, and the runtime makes it a
//! window. What is the program's alone is the platform it runs on, what that window is — its title and
//! size — and the scene the game starts on, which the editor, hosting the same game in a panel of its
//! own and starting it on the scene being edited, does not share. `app_desc` is what the runtime reads
//! (`project.zon`'s `program`).

const application = @import("application");
const game = @import("game");
const asset_names = @import("asset_names");

pub const app_desc: application.Desc = .{
    .app = game.Game,
    .platform = .{
        .window_system = .{},
        .gpu = .{ .rendering = true, .presentation = true },
        // A mixer and the target's output, which the game's audio is a view of.
        .audio = .{},
    },
    .windows = &.{
        .{ .canvas = .main, .spec = .{ .title = "egg-9 Examples", .size = .{ .width = 1280, .height = 720 } } },
    },
    .start_scene = asset_names.level,
};

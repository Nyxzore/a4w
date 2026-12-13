-- Hyprland Lua Configuration
-- Refer to https://wiki.hypr.land/Configuring/Start/ for documentation

------------------
---- MONITORS ----
------------------

-- Every screen: its preferred resolution and refresh rate, placed and scaled automatically
-- (see https://wiki.hypr.land/configuring/core/monitors/)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "luciole"
local noctalia    = "noctalia msg " -- the shell's command interface, e.g. noctalia msg --help
local menu        = noctalia .. "panel-toggle launcher"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- bar, wallpaper, notifications, lock screen, idle and password pop-ups
    -- (settings in ~/.config/noctalia/config.toml)
    hl.exec_cmd("noctalia")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- Adwaita comes with GTK; without a theme name apps fall back to the bare X11 cursor
hl.env("XCURSOR_THEME", "Adwaita")

-- Java apps (Android Studio, Eclipse) show blank grey windows on tiling
-- window managers without this (see the Arch Wiki "Android" page)
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Colours come from Noctalia's Wits palette, written to ~/.config/hypr/noctalia.lua.
-- That file doesn't exist before Noctalia's first start, so fall back to the same colours here.
-- Keep the exact text require("noctalia"): Noctalia's setup script looks for it and
-- otherwise appends its own line, which breaks the fallback.
-- The active border is a lighter bronze than the palette's primary, so it stands out against the dark blue
local colors = {
    border_active   = "rgb(ad9566)", -- Wits bronze, lightened for contrast
    border_inactive = "rgb(002f4a)", -- Wits dark blue
    shadow          = "rgba(1a1a1aee)",
}
do
    local ok, theme = pcall(function() return require("noctalia") end)
    if ok and type(theme) == "table" and theme.colors then
        colors.border_inactive = theme.colors.surface
    end
end

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 12,

        border_size = 2,

        col = {
            active_border   = colors.border_active,
            inactive_border = colors.border_inactive,
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 0.95,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = colors.shadow,
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },

        -- Wobbly windows: windows jelly-wobble when dragged.
        -- Raise intensity for more wobble, damping to settle faster.
        wobble = {
            enabled   = false,
            intensity = 0.2,   -- default
            stiffness = 200,   -- default; higher = snappier
            damping   = 12,    -- default; higher = less bounce
        },
    },

    animations = {
        enabled = true,
    },
})

-- Animation Beziers
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

-- Animation Assignments
hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint",  style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",        style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint",  style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",        style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 4,    bezier = "easeOutQuint",  style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 4,    bezier = "easeOutQuint",  style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4,    bezier = "easeOutQuint",  style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

-- Layout and misc
hl.config({
    dwindle = {
        preserve_split = true,
    },
    misc = {
        -- No built-in anime wallpaper/logo flashing at login before
        -- Noctalia draws the real one: just this plain colour.
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        background_color        = 0x000000,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "ALT"

-- Core Apps & Window Controls
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))

-- Utilities
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("hyprshot -m region -z --clipboard-only"))

-- Window switcher: hold ALT, press Tab to step through windows, release to pick
-- ("hold": a quick tap jumps straight back to the previous window)
hl.bind(mainMod .. " + tab",         hl.dsp.exec_cmd(noctalia .. "window-switcher hold"))
hl.bind(mainMod .. " + SHIFT + tab", hl.dsp.exec_cmd(noctalia .. "window-switcher hold reverse"))

-- Focus Movement
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch & Move Workspaces (1-10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Window Drag & Resize via Mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Wallpaper
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(noctalia .. "panel-toggle wallpaper"))

-- Lock screen and power menu
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(noctalia .. "session lock"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(noctalia .. "panel-toggle session"))


----------------------
---- WINDOW RULES ----
----------------------

-- Ignore maximize requests from apps, so new windows (kitty, Discord, ...) tile
-- normally instead of opening maximised. From Hyprland's stock example config.
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Noctalia animates its own bar and panels; Hyprland animating them too looks doubled
hl.layer_rule({
    name    = "noctalia-no-anim",
    match   = { namespace = "^noctalia-" },
    no_anim = true,
})

-- Noctalia's settings window floats instead of tiling
hl.window_rule({
    name  = "noctalia-settings-float",
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
})

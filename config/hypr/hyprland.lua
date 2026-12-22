-- Hyprland configuration
-- Documentation: https://wiki.hypr.land/Configuring/Start/

------------------
---- MONITORS ----
------------------

-- All monitors use their preferred mode, with automatic position and scale
-- (see https://wiki.hypr.land/configuring/core/monitors/)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})


------------------
---- PROGRAMS ----
------------------

local terminal    = "kitty"
local fileManager = "luciole"
local noctalia    = "noctalia msg " -- command interface; see noctalia msg --help
local menu        = noctalia .. "panel-toggle launcher"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- Bar, wallpaper, notifications, lock screen, idle and password prompts
    -- (settings in ~/.config/noctalia/config.toml)
    hl.exec_cmd("noctalia")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- Without a theme name, apps fall back to the basic X11 cursor
hl.env("XCURSOR_THEME", "Adwaita")

-- Prevents blank windows in Java apps such as Android Studio on tiling window managers
-- (see the "Android" page on the Arch Wiki)
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Noctalia writes its palette to ~/.config/hypr/noctalia.lua. The file does not exist before
-- Noctalia first starts, so the same colours are defined here as a fallback.
-- Do not change the text require("noctalia"): Noctalia's setup script searches for it and
-- appends its own line if it is missing, which breaks the fallback.
local colors = {
    border_active   = "rgb(c9a96a)", -- light gold
    border_inactive = "rgb(08172b)", -- dark navy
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
        gaps_out = 12, -- same as margin_ends in noctalia/config.toml

        border_size = 2,

        col = {
            active_border   = colors.border_active,
            inactive_border = colors.border_inactive,
        },

        resize_on_border = true, -- drag a window edge to resize it
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = colors.shadow,
        },

        blur = {
            enabled  = true,
            size     = 8,
            passes   = 2,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Animation curves
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

-- Animations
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
        -- Plain background shown until Noctalia draws the wallpaper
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
        kb_layout = "us",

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

local mainMod = "SUPER"

-- Binds with a description appear in the shortcut list (SUPER+/), generated by ~/.config/a4w/shortcuts.sh

-- Apps and window controls
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal), { description = "Open a terminal" })
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close the window" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(), { description = "Toggle fullscreen" })
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager), { description = "Open the file manager" })
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu), { description = "Open the app launcher" })
-- Tapping SUPER opens the launcher
hl.bind(mainMod .. " + SUPER_L", hl.dsp.exec_cmd(menu), { release = true, description = "Open the app launcher" })
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("bash ~/.config/a4w/shortcuts.sh"), { description = "Show this list" })

-- Utilities
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("hyprpicker -a"), { description = "Copy a colour from the screen" })
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("hyprshot -m region -z --clipboard-only"), { description = "Copy a screenshot of an area" })

-- Window switcher: hold ALT and press Tab to step through windows, release to select.
-- A quick tap returns to the previous window.
hl.bind("ALT + tab",         hl.dsp.exec_cmd(noctalia .. "window-switcher hold"), { description = "Switch windows" })
hl.bind("ALT + SHIFT + tab", hl.dsp.exec_cmd(noctalia .. "window-switcher hold reverse"))

-- Focus movement
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }), { description = "Focus the window to the left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus the window to the right" })
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }), { description = "Focus the window above" })
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }), { description = "Focus the window below" })

-- Switch workspace, or move the active window to it (1-10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }),       { description = "Go to workspace " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = "Move the window to workspace " .. i })
end

-- Move and resize windows with the mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd(noctalia .. "media toggle"),                       { locked = true })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd(noctalia .. "media toggle"),                       { locked = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd(noctalia .. "media next"),                         { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd(noctalia .. "media previous"),                     { locked = true })

-- Wallpaper
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(noctalia .. "panel-toggle wallpaper"), { description = "Choose a wallpaper" })

-- Lock screen and power menu
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(noctalia .. "session lock"), { description = "Lock the screen" })
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(noctalia .. "panel-toggle session"), { description = "Power menu" })


----------------------
---- WINDOW RULES ----
----------------------

-- Ignore maximize requests from apps, so new windows tile normally
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Noctalia animates its own bar and panels, so Hyprland's animations are disabled for them
hl.layer_rule({
    name    = "noctalia-no-anim",
    match   = { namespace = "^noctalia-" },
    no_anim = true,
})

-- Blur behind Noctalia's bar and panels
-- (see https://docs.noctalia.dev/noctalia/v5.8.0/compositor-settings/hyprland/)
hl.layer_rule({
    name         = "noctalia-blur",
    match        = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.5,
})

-- Float Noctalia's settings window
hl.window_rule({
    name  = "noctalia-settings-float",
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
})

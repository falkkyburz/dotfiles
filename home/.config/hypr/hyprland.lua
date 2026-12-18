-- vim: set foldmethod=marker foldlevel=0 nowrap:

local util = require("hyprland-util")

-- {{{ monitor

local icc_fn = (os.getenv("HOME") or ("/home/" .. (os.getenv("USER") or ""))) .. "/.local/share/color/profile.icc"
if util.file_exists(icc_fn) then
  hl.monitor({ output = 'eDP-1', mode = 'preferred', position = 'auto', scale = '1', icc=icc_fn })
else
  hl.monitor({ output = 'eDP-1', mode = 'preferred', position = 'auto', scale = '1', })
end
hl.monitor({ output = 'HDMI-A-1', mode = '2560x1440@144', position = 'auto-center-up', scale = '1', })
hl.monitor({ output = '',      mode = 'preferred', position = 'auto-center-up', scale = 'auto', })

-- }}}

-- {{{ variables

local mainMod = 'SUPER'
local menu    = 'hyprlauncher'

-- }}}

-- {{{ autostart

hl.on('hyprland.start', function()
    hl.config({misc = {initial_workspace_tracking = 0}})
    -- System
    hl.exec_cmd('dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE XDG_SESSION_CLASS PATH')
    hl.exec_cmd('systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE XDG_SESSION_CLASS PATH')
    hl.exec_cmd('systemctl --user start hyprland-session.target')
    hl.exec_cmd('/usr/lib/pam_kwallet_init')
    hl.exec_cmd('hypridle')
    hl.exec_cmd('hyprpaper')
    hl.exec_cmd('hyprsunset')
    hl.exec_cmd('hyprpm reload')
    hl.exec_cmd("hyprlauncher -d")
    hl.exec_cmd('swaync')
    hl.exec_cmd('swayosd-server')
    hl.exec_cmd('blueman-applet')
    hl.exec_cmd('/usr/lib/hyprpolkitagent')
    hl.exec_cmd('wl-paste --type text --watch cliphist store')
    hl.exec_cmd('wl-paste --type image --watch cliphist store')
    hl.exec_cmd('udiskie')
    hl.exec_cmd('~/.local/bin/battery-daemon')
    hl.exec_cmd('~/.local/bin/portal-daemon')
    hl.exec_cmd('~/.local/bin/run-minibar.sh')
    hl.exec_cmd('wvkbd-deskintl --hidden')
    hl.config({misc = {initial_workspace_tracking = 1}})

    -- Apps
    hl.exec_cmd('kitty', {workspace = '2 silent'})
    hl.exec_cmd('kitty', {
        workspace = 'special:magic silent',
        float = true,
        center = true,
        size = { '(monitor_w*0.75)', '(monitor_h*0.75)' },
    })
    hl.exec_cmd('helium-browser', {workspace = '1'})
end)

hl.on('hyprland.shutdown', function()
    hl.exec_cmd('systemctl --user stop hyprland-session.target')
end)

-- }}}

-- {{{ env

hl.env('XCURSOR_SIZE',    '24')
hl.env('HYPRCURSOR_SIZE', '24')

-- }}}

-- {{{ general

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 2,
        resize_on_border = false,
        allow_tearing = false,
        layout = 'dwindle',

        col = {
            active_border = {
                colors = { 'rgba(33ccffee)', 'rgba(33ccffee)' },
                angle = 45,
            },
            inactive_border = 'rgba(595959aa)',
        },
    },
})

hl.config({
    gestures = {
        workspace_swipe_touch = false,
    }
})

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})

--hl.config({
--    overview = {
--        only_current_monitor = false,
--        col = {
--            active_border = 'rgba(33ccffee)',
--            inactive_border = 'rgba(595959aa)',
--        },
--        search = {
--            window_prefix = '/',
--            workspace_prefix = '.',
--            default_mode = 'all',
--        },
--    },
--})

-- }}}

-- {{{ decoration / animations

hl.config({
    decoration = {
        rounding = 5,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = 'rgba(1a1a1aee)',
        },
        dim_special = 0.0,
        blur = {
            enabled = true,
            special = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },
})

hl.config({
    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })
hl.animation({ leaf = 'zoomFactor',    enabled = false, speed = 7,    bezier = 'quick' })

--hl.animation({ leaf = "overviewIn",   enabled = true, speed = 5, bezier = "easeOutQuint" })
--hl.animation({ leaf = "overviewOut",  enabled = true, speed = 6, bezier = "quick" })
--hl.animation({ leaf = "overviewMove", enabled = true, speed = 7, bezier = "easeOutQuint" })
--hl.animation({ leaf = "overviewFade", enabled = true, speed = 7, bezier = "almostLinear" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        new_status = 'master',
    },
})

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

-- }}}

-- {{{ misc

hl.config({
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
})

hl.config({
    cursor = {
        inactive_timeout = 2,
    },
})

-- }}}

-- {{{ debug

hl.config({
    debug = {
        -- overlay = false,
        -- damage_blink = false,
        -- gl_debugging = false,
        -- disable_logs = true,
        -- disable_time = true,
        -- damage_tracking = 2,
        -- enable_stdout_logs = false,
        -- manual_crash = 0,
        -- suppress_errors = false,
        -- disable_scale_checks = false,
        -- error_limit = 5,
        -- error_position = 0,
        -- colored_stdout_logs = true,
        -- log_damage = true,
        -- pass = false,
        -- full_cm_proto = false,
        -- ds_handle_same_buffer = true,
        -- ds_handle_same_buffer_fifo = true,
        -- render_solitary_wo_damage = false,
        -- vfr = true,
        -- invalidate_buffers = 1,
        -- invalidate_fp16 = 1,
    },
})

-- }}}

-- {{{ input

hl.config({
    input = {
        kb_layout = 'us',
        kb_variant = '',
        kb_model = '',
        kb_options = 'compose:ralt',
        kb_rules = '',
        repeat_rate = 35,
        repeat_delay = 300,
        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = true,
            scroll_factor = 0.25,
            disable_while_typing = true,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = 'horizontal',
    action = 'workspace',
})

hl.gesture({ fingers = 3, direction = "down", action = function()
    if hl.plugin.hyproverview then
        hl.plugin.hyproverview.overview("close")
    end
end })
-- A short upward flick opens the grid. Keep touching to steer, then lift to focus.
local step = 80
local cancelStep = 55
local x, y, started, moved
hl.gesture({ fingers = 3, direction = "up", action = {
    start = function(e)
        x, y, started, moved = 0, 0, e.time_ms, false
        if hl.plugin.hyproverview then
            hl.plugin.hyproverview.overview("open")
        end
    end,
    update = function(e)
        local view = hl.plugin.hyproverview
        if not started or not (view and view.navigate) then return end
        x = x + e.delta.x
        -- Ignore the initial upward momentum so a flick doesn't choose a window.
        if moved or e.time_ms - started >= 180 then
            y = y + e.delta.y
        else
            y = math.max(0, y + e.delta.y)
        end
        if not moved and e.time_ms - started < 180 and y >= cancelStep and math.abs(x) < cancelStep then
            started = nil
            view.overview("close")
            return
        end
        if math.abs(x) >= step and math.abs(x) >= math.abs(y) then
            view.navigate(x > 0 and "right" or "left")
            x, y, moved = x - (x > 0 and step or -step), 0, true
        elseif math.abs(y) >= step then
            view.navigate(y > 0 and "down" or "up")
            x, y, moved = 0, y - (y > 0 and step or -step), true
        end
    end,
    finish = function(e)
        local view = hl.plugin.hyproverview
        if not view or not started then return end
        if e.cancelled then
            view.overview("close")
        elseif moved then
            view.navigate("accept")
        end
    end,
} })
hl.gesture({ fingers = 3, direction = "up", mods = "SUPER", action = "float" })

hl.device({
    name = 'epic-mouse-v1',
    sensitivity = -0.5,
})

-- }}}

-- {{{ binds

hl.bind(mainMod .. ' + Return',    hl.dsp.exec_cmd('kitty --directory "$(~/.local/bin/terminal-cwd.sh)"'), { description = 'Open terminal' })
hl.bind(mainMod .. ' + SHIFT + Return', hl.dsp.exec_cmd('kitty --directory "$(~/.local/bin/terminal-cwd.sh)"', { float = true, center = true, size = {"(monitor_w*0.75)", "(monitor_h*0.75)"}, stay_focused = true }), { description = 'Open terminal' })
hl.bind(mainMod .. ' + Q',         hl.dsp.window.close(),                                                  { description = 'Close active window' })
hl.bind(
    mainMod .. ' + M',
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
    { description = 'Close hyprland' }
)
hl.bind(mainMod .. ' + E',         hl.dsp.exec_cmd('strata'),                                           { description = 'Open file explorer' })
hl.bind(mainMod .. ' + SHIFT + E', hl.dsp.exec_cmd('kitty --class kitty_ranger --directory "$(~/.local/bin/terminal-cwd.sh)" ranger', {float = true, center = true, size = { "(monitor_w*0.75)", "(monitor_h*0.75)" }, stay_focused = true}), { description = 'Open Ranger file manager' })
hl.bind(mainMod .. ' + D',         hl.dsp.exec_cmd('~/.local/bin/dark-mode.sh'),                        { description = 'Toggle dark/light mode' })
hl.bind(mainMod .. ' + SHIFT + D', hl.dsp.exec_cmd('swaync-client --toggle-dnd'),                      { description = 'Toggle Do Not Disturb' })
hl.bind(mainMod .. ' + CTRL + N',  hl.dsp.exec_cmd('swaync-client --toggle-panel'),                      { description = 'Toggle notification center' })
hl.bind(mainMod .. ' + CTRL + D', function()
    local enabled = not hl.get_config('debug:overlay')
    hl.config({ debug = { overlay = enabled } })
    if not enabled then
        -- Repaint the area previously covered by the debug overlay.
        hl.dispatch(hl.dsp.force_renderer_reload())
    end
end, { description = 'Toggle debug overlay' })
hl.bind(mainMod .. ' + N',         hl.dsp.exec_cmd('kitty --class kitty_wlctl wlctl'),                    { description = 'Open wlctl network manager' })
hl.bind(mainMod .. ' + SHIFT + N', hl.dsp.exec_cmd('nm-connection-editor'),                             { description = 'Open NM Connection Editor' })
hl.bind(mainMod .. ' + R',         hl.dsp.exec_cmd('qalculate-gtk'),                                    { description = 'Open Qalculate' })
hl.bind(mainMod .. ' + I',         hl.dsp.exec_cmd('kitty --class kitty_nmcli nmcli'),                  { description = 'Show network status' })
hl.bind(mainMod .. ' + B',         hl.dsp.exec_cmd('blueman-manager'),                                  { description = 'Open bluetooth manager' })
hl.bind(mainMod .. ' + A',         hl.dsp.exec_cmd('hyprpwcenter'),                                     { description = 'Open audio manager' })
hl.bind(mainMod .. ' + F',         hl.dsp.window.float({ action = 'toggle' }),                          { description = 'Toggle floating window' })
hl.bind(mainMod .. ' + CTRL + F',  hl.dsp.window.pin(),                                                { description = 'Toggle pinned window' })
hl.bind(mainMod .. ' + SHIFT + F', hl.dsp.window.fullscreen(),                                          { description = 'Toggle full screen' })
hl.bind(mainMod .. ' + G',         hl.dsp.group.toggle(),                                               { description = 'Toggle grouping (tabbed)' })
hl.bind(mainMod .. ' + SHIFT + G', hl.dsp.exec_cmd('~/.local/bin/workspace_to_group.sh'),               { description = 'Add all windows to group' })
hl.bind(mainMod .. ' + CTRL + Tab', hl.dsp.group.next(),                                                { description = 'Change tab in group' })
hl.bind(mainMod .. ' + Space',     hl.dsp.exec_cmd(menu),                                               { description = 'Open launcher' })
hl.bind(mainMod .. ' + P',         hl.dsp.window.pseudo(),                                              { description = 'Toggle pseudo tiling' })
hl.bind(mainMod .. ' + SHIFT + S', hl.dsp.layout('togglesplit'),                                        { description = 'Toggle window splitting' })
hl.bind(mainMod .. ' + SHIFT + H', hl.dsp.exec_cmd('kitty --class kitty_btop --hold btop'),             { description = 'Open btop' })
hl.bind(mainMod .. ' + Escape',    hl.dsp.exec_cmd('~/.local/bin/lock-session.sh'),                     { description = 'Lock session' })
hl.bind(mainMod .. ' + Delete',    hl.dsp.exec_cmd('~/.local/bin/hypr-rdp-session reset'),                { locked = true, description = 'Reset display to internal screen' })
local screenshot = 'hyprscreenshot --notify --output-dir "$HOME/Pictures" --filename "screenshot-%Y-%m-%d_%H:%M:%S"'
hl.bind('Print',                   hl.dsp.exec_cmd(screenshot),                                      { description = 'Select and annotate screenshot' })
hl.bind(mainMod .. ' + SHIFT + V', hl.dsp.exec_cmd('~/.local/bin/cliphist_show.sh'),                    { description = 'Open clipboard history' })
hl.bind(mainMod .. ' + V',         hl.dsp.send_shortcut({ mods = 'CTRL SHIFT', key = 'V' }),            { description = 'Paste' })
hl.bind(mainMod .. ' + C',         hl.dsp.send_shortcut({ mods = 'CTRL SHIFT', key = 'C' }),            { description = 'Copy' })
hl.bind(mainMod .. ' + Slash',     hl.dsp.exec_cmd('~/.local/bin/get_binds.sh | hyprlauncher --dmenu'), { description = 'Show keybinds' })
hl.bind(mainMod .. ' + SHIFT + K', hl.dsp.exec_cmd('pkill -RTMIN -x wvkbd-deskintl'),                   { description = 'Toggle screen keyboard' })

hl.bind(mainMod .. ' + ALT + I',   hl.dsp.exec_cmd('~/.local/bin/idle-menu',                            { float = true, center = true, stay_focused = true }), { description = 'Toggle hypridle' })
hl.bind(mainMod .. ' + SHIFT + L', hl.dsp.exec_cmd('~/.local/bin/lock-menu',                            { float = true, center = true, stay_focused = true }), { description = 'Open power menu' })
hl.bind('SHIFT + Print',           hl.dsp.exec_cmd(screenshot),                                      { description = 'Select and annotate screenshot' })
hl.bind('ALT + Print',             hl.dsp.exec_cmd('~/.local/bin/screenrecord-menu',                    { float = true, center = true, stay_focused = true }), { description = 'Take screen recording' })
hl.bind(mainMod .. ' + SHIFT + P', hl.dsp.exec_cmd('~/.local/bin/power-menu',                           { float = true, center = true, stay_focused = true }), { description = 'Open power mode menu' })
hl.bind(mainMod .. ' + W',         hl.dsp.exec_cmd('~/.local/bin/layout-menu',                          { float = true, center = true, stay_focused = true }), { description = 'Hyprland layout menu' })

hl.bind(mainMod .. ' + Left',    hl.dsp.focus({ direction = 'left' }),  { description = 'Move focus left' })
hl.bind(mainMod .. ' + Right',   hl.dsp.focus({ direction = 'right' }), { description = 'Move focus right' })
hl.bind(mainMod .. ' + Up',      hl.dsp.focus({ direction = 'up' }),    { description = 'Move focus up' })
hl.bind(mainMod .. ' + Down',    hl.dsp.focus({ direction = 'down' }),  { description = 'Move focus down' })
hl.bind(mainMod .. ' + H',       util.focus_left,                         { description = 'Move focus left' })
hl.bind(mainMod .. ' + L',       util.focus_right,                        { description = 'Move focus right' })
hl.bind(mainMod .. ' + K',       hl.dsp.focus({ direction = 'up' }),    { description = 'Move focus up' })
hl.bind(mainMod .. ' + J',       hl.dsp.focus({ direction = 'down' }),  { description = 'Move focus down' })

hl.bind(mainMod .. ' + SHIFT + Left',  hl.dsp.window.move({ direction = 'left' }),  { description = 'Move window left' })
hl.bind(mainMod .. ' + SHIFT + Right', hl.dsp.window.move({ direction = 'right' }), { description = 'Move window right' })
hl.bind(mainMod .. ' + SHIFT + Up',    hl.dsp.window.move({ direction = 'up' }),    { description = 'Move window up' })
hl.bind(mainMod .. ' + SHIFT + Down',  hl.dsp.window.move({ direction = 'down' }),  { description = 'Move window down' })
hl.bind(mainMod .. ' + CTRL + H',      hl.dsp.window.move({ direction = 'left' }),  { description = 'Move window left' })
hl.bind(mainMod .. ' + CTRL + L',      hl.dsp.window.move({ direction = 'right' }), { description = 'Move window right' })
hl.bind(mainMod .. ' + CTRL + K',      hl.dsp.window.move({ direction = 'up' }),    { description = 'Move window up' })
hl.bind(mainMod .. ' + CTRL + J',      hl.dsp.window.move({ direction = 'down' }),  { description = 'Move window down' })

hl.bind(mainMod .. ' + ALT + H', hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true, description = 'Decrease window width' })
hl.bind(mainMod .. ' + ALT + L', hl.dsp.window.resize({ x = 40, y = 0, relative = true }),  { repeating = true, description = 'Increase window width' })
hl.bind(mainMod .. ' + ALT + K', hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true, description = 'Decrease window height' })
hl.bind(mainMod .. ' + ALT + J', hl.dsp.window.resize({ x = 0, y = 40, relative = true }),  { repeating = true, description = 'Increase window height' })

for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind(mainMod .. ' + ' .. key,         hl.dsp.focus({ workspace = i }),         { description = 'Switch to workspace ' .. i })
    hl.bind(mainMod .. ' + SHIFT + ' .. key, hl.dsp.window.move({ workspace = i }),   { description = 'Move to workspace ' .. i })
end

hl.bind(mainMod .. ' + Grave', hl.dsp.focus({ workspace = 'previous' }), { description = 'Switch to previous workspace' })

hl.bind(mainMod .. ' + SHIFT + Period', hl.dsp.workspace.move({ monitor = '+1' }), { description = 'Move current workspace to next monitor' })
hl.bind(mainMod .. ' + SHIFT + Comma',  hl.dsp.workspace.move({ monitor = '-1' }), { description = 'Move current workspace to previous monitor' })

hl.bind(mainMod .. ' + S',         hl.dsp.workspace.toggle_special('magic'),               { description = 'Toggle special workspace' })
hl.bind(mainMod .. ' + CTRL + S',  hl.dsp.window.move({ workspace = 'special:magic' }),     { description = 'Move to magic workspace' })

hl.bind(mainMod .. ' + mouse_down',hl.dsp.focus({ workspace = 'e+1' }), { description = 'Scroll workspaces' })
hl.bind(mainMod .. ' + mouse_up',  hl.dsp.focus({ workspace = 'e-1' }), { description = 'Scroll workspaces' })
hl.bind(mainMod .. ' + SHIFT + mouse_down', util.focus_right,  { description = 'Move focus rigth' })
hl.bind(mainMod .. ' + SHIFT + mouse_up',  util.focus_left,  { description = 'Move focus left' })
hl.bind('mouse_right', hl.dsp.focus({ workspace = 'e+1' }), { description = 'Scroll workspaces' })
hl.bind('mouse_left',  hl.dsp.focus({ workspace = 'e-1' }), { description = 'Scroll workspaces' })
hl.bind(mainMod .. ' + mouse_right', hl.dsp.window.move({ workspace = 'r+1' }), { description = 'Move to next workspace' })
hl.bind(mainMod .. ' + mouse_left',  hl.dsp.window.move({ workspace = 'r-1' }), { description = 'Moce to previous workspace' })

hl.bind(mainMod .. ' + mouse:272', hl.dsp.window.drag(),   { mouse = true, description = 'Move with mouse' })
hl.bind(mainMod .. ' + mouse:273', hl.dsp.window.resize(), { mouse = true, description = 'Resize with mouse' })

hl.bind('XF86AudioRaiseVolume',  hl.dsp.exec_cmd('wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+'),       { locked = true, repeating = true, description = 'Volume raise' })
hl.bind('XF86AudioLowerVolume',  hl.dsp.exec_cmd('wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-'),       { locked = true, repeating = true, description = 'Volume lower' })
hl.bind('XF86AudioMute',         hl.dsp.exec_cmd('wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle'), { locked = true, repeating = true, description = 'Output mute toggle' })
hl.bind('XF86AudioMicMute',      hl.dsp.exec_cmd('wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle'),  { locked = true, repeating = true, description = 'Input mute toggle' })
hl.bind('XF86MonBrightnessUp',   hl.dsp.exec_cmd('swayosd-client --brightness raise'),          { locked = true, repeating = true, description = 'Brightness raise' })
hl.bind('XF86MonBrightnessDown', hl.dsp.exec_cmd('swayosd-client --brightness lower'),          { locked = true, repeating = true, description = 'Brightness lower' })

hl.bind('XF86AudioNext',  hl.dsp.exec_cmd('playerctl next'),       { locked = true, description = 'Play next' })
hl.bind('XF86AudioPause', hl.dsp.exec_cmd('playerctl play-pause'), { locked = true, description = 'Pause' })
hl.bind('XF86AudioPlay',  hl.dsp.exec_cmd('playerctl play-pause'), { locked = true, description = 'Play' })
hl.bind('XF86AudioPrev',  hl.dsp.exec_cmd('playerctl previous'),   { locked = true, description = 'Play prev' })

hl.bind('SUPER + Equal', hl.dsp.window.resize({ x = 40, y = 40, relative = true }),   { description = 'Stretch active window' })
hl.bind('SUPER + Minus', hl.dsp.window.resize({ x = -40, y = -40, relative = true }), { description = 'Contract active window' })

-- Alt leaks to the focused app on Hyprland; Electron apps such as OpenCode
-- desktop then focus their menu bar on the lone Alt press and steal the paste.
hl.bind('CTRL + Space', hl.dsp.global('anomaly.hex:dictation'), { description = 'Dictate with Hex'})

hl.bind(mainMod .. ' + Period', hl.dsp.exec_cmd('kitty --class kitty_nvim --hold nvim'), { description = 'Open file Neovim' })

--hl.bind(mainMod .. ' + Tab', util.overview_toggle)
hl.bind(mainMod .. ' + SHIFT + Q', util.zoom_toggle)

-- }}}

-- {{{ submaps

hl.bind(mainMod .. ' + U', hl.dsp.submap('umlaut'), { description = 'Enter umlaut submap' })

hl.define_submap('umlaut', function()
    hl.bind('BracketLeft', util.type_umlaut('U', false))
    hl.bind('Semicolon',   util.type_umlaut('O', false))
    hl.bind('Apostrophe',  util.type_umlaut('A', false))
    hl.bind('SHIFT + BracketLeft', util.type_umlaut('U', true))
    hl.bind('SHIFT + Semicolon',   util.type_umlaut('O', true))
    hl.bind('SHIFT + Apostrophe',  util.type_umlaut('A', true))
    hl.bind('Escape',   hl.dsp.submap('reset'))
end)

-- }}}

-- {{{ windowrules

hl.window_rule({
    name = 'suppress-maximize-events',
    match = { class = '.*' },
    suppress_event = 'maximize',
})

hl.window_rule({
    name = 'fix-xwayland-drags',
    match = {
        class = '^$',
        title = '^$',
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = 'move-hyprland-run',
    match = { class = 'hyprland-run' },
    move = '20 monitor_h-120',
    float = true,
})

hl.window_rule({
    name = 'blueman-manager',
    match = { class = 'blueman-manager' },
    float = true,
    center = true,
    size = 'monitor_w*0.5 monitor_h*0.5',
})
hl.window_rule({
    name = 'nm-connection-editor',
    match = { class = 'nm-connection-editor' },
    float = true,
    center = true,
    size = 'monitor_w*0.25 monitor_h*0.5',
})
hl.window_rule({
    name = 'kitty-touchpad-scroll',
    match = { class = '^kitty' },
    scroll_touchpad = 1.0,
})
hl.window_rule({
    name = 'kitty-wlctl',
    match = { class = 'kitty_wlctl' },
    float = true,
    center = true,
    size = 'monitor_w*0.5 monitor_h*0.75',
})
hl.window_rule({
    name = 'kitty-nmcli',
    match = { class = 'kitty_nmcli' },
    float = true,
    center = true,
    size = 'monitor_w*0.5 monitor_h*0.8',
})
hl.window_rule({
    name = 'kitty-btop',
    match = { class = 'kitty_btop' },
    float = true,
    center = true,
    size = 'monitor_w*0.75 monitor_h*0.75',
})
hl.window_rule({
    name = 'firefox-pip',
    match = { class = 'firefox', title = 'Picture-in-Picture' },
    float = true,
    size = 'monitor_w*0.25 monitor_h*0.25',
    pin = true,
})
hl.window_rule({
    name = 'chromium-pip',
    match = { title = '^Picture in picture$' },
    float = true,
    pin = true,
})
hl.window_rule({
    name = 'localsend',
    match = { class = 'localsend' },
    float = true,
    size = 'monitor_w*0.25 monitor_h*0.5',
})
hl.window_rule({
    name = 'clocks',
    match = { class = 'clocks' },
    float = true,
})
hl.window_rule({
    name = 'kitty-status',
    match = { class = 'kitty_status' },
    float = true,
    center = true,
    size = '350 170',
})
hl.window_rule({
    name = 'qalculate-gtk',
    match = { class = 'qalculate-gtk' },
    float = true,
    center = true,
    size = 'monitor_w*0.5 monitor_h*0.5',
})

-- }}}

-- {{{ plugins

-- Plugins are loaded by hyprpm (see the hyprpm reload call on hyprland.start).

if hl.plugin.hyproverview then
    hl.config({ plugin = {
        -- All options shown with their default values.
        -- Swipe navigation is handled by the hl.gesture callbacks below.
        hyproverview = {
            -- Layout and appearance
            gap_size = 24,
            margin = 48,
            background = '0x66101014',
            background_blur = 2,
            border_col = '0x33FFFFFF',
            hover_border_col = '0xEE66CCFF',
            border_size = 3,

            -- Scope, ordering and opening selection
            monitor_scope = 'all',
            navigation_wrap = 0,
            window_order = 'mru',
            initial_selection = 'first',
            max_windows = 64,
            move_to_overview_monitor = 1,

            -- Workspace tape
            tape_gap = 12,
            tape_margin = 24,
            tape_height = 120,
            tape_position = 'top',
            tape_background = '0xCC1A1A22',
            tape_border_col = '0x33FFFFFF',
            tape_active_border_col = '0xFF66CCFF',
            tape_active_background = '0xCC262633',
            tape_drop_border_col = '0xFFFFCC66',
            tape_drop_background = '0xCC332A1A',
            tape_placeholder_col = '0x661A1A22',
            tape_text_color = '0xFFFFFFFF',
            tape_text_size = 12,
            show_new_workspace = 1,
            tape_show_specials = 0,
            tape_monitor_label = 'off',
            tape_live_previews = 1,

            -- Input and gestures
            drag_threshold = 6,
            gesture_open = 0,
            gesture_open_fingers = 3,
            gesture_open_distance = 60,

            -- Key bindings
            keys_left = 'a,h,left',
            keys_right = 'd,l,right',
            keys_up = 'w,k,up',
            keys_down = 's,j,down',
            keys_go = 'return,enter,space,g,f',
            keys_default_action = '',
            keys_bring = 'b,shift+return,shift+space',
            keys_bring_replace = 'shift+b',
            keys_close = 'escape,q',
            keys_filter_toggle = '/',
            keys_filter_close = 'escape',
            keys_filter_bring = '',
            keys_filter_bring_replace = '',
            keys_filter_left = 'left,super+a',
            keys_filter_right = 'right,super+d',
            keys_filter_up = 'up,super+w',
            keys_filter_down = 'down,super+s',
            keys_filter_clear = '',
            keys_tape_left = '',
            keys_tape_right = '',
            keys_toggle_focus = 'tab,shift+tab',

            -- Window text
            show_window_text = 1,
            window_text_font = 'Sans',
            window_text_size = 14,
            window_text_color = '0xFFFFFFFF',
            window_text_backplate_col = '0x99000000',
            window_text_padding = 6,

            -- Animation
            animation = 'none',
            animation_in_ms = 250,
            animation_out_ms = 180,
            animation_scale = 0.96,
        },
    } })
    hl.bind(mainMod .. ' + Tab', function()
        hl.plugin.hyproverview.overview("toggle")
    end, { description = 'Toggle overview on all monitors' })
end

if hl.plugin.hyprgrass ~= nil then
    hl.config({
        plugin = {
            hyprgrass = {
                edge_margin = 100,
            },
        },
    })

    for _, edge in ipairs({ 'left', 'right' }) do
        hl.plugin.hyprgrass.gesture({
            pattern = {
                kind = 'edge',
                origin = edge,
                direction = 'horizontal',
            },
            action = 'workspace',
        })
    end
end

-- }}}

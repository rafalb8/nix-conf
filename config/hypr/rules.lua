hl.workspace_rule({ workspace = "1", monitor = "", persistent = true })
hl.workspace_rule({ workspace = "2", monitor = "", persistent = true })
hl.workspace_rule({ workspace = "3", monitor = "", persistent = true })
hl.workspace_rule({ workspace = "4", monitor = "", persistent = true })
hl.workspace_rule({ workspace = "5", monitor = "", persistent = true })

-- Noctalia Settings
hl.window_rule({
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size = { 1080, 920 },
})

hl.layer_rule({
    name = "noctalia",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    no_anim = true,
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})

-- Gaming
hl.window_rule({
    name = "steam-dialog",
    match = {
        class = "^(steam)$",
        title = "negative:^(Steam)$",
    },
    float = true,
})

hl.window_rule({
    name = "steam-big-picture",
    match = {
        class = "^(steam)$",
        title = "^(Steam Big Picture Mode)$",
    },
    content = "game",
})

hl.window_rule({
    name = "gamescope",
    match = {
        class = "^.*gamescope.*$",
    },
    content = "game",
})

hl.window_rule({
    name = "game-content",
    match = {
        class = "^(steam_app_.*|cs2|bg3)$",
    },
    content = "game",
})

hl.window_rule({
    name = "games",
    match = {
        content = "game",
    },
    immediate = true,
    no_blur = true,
    no_shadow = true,
    rounding = 0,
    workspace = 3,
    center = true,
})

-- Media
hl.window_rule({
    name = "jellyfin",
    match = {
        class = "^(org.jellyfin.JellyfinDesktop)$",
    },
    content = "video",
})

hl.window_rule({
    name = "mpv",
    match = {
        class = "^(mpv)$",
    },
    content = "video",
    float = true,
})

hl.window_rule({
    name = "firefox-pip",
    match = {
        title = "^(Picture-in-Picture)$",
        class = "^(firefox)$",
    },
    content = "video",
    pin = true,
    float = true,
    size = "640 360",
    move = "monitor_w-window_w-2 32+2",
})

-- Popups
hl.window_rule({
    name = "waybar-tui-popups",
    match = {
        class = "waybar.popup",
    },
    float = true,
    size = "1280 720",
    center = true,
})

hl.window_rule({
    name = "calculator",
    match = {
        class = "^(org.gnome.Calculator)$",
    },
    size = "370 720",
    float = true,
    center = true,
})

hl.window_rule({
    name = "file-picker",
    match = {
        class = "xdg-desktop-portal-gtk",
    },
    float = true,
    center = true,
})

-- Special workspace: adaptive floating/tiling
hl.window_rule({
    name = "discord-magic",
    match = {
        class = "^(discord)$",
    },
    workspace = "special:magic silent",
})

local function update_magic_layout(force)
    local windows = hl.get_workspace_windows("special:magic")
    local should_float = #windows == 1

    for _, win in ipairs(windows) do
        if force or win.floating ~= should_float then
            hl.dispatch(hl.dsp.window.float({
                window = win,
                action = should_float and "set" or "unset",
            }))

            if should_float then
                local monitor = win.monitor

                if monitor then
                    hl.dispatch(hl.dsp.window.resize({
                        window = win,
                        x = math.floor(monitor.width / 4 * 3),
                        y = math.floor(monitor.height / 4 * 3),
                        relative = false,
                    }))

                    hl.dispatch(hl.dsp.window.center({
                        window = win,
                    }))
                end
            end
        end
    end
end

-- Re-evaluate whenever workspace contents change.
for _, event in ipairs({
    "window.open",
    "window.destroy",
    "window.move_to_workspace",
}) do
    hl.on(event, function()
        update_magic_layout(false)
    end)
end

-- Also handle existing windows on reload/startup.
hl.on("config.reloaded", function()
    update_magic_layout(true)
end)

update_magic_layout(true)

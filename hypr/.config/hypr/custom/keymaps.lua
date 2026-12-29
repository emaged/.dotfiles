local home = os.getenv("HOME") or ""

-- Replace conflicting Omarchy defaults.
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + L")
hl.unbind("SUPER + ALT + K")
hl.unbind("SUPER + ALT + L")
hl.unbind("SUPER + SHIFT + W")

-- Keep displaced defaults available alongside the custom shortcuts.
o.bind("SUPER + CTRL + ALT + L", "Cycle workspace layout back", "omarchy-hyprland-workspace-layout-toggle back")
o.bind("SUPER + SHIFT + ALT + W", "Omawrite", { launch = "omawrite" })
o.bind("SUPER + CTRL + M", "Minimize window to the dock", "omarchy-hyprland-window-minimize")

-- The title-bar button and the minimize shortcut both move windows here.
local minimized_workspace = "special:minimized"
local function restore_order(window)
  for _, tag in ipairs(window.tags) do
    local order = tag:match("^restore%-order%-(%d+)$")
    if order then return tonumber(order) end
  end
  return 0
end

local function last_minimized()
  local workspace = hl.get_workspace(minimized_workspace)
  local latest, highest = nil, 0
  if workspace then
    for _, window in ipairs(workspace:get_windows()) do
      local order = restore_order(window)
      if not latest or order > highest then
        latest, highest = window, order
      end
    end
  end
  return latest, highest
end

-- Store the sequence on the windows so their order survives a config reload.
hl.on("window.move_to_workspace", function(window, destination)
  if destination.name == minimized_workspace then
    local _, highest = last_minimized()
    hl.dispatch(hl.dsp.window.tag({ window = window, tag = "+restore-order-" .. (highest + 1) }))
  else
    local order = restore_order(window)
    if order > 0 then
      hl.dispatch(hl.dsp.window.tag({ window = window, tag = "-restore-order-" .. order }))
    end
  end
end)

o.bind("SUPER + ALT + M", "Restore last minimized window", function()
  local destination = hl.get_active_workspace()
  local window = last_minimized()
  if not window or not destination then return end
  hl.dispatch(hl.dsp.window.move({ workspace = destination.addressable_name, window = window }))
  hl.dispatch(hl.dsp.focus({ window = window }))
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = window }))
end)

o.rebind("SUPER + SHIFT + F", "File manager", { launch = "nautilus --new-window" })
o.rebind("SUPER + ALT + SHIFT + F", "File manager (cwd)", {
  launch = 'nautilus --new-window "$(omarchy-cmd-terminal-cwd)"'
})

o.bind("SUPER + SHIFT + V", "VS Code", "code")
o.bind("SUPER + SHIFT + W", "Typora", { launch = "typora --enable-wayland-ime" })

o.bind("SUPER + CTRL + SHIFT + L", "Toggle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("SUPER + CTRL + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + B", "Show key bindings", "omarchy-menu-keybindings")

o.bind("SUPER + ALT + B", "Tmux keybindings", "omarchy-menu-tmux-keybindings")

-- Toggle Hyprbars when the plugin is loaded.
o.bind("SUPER + ALT + T", "Toggle window bars", function()
  hl.config({
    plugin = {
      hyprbars = {
        enabled = not hl.get_config("plugin.hyprbars.enabled"),
      },
    },
  })
end)

-- Vim-style focus movement.
o.bind("SUPER + H", "Move focus left", hl.dsp.focus({ direction = "l" }))
o.bind("SUPER + L", "Move focus right", hl.dsp.focus({ direction = "r" }))
o.bind("SUPER + K", "Move focus up", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + J", "Move focus down", hl.dsp.focus({ direction = "d" }))

-- Vim-style group movement.
o.bind("SUPER + ALT + H", "Move window to group on left", hl.dsp.window.move({ into_group = "l" }))
o.bind("SUPER + ALT + L", "Move window to group on right", hl.dsp.window.move({ into_group = "r" }))
o.bind("SUPER + ALT + K", "Move window to group on top", hl.dsp.window.move({ into_group = "u" }))
o.bind("SUPER + ALT + J", "Move window to group on bottom", hl.dsp.window.move({ into_group = "d" }))

-- Vim-style window movement.
o.bind("SUPER + SHIFT + H", "Move window left", hl.dsp.window.move({ direction = "l" }))
o.bind("SUPER + SHIFT + L", "Move window right", hl.dsp.window.move({ direction = "r" }))
o.bind("SUPER + SHIFT + K", "Move window up", hl.dsp.window.move({ direction = "u" }))
o.bind("SUPER + SHIFT + J", "Move window down", hl.dsp.window.move({ direction = "d" }))

-- Brightness controls.
o.bind("SUPER + F11", "Set brightness to 30%", home .. "/.local/scripts/brightness-off")
o.bind("SUPER + F12", "Set brightness to 100%", home .. "/.local/scripts/brightness-max")

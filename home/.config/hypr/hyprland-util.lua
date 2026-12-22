local M = {}

function M.file_exists(path)
  local f = io.open(path, "r")
  if f ~= nil then
    f:close()
    return true
  end
  return false
end

function M.group_ws()
    local directions = { "u", "r", "d", "l" }
    local active = hl.get_active_window()
    if active == nil then
        return
    end
    local workspace = hl.get_active_monitor().active_workspace
    local windows = hl.get_windows({ workspace = workspace })
    if active.group == nil then
        hl.dispatch(hl.dsp.group.toggle())
    end
    for _, window in pairs(windows) do
        if window.address ~= active.address and window.group == nil then
            for _, direction in pairs(directions) do
                hl.dispatch(hl.dsp.window.move({ window = window, into_group = direction }))
            end
        end
    end
end

function M.ungroup_ws()
    hl.dispatch("moveoutofgroup")
end

function M.focus_left()
    local workspace = hl.get_active_workspace()
    if workspace and workspace.tiled_layout == "monocle" then
        hl.dispatch(hl.dsp.layout("cycleprev"))
    else
        hl.dispatch(hl.dsp.focus({ direction = "left" }))
    end
end

function M.focus_right()
    local workspace = hl.get_active_workspace()
    if workspace and workspace.tiled_layout == "monocle" then
        hl.dispatch(hl.dsp.layout("cyclenext"))
    else
        hl.dispatch(hl.dsp.focus({ direction = "right" }))
    end
end

function M.layout_toggle()
    local workspace = hl.get_active_workspace()
    if not workspace then
        return
    end
    local layout = "dwindle"
    if workspace.tiled_layout == "dwindle" then
        layout = "monocle"
    end
    hl.workspace_rule({ workspace = workspace.addressable_name, layout = layout })
end

function M.overview_toggle()
    hl.config({decoration = {blur = {enabled = hl.get_overview().open}}})
    hl.dispatch(hl.dsp.overview.toggle())
end

function M.zoom_toggle()
    local current = hl.get_config("cursor.zoom_factor")
    hl.config({cursor = {zoom_factor = current == 1 and 3 or 1}})
end

function M.type_umlaut(vowel, uppercase)
    return function()
        hl.dispatch(hl.dsp.send_shortcut({ mods = '', key = 'code:108' }))
        hl.dispatch(hl.dsp.send_shortcut({ mods = 'SHIFT', key = 'Apostrophe' }))
        hl.dispatch(hl.dsp.send_shortcut({ mods = uppercase and 'SHIFT' or '', key = vowel }))
    end
end

return M

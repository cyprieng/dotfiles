-- Supplying hotkeys replaces the global list, so retain the other OmniWM defaults explicitly.
local hotkeys = {
    { id = "focus.left", binding = "Option+H" },
    { id = "focus.down", binding = "Option+J" },
    { id = "focus.up", binding = "Option+K" },
    { id = "focus.right", binding = "Option+L" },
    { id = "move.left", binding = "Control+Option+H" },
    { id = "move.down", binding = "Control+Option+J" },
    { id = "move.up", binding = "Control+Option+K" },
    { id = "move.right", binding = "Control+Option+L" },
    { id = "workspaceBackAndForth", binding = "Option+Tab" },
    { id = "toggleFocusedWindowFloating", binding = "Option+I" },
    { id = "resizeContainerPrimarySpan.shrink", binding = "Control+Option+Minus" },
    { id = "resizeContainerPrimarySpan.grow", binding = "Control+Option+Equal" },

    { id = "moveColumn.left", binding = "Control+Option+Shift+Left Arrow" },
    { id = "moveColumn.right", binding = "Control+Option+Shift+Right Arrow" },
    { id = "moveColumnToFirst", binding = "Control+Option+Home" },
    { id = "moveColumnToLast", binding = "Control+Option+End" },
    { id = "toggleColumnTabbed", binding = "Option+T" },
    { id = "focusColumnFirst", binding = "Option+Home" },
    { id = "focusColumnLast", binding = "Option+End" },
    { id = "moveWindowToWorkspaceUp", binding = "Control+Option+Shift+Up Arrow" },
    { id = "moveWindowToWorkspaceDown", binding = "Control+Option+Shift+Down Arrow" },
    { id = "moveColumnToWorkspaceUp", binding = "Control+Option+Shift+Page Up" },
    { id = "moveColumnToWorkspaceDown", binding = "Control+Option+Shift+Page Down" },
    { id = "focusMonitorNext", binding = "Control+Command+Tab" },
    { id = "focusMonitorLast", binding = "Control+Command+Grave" },
    { id = "toggleFullscreen", binding = "Option+Return" },
    { id = "cycleSizeForward", binding = "Option+Period" },
    { id = "cycleSizeBackward", binding = "Option+Comma" },
    { id = "toggleContainerFullPrimarySpan", binding = "Option+Shift+F" },
    { id = "expandContainerToAvailablePrimarySpan", binding = "Control+Option+F" },
    { id = "resetWindowSecondarySpan", binding = "Control+Option+R" },
    { id = "resizeWindowSecondarySpan.shrink", binding = "Option+Shift+Minus" },
    { id = "resizeWindowSecondarySpan.grow", binding = "Option+Shift+Equal" },
    { id = "balanceSizes", binding = "Option+Shift+B" },
    { id = "undo", binding = "Option+Command+Z" },
    { id = "redo", binding = "Option+Shift+Command+Z" },
    { id = "openCommandPalette", binding = "Hyper+Space" },
    { id = "raiseAllFloatingWindows", binding = "Option+Shift+R" },
    { id = "toggleWorkspaceLayout", binding = "Option+Shift+L" },
    { id = "openMenuAnywhere", binding = "Control+Option+M" },
    { id = "toggleOverview", binding = "Option+Shift+O" },
    { id = "toggleQuakeTerminal", binding = "Option+Grave" },
}

for number = 1, 9 do
    table.insert(hotkeys, { id = "switchWorkspace." .. (number - 1), binding = "Hyper+" .. number })
    table.insert(hotkeys, { id = "moveToWorkspace." .. (number - 1), binding = "Control+Command+" .. number })
    table.insert(hotkeys, { id = "focusColumn." .. (number - 1), binding = "Control+Option+" .. number })
end

return {
    gaps = {
        size = 6,
    },
    focus = {
        crossesMonitorAtEdge = true,
        moveCrossesMonitorAtEdge = true,
    },
    general = {
        defaultLayoutType = "niri",
        -- Karabiner already turns Caps Lock into Hyper.
        systemHyperTrigger = "None",
    },
    hotkeys = hotkeys,
    workspaces = {
        { id = "AD36F001-C57E-41A5-AC1D-DF5249D007F0", name = "1", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "454CECD4-5E9D-4ED1-95D7-979D48817F5F", name = "2", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "BEB842B5-E894-4791-9FD1-397C3CDD3538", name = "3", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "248AA883-2261-4D45-943C-79C0E46A232B", name = "4", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "8B8C45D6-CE9E-41D9-BD50-BE4989D5E3DE", name = "5", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "5953F2BF-A378-4266-91B2-287174C4FA4D", name = "6", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "A7D5E104-6985-4516-8ED5-07F144F2A33D", name = "7", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "0E18F6B0-345A-4078-8B21-33641F07A861", name = "8", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "8D4D711C-2B2F-4FEC-86BF-FA952037738A", name = "9", layoutType = "default", monitorAssignment = { type = "secondary" } },
    },
    statusBar = {
        showWorkspaceName = true,
        useWorkspaceId = true,
        showIcon = true,
        showAppNames = false,
        showLayout = false,
    },
    workspaceBar = {
        enabled = false,
    },
    hiddenBar = {
        enabled = false,
    },
}

local appWorkspaces = {
    { "com.google.Chrome", "1" },
    { "com.superlogical.rex", "2" },
    { "com.anthropic.claudefordesktop", "2" },
    { "com.todesktop.230313mzl4w4u92", "2" },
    { "com.tinyspeck.slackmacgap", "3" },
    { "com.apple.mail", "3" },
    { "com.apple.reminders", "4" },
    { "com.apple.iCal", "4" },
    { "md.obsidian", "5" },
    { "notion.id", "5" },
    { "com.spotify.client", "6" },
}

-- Add routing without replacing OmniWM's built-in app sizing rules.
for _, app in ipairs(appWorkspaces) do
    omniwm.rule({
        bundleId = app[1],
        assignToWorkspace = app[2],
        assignToWorkspaceForAllWindows = true,
    })
end

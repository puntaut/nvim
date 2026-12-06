local spec = {
    { "<leader>b", group = "Buffers" },
    { "<leader>c", group = "Code / LSP" },
    { "<leader>d", group = "Debug" },
    { "<leader>f", group = "Find" },
    { "<leader>g", group = "Git" },
    { "<leader>l", group = "Lazy" },
    { "<leader>t", group = "Test" },
    { "<leader>u", group = "UI Toggles" },
    { "<leader>w", group = "Workspace" },
    { "<leader>x", group = "Diagnostics / Lists" },
}

-- Hide <leader>1..9 from the popup so they don't clutter top-level suggestions
-- (the bindings in bufferline.lua still work as normal)
for i = 1, 9 do
    table.insert(spec, { "<leader>" .. i, hidden = true })
end

return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = "helix",
        show_help = false,
        win = {
            no_overlap = false, -- Don't shrink/crop popup when cursor is near the bottom
            padding = { 0, 1 },
        },
        layout = {
            spacing = 2,
        },
        spec = spec,
    },
    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = false })
            end,
            desc = "Buffer keymaps",
        },
    },
}

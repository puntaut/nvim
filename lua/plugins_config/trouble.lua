local config = function()
    require("trouble").setup({})

    local signs = {
        -- Error = "⨉",
        -- Warn = "△",
        -- Info = "i",
        -- Hint = "?",
        -- Error = "►",
        -- Warn = "►",
        -- Info = "►",
        -- Hint = "►",
        Error = "┃", -- Extremely minimal UI
        Warn = "┃",
        Info = "┃",
        Hint = "┃",
    }

    for type, icon in pairs(signs) do
        local hl = "DiagnosticSign" .. type
        vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
    end
end

return {
    "folke/trouble.nvim",
    event = "BufReadPre",
    cmd = "Trouble",
    config = config,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
        { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Workspace diagnostics (Trouble)" },
        { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics (Trouble)" },
        { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols outline (Trouble)" },
        { "<leader>xr", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "LSP defs / refs (Trouble)" },
        { "<leader>xi", "<cmd>Trouble lsp_incoming_calls toggle focus=false<cr>", desc = "LSP incoming calls (Trouble)" },
        { "<leader>xo", "<cmd>Trouble lsp_outgoing_calls toggle focus=false<cr>", desc = "LSP outgoing calls (Trouble)" },
        { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list (Trouble)" },
        { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location list (Trouble)" },
    },
}

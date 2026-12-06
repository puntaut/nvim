return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>cf",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = { "n", "v" },
            desc = "Format buffer / selection",
        },
        {
            "<leader>uf",
            function()
                vim.g.autoformat = not vim.g.autoformat
                vim.notify("Format on save: " .. (vim.g.autoformat and "ON" or "OFF"))
            end,
            desc = "Toggle format on save",
        },
    },
    opts = {
        formatters_by_ft = {
            python = { "ruff_organize_imports", "ruff_format" },
            c = { "clang-format" },
            cpp = { "clang-format" },
            lua = { "stylua" },
            json = { "prettier" },
            jsonc = { "prettier" },
            verilog = { "verible" },
            systemverilog = { "verible" },
            sh = { "shfmt" },
            bash = { "shfmt" },
        },
        default_format_opts = {
            lsp_format = "fallback",
        },
        format_on_save = function()
            if not vim.g.autoformat then
                return
            end
            return { timeout_ms = 500, lsp_format = "fallback" }
        end,
    },
    init = function()
        vim.g.autoformat = false
        vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
}

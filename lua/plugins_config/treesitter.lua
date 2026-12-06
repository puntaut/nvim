local config = function()
    require("nvim-treesitter.configs").setup({
        auto_install = true,
        ensure_installed = { "c", "cpp", "java", "lua", "vim", "vimdoc", "python", "json", "json5", "bash", "verilog" },
        textobjects = {
            select = {
                enable = true,
                lookahead = true,
                keymaps = {
                    ["if"] = { query = "@function.inner", desc = "Inner function" },
                    ["af"] = { query = "@function.outer", desc = "Outer function" },
                    ["ic"] = { query = "@class.inner", desc = "Inner class" },
                    ["ac"] = { query = "@class.outer", desc = "Outer class" },
                    ["ia"] = { query = "@parameter.inner", desc = "Inner parameter" },
                    ["aa"] = { query = "@parameter.outer", desc = "Outer parameter" },
                },
                include_surrounding_whitespace = false,
            },
            move = {
                enable = true,
                set_jump = true,
                goto_next_start = {
                    ["]f"] = { query = "@function.outer", desc = "Next function start" },
                    ["]c"] = { query = "@class.outer", desc = "Next class start" },
                    ["]a"] = { query = "@parameter.inner", desc = "Next parameter start" },
                },
                goto_previous_start = {
                    ["[f"] = { query = "@function.outer", desc = "Previous function start" },
                    ["[c"] = { query = "@class.outer", desc = "Previous class start" },
                    ["[a"] = { query = "@parameter.inner", desc = "Previous parameter start" },
                },
                goto_next_end = {
                    ["]F"] = { query = "@function.outer", desc = "Next function end" },
                    ["]C"] = { query = "@class.outer", desc = "Next class end" },
                    ["]A"] = { query = "@parameter.inner", desc = "Next parameter end" },
                },
                goto_previous_end = {
                    ["[F"] = { query = "@function.outer", desc = "Previous function end" },
                    ["[C"] = { query = "@class.outer", desc = "Previous class end" },
                    ["[A"] = { query = "@parameter.inner", desc = "Previous parameter end" },
                },
            },
        },
        incremental_selection = {
            enable = false,
            keymaps = {
                node_incremental = "v",
                node_decremental = "V",
                init_selection = false,
                scope_incremental = false,
            },
        },
        sync_install = false,
        ignore_install = {},
        modules = {},
        highlight = {
            enable = true,
        },
        indent = {
            enable = false,
            use_languagetree = true,
        },
    })
end

return {
    {
        "nvim-treesitter/nvim-treesitter",
        config = config,
    },
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "backdround/improved-ft.nvim",
        },
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        event = "BufReadPre",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        opts = {
            enable = true,
            max_lines = 3,
            trim_scope = "outer",
        },
        keys = {
            {
                "<leader>uc",
                function()
                    require("treesitter-context").toggle()
                end,
                desc = "Toggle treesitter context",
            },
        },
    },
}

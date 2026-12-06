return {
    "nvim-neotest/neotest",
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "antoinemadec/FixCursorHold.nvim",
        "nvim-treesitter/nvim-treesitter",
        "nvim-neotest/neotest-python",
        "alfaix/neotest-gtest",
    },
    keys = {
        { "<leader>tr", function() require("neotest").run.run() end, desc = "Run nearest test" },
        { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run current file tests" },
        { "<leader>ta", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run all tests" },
        {
            "<leader>td",
            function()
                pcall(require, "dap")
                require("neotest").run.run({ strategy = "dap" })
            end,
            desc = "Debug nearest test",
        },
        { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run last test" },
        { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle test summary" },
        {
            "<leader>to",
            function()
                require("neotest").output.open({ enter = true, auto_close = true })
            end,
            desc = "Show test output",
        },
        { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle test output panel" },
        { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop test run" },
        {
            "]t",
            function()
                require("neotest").jump.next({ status = "failed" })
            end,
            desc = "Next failed test",
        },
        {
            "[t",
            function()
                require("neotest").jump.prev({ status = "failed" })
            end,
            desc = "Previous failed test",
        },
    },
    config = function()
        require("neotest").setup({
            adapters = {
                require("neotest-python")({
                    dap = { justMyCode = false },
                    runner = "pytest",
                }),
                require("neotest-gtest").setup({}),
            },
            status = { virtual_text = true },
            output = { open_on_run = true },
            quickfix = {
                open = function()
                    local ok, trouble = pcall(require, "trouble")
                    if ok then
                        trouble.open({ mode = "quickfix", focus = false })
                    else
                        vim.cmd("copen")
                    end
                end,
            },
        })
    end,
}

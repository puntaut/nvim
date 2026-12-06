local config = function()
    require("gitsigns").setup({
        signs = {
            add          = { text = "┃" },
            change       = { text = "┃" },
            delete       = { text = "⎽" },
            topdelete    = { text = "⎺" },
            changedelete = { text = "~" },
            untracked    = { text = " " },
            -- untracked    = { text = '┋' },
        },
        signcolumn = true,
        numhl = false,
        linehl = false,
        word_diff = false,
        watch_gitdir = {
            follow_files = true,
        },
        attach_to_untracked = true,
        current_line_blame = false,
        current_line_blame_opts = {
            virt_text = true,
            virt_text_pos = "eol",
            delay = 1000,
            ignore_whitespace = false,
        },
        current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
        sign_priority = 6,
        update_debounce = 100,
        status_formatter = nil,
        max_file_length = 40000,
        preview_config = {
            border = "single",
            style = "minimal",
            relative = "cursor",
            row = 0,
            col = 1,
        },
        on_attach = function(bufnr)
            local gs = require("gitsigns")
            local function map(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
            end

            -- Hunk navigation
            map("n", "]h", function()
                if vim.wo.diff then
                    vim.cmd.normal({ "]c", bang = true })
                else
                    gs.nav_hunk("next")
                end
            end, "Next git hunk")

            map("n", "[h", function()
                if vim.wo.diff then
                    vim.cmd.normal({ "[c", bang = true })
                else
                    gs.nav_hunk("prev")
                end
            end, "Previous git hunk")

            -- Actions (<leader>g)
            map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
            map("v", "<leader>gs", function()
                gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
            end, "Stage selected hunk")
            map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
            map("v", "<leader>gr", function()
                gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
            end, "Reset selected hunk")
            map("n", "<leader>gS", gs.stage_buffer, "Stage buffer")
            map("n", "<leader>gR", gs.reset_buffer, "Reset buffer")
            map("n", "<leader>gu", gs.undo_stage_hunk, "Undo stage hunk")
            map("n", "<leader>gp", gs.preview_hunk, "Preview hunk")
            map("n", "<leader>gb", function()
                gs.blame_line({ full = true })
            end, "Blame line")
            map("n", "<leader>gd", gs.diffthis, "Diff this")
            map("n", "<leader>gD", function()
                gs.diffthis("~")
            end, "Diff this (~)")

            -- UI Toggle (<leader>u)
            map("n", "<leader>ub", gs.toggle_current_line_blame, "Toggle inline git blame")

            -- Textobject
            map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select git hunk")
        end,
    })
end

return {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPre",
    config = config,
}

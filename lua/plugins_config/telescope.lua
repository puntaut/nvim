local config = function()
    local telescope = require("telescope")
    local builtin = require('telescope.builtin')

    telescope.setup {
        defaults = {
            borderchars = {
                -- "─", "│", "─", "│", "╭", "╮", "╯", "╰"
                " ", " ", " ", " ", " ", " ", " ", " "
            },
            mappings = {
            },
            vimgrep_arguments = {
                "rg",
                "-L",
                "--color=never",
                "--no-heading",
                "--with-filename",
                "--line-number",
                "--column",
                "--smart-case",
                "--fixed-strings",
            },
            -- path_display = {
            --     shorten = 4,
            --     shorten_exclude = { 'start' },
            --     truncate = 4,
            --     use_ellipsis = true
            -- },
            selection_caret = "  ",
            entry_prefix = "  ",
            sorting_strategy = "ascending",
            layout_strategy = "horizontal",
            layout_config = {
                horizontal = {
                    prompt_position = "top",
                    preview_width = 0.55,
                    results_width = 0.8,
                },
                vertical = {
                    mirror = false,
                },
                width = 0.80,
                height = 0.80,
                preview_cutoff = 120,
            },
        },
        pickers = {
        },
        extensions = {
            fzf = {
                fuzzy = false,                  -- false will only do exact matching
                override_generic_sorter = true, -- override the generic sorter
                override_file_sorter = true,    -- override the file sorter
                case_mode = "smart_case",       -- or "ignore_case" or "respect_case"
                -- the default case_mode is "smart_case"
            },
            ["ui-select"] = {
                require("telescope.themes").get_dropdown {
                    -- even more opts
                }

                -- pseudo code / specification for writing custom displays, like the one
                -- for "codeactions"
                -- specific_opts = {
                --   [kind] = {
                --     make_indexed = function(items) -> indexed_items, width,
                --     make_displayer = function(widths) -> displayer
                --     make_display = function(displayer) -> function(e)
                --     make_ordinal = function(e) -> string
                --   },
                --   -- for example to disable the custom builtin "codeactions" display
                --      do the following
                --   codeactions = false,
                -- }
            }
        }
    }
    telescope.load_extension("fzf")
    telescope.load_extension("ui-select")

    local map = vim.keymap.set
    map("n", "<leader>/", builtin.current_buffer_fuzzy_find, { desc = "Fuzzy find in buffer" })
    map("n", "<leader>f/", builtin.current_buffer_fuzzy_find, { desc = "Fuzzy find in buffer" })
    map("n", "<leader>f.", builtin.resume, { desc = "Resume last picker" })
    map("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
    map("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
    map("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
    map("n", "<leader>fr", builtin.oldfiles, { desc = "Recent files" })
    map("n", "<leader>fj", builtin.jumplist, { desc = "Jumplist" })
    map("n", "<leader>fk", builtin.keymaps, { desc = "Keymaps" })
    map("n", "<leader>fc", builtin.command_history, { desc = "Command history" })
    map("n", "<leader>fp", builtin.pickers, { desc = "Previous pickers" })
    map("n", "<leader>fd", builtin.diagnostics, { desc = "Diagnostics" })
    map("n", "<leader>fs", builtin.lsp_document_symbols, { desc = "LSP document symbols" })
    map("n", "<leader>fS", builtin.lsp_dynamic_workspace_symbols, { desc = "LSP workspace symbols" })
    map("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
end

return {
    -- Fuzzy Finder
    "nvim-telescope/telescope.nvim",
    config = config,
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-telescope/telescope-ui-select.nvim",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
}

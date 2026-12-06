local config = function()
    require('lualine').setup {
        options = {
            icons_enabled = true,
            theme = 'auto',
            -- component_separators = { left = '', right = ''},
            -- section_separators = { left = '', right = ''},
            component_separators = { left = '', right = '' },
            section_separators = { left = '', right = '' },
            disabled_filetypes = {
                statusline = {},
                winbar = {},
            },
            ignore_focus = {},
            always_divide_middle = true,
            globalstatus = false,
            refresh = {
                statusline = 1000,
                tabline = 1000,
                winbar = 1000,
            }
        },
        sections = {
            lualine_a = { 'mode' },
            lualine_b = {
                'branch',
                'diff',
                {
                    'diagnostics',
                    sections = { 'error' },
                    padding = { left = 1, right = 0 },
                    on_click = function(_, button)
                        if button == 'l' then
                            require('trouble').toggle({
                                mode = 'diagnostics',
                                filter = { buf = 0, severity = vim.diagnostic.severity.ERROR },
                            })
                        elseif button == 'r' then
                            require('trouble').toggle({
                                mode = 'diagnostics',
                                filter = { severity = vim.diagnostic.severity.ERROR },
                            })
                        end
                    end,
                },
                {
                    'diagnostics',
                    sections = { 'warn', 'info', 'hint' },
                    padding = { left = 1, right = 1 },
                    on_click = function(_, button)
                        if button == 'l' then
                            require('trouble').toggle({
                                mode = 'diagnostics',
                                filter = { buf = 0 },
                            })
                        elseif button == 'r' then
                            require('trouble').toggle({
                                mode = 'diagnostics',
                            })
                        end
                    end,
                },
            },
            lualine_c = { { 'filename', path = 3 } },
            lualine_x = {
                {
                    require("noice").api.status.message.get_hl,
                    cond = require("noice").api.status.message.has,
                },
                {
                    require("noice").api.status.mode.get,
                    cond = require("noice").api.status.mode.has
                },
                --[[ 'encoding', 'fileformat',]] 'filetype' },
            lualine_y = { --[[ 'filetype', ]] 'progress'},
            lualine_z = { 'location' }
        },
        inactive_sections = {
            lualine_a = {},
            lualine_b = {},
            lualine_c = { 'filename' },
            lualine_x = { 'location' },
            lualine_y = {},
            lualine_z = {}
        },
        tabline = {},
        winbar = {},
        inactive_winbar = {},
        extensions = {}
    }
end

return {
    'nvim-lualine/lualine.nvim',
    config = config,
    dependencies = { 'nvim-tree/nvim-web-devicons' }
}

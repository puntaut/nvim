local config = function()
    require("various-textobjs").setup {
        keymaps = {
            useDefaults = false,
        },
    }

    local keymap = vim.keymap.set

    -- Indentation
    keymap({ "o", "x" }, "ii", "<cmd>lua require('various-textobjs').indentation('inner', 'inner')<CR>", { desc = "Inner indentation" })
    keymap({ "o", "x" }, "ai", "<cmd>lua require('various-textobjs').indentation('outer', 'outer')<CR>", { desc = "Outer indentation" })

    -- Subword
    keymap({ "o", "x" }, "iS", "<cmd>lua require('various-textobjs').subword('inner')<CR>", { desc = "Inner subword" })
    keymap({ "o", "x" }, "aS", "<cmd>lua require('various-textobjs').subword('outer')<CR>", { desc = "Outer subword" })

    -- Line
    keymap({ "o", "x" }, "il", "<cmd>lua require('various-textobjs').lineCharacterwise(true)<CR>", { desc = "Inner line" })
    keymap({ "o", "x" }, "al", "<cmd>lua require('various-textobjs').lineCharacterwise(false)<CR>", { desc = "Outer line" })

    -- Rest of Paragraph
    keymap({ "o", "x" }, "rp", "<cmd>lua require('various-textobjs').restOfParagraph()<CR>", { desc = "Rest of paragraph" })

    -- Rest of Indentation
    keymap({ "o", "x" }, "ri", "<cmd>lua require('various-textobjs').restOfIndentation()<CR>", { desc = "Rest of indentation" })

    -- Entire Buffer
    keymap({ "o", "x" }, "gG", "<cmd>lua require('various-textobjs').entireBuffer()<CR>", { desc = "Entire buffer" })
end

return {
    "chrisgrieser/nvim-various-textobjs",
    lazy = false,
    config = config,
}

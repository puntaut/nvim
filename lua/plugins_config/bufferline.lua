local options = {
    mode = "buffers",
    separator_style = "slant",
    always_show_bufferline = false,
}

local function delete_buffer()
    local cur = vim.api.nvim_get_current_buf()
    if vim.bo[cur].modified then
        vim.notify("Buffer has unsaved changes", vim.log.levels.WARN)
        return
    end

    local listed = vim.tbl_filter(function(b)
        return vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted and b ~= cur
    end, vim.api.nvim_list_bufs())

    local alt = vim.fn.bufnr("#")
    local target
    if #listed > 0 then
        target = (alt > 0 and alt ~= cur and vim.bo[alt].buflisted) and alt or listed[1]
    else
        target = vim.api.nvim_create_buf(true, false)
    end

    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_buf(win) == cur then
            vim.api.nvim_win_set_buf(win, target)
        end
    end

    if vim.api.nvim_buf_is_valid(cur) then
        vim.api.nvim_buf_delete(cur, { force = false })
    end
end

local config = function()
    require("bufferline").setup({ options = options })

    local map = vim.keymap.set

    -- Pick Buffer by Number
    for i = 1, 9 do
        map("n", "<leader>" .. i, "<cmd>BufferLineGoToBuffer " .. i .. "<CR>", { desc = "Go to buffer " .. i })
    end

    -- Cycle Buffers (frees `{` and `}` for paragraph motions)
    map("n", "[b", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
    map("n", "]b", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })

    -- Reorder Buffers (replaces `<C-[>` which collided with `<Esc>`)
    map("n", "[B", "<cmd>BufferLineMovePrev<CR>", { desc = "Move buffer left" })
    map("n", "]B", "<cmd>BufferLineMoveNext<CR>", { desc = "Move buffer right" })

    -- Manage Buffers (<leader>b)
    map("n", "<leader>bd", delete_buffer, { desc = "Delete buffer (keep layout)" })
    map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", { desc = "Close other buffers" })
    map("n", "<leader>bp", "<cmd>BufferLineTogglePin<CR>", { desc = "Toggle pin buffer" })
    map("n", "<leader>bP", "<cmd>BufferLineGroupClose ungrouped<CR>", { desc = "Close unpinned buffers" })
    map("n", "<leader>bl", "<cmd>BufferLineCloseLeft<CR>", { desc = "Close buffers to the left" })
    map("n", "<leader>br", "<cmd>BufferLineCloseRight<CR>", { desc = "Close buffers to the right" })
end

return {
    {
        "akinsho/bufferline.nvim",
        dependencies = "nvim-tree/nvim-web-devicons",
        config = config,
    },
}

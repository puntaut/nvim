local map = vim.keymap.set

-- Remove Neovim 0.11 default gr* LSP maps so buffer-local `gr` triggers immediately without timeout delay
pcall(vim.keymap.del, "n", "grn")
pcall(vim.keymap.del, { "n", "x" }, "gra")
pcall(vim.keymap.del, "n", "grr")
pcall(vim.keymap.del, "n", "gri")
pcall(vim.keymap.del, "n", "grt")

-- Clear Search Highlight
map({ "n", "x" }, "\\", "<cmd>nohlsearch<cr>", { silent = true, desc = "Clear search highlight" })

-- Window Navigation
map("n", "<C-h>", "<C-w>h", { silent = true, desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { silent = true, desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { silent = true, desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { silent = true, desc = "Go to right window" })

-- Window Resizing
map("n", "<C-Up>", "<cmd>resize +2<cr>", { silent = true, desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { silent = true, desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -4<cr>", { silent = true, desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +4<cr>", { silent = true, desc = "Increase window width" })

-- Change In Word / Subword Using Enter (black-hole register, normal editable buffers only)
map("n", "<CR>", function()
    if vim.bo.buftype == "" and vim.bo.modifiable and vim.fn.getcmdwintype() == "" then
        return '"_ciw'
    end
    return "<CR>"
end, { expr = true, silent = true, desc = "Change inner word" })
map("n", "<S-CR>", '"_c<cmd>lua require("various-textobjs").subword("inner")<CR>', { silent = true, desc = "Change inner subword" })

-- Centered Block & Search Navigation
map("n", "{", "{zz", { silent = true, desc = "Previous paragraph (centered)" })
map("n", "}", "}zz", { silent = true, desc = "Next paragraph (centered)" })
map("n", "(", "(zz", { silent = true, desc = "Previous sentence (centered)" })
map("n", ")", ")zz", { silent = true, desc = "Next sentence (centered)" })
map("n", "n", "nzz", { silent = true, desc = "Next search result (centered)" })
map("n", "N", "Nzz", { silent = true, desc = "Previous search result (centered)" })

-- Delete / Change Without Polluting Clipboard
map({ "n", "x" }, "D", '"_d', { silent = true, desc = "Delete (black-hole)" })
map("n", "DD", '"_dd', { silent = true, desc = "Delete line (black-hole)" })
map({ "n", "x" }, "c", '"_c', { silent = true, desc = "Change (black-hole)" })
map("n", "cc", '"_cc', { silent = true, desc = "Change line (black-hole)" })

-- Macros
map("n", "@", "@@", { silent = true, desc = "Repeat last macro" })
map("n", "Q", "@q", { silent = true, desc = "Run macro q" })

-- Yank to System Clipboard (keeping cursor position in visual mode)
map("x", "Y", 'ma"+y`a', { silent = true, desc = "Yank selection to clipboard" })
map("n", "Y", '"+y', { silent = true, desc = "Yank to clipboard" })
map("n", "YY", '"+yy', { silent = true, desc = "Yank line to clipboard" })
map("x", "y", "may`a", { silent = true, desc = "Yank selection (keep cursor)" })

-- Disable J (K is preserved for LSP hover)
map({ "n", "x" }, "J", "<Nop>", { silent = true, desc = "Disabled" })

-- Save Buffer
map({ "n", "x", "i", "s" }, "<D-s>", "<Cmd>update<CR>", { silent = true, desc = "Save buffer" })

-- Diagnostics Navigation
map("n", "[d", function()
    vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
    vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "[e", function()
    vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR, float = true })
end, { desc = "Previous error" })
map("n", "]e", function()
    vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR, float = true })
end, { desc = "Next error" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- UI Toggles (<leader>u)
map("n", "<leader>uv", function()
    local config = vim.diagnostic.config()
    local enabled = config.virtual_text ~= false and config.virtual_text ~= nil
    vim.diagnostic.config({
        virtual_text = enabled and false or {
            current_line = true,
            spacing = 2,
            prefix = "●",
        },
    })
    print("Diagnostic Text: " .. (enabled and "OFF" or "ON"))
end, { desc = "Toggle diagnostic virtual text" })

map("n", "<leader>uh", function()
    local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
end, { desc = "Toggle inlay hints" })

map("n", "<leader>ud", function()
    local enabled = vim.diagnostic.is_enabled({ bufnr = 0 })
    vim.diagnostic.enable(not enabled, { bufnr = 0 })
end, { desc = "Toggle diagnostics" })

map("n", "<leader>uw", function()
    vim.wo.wrap = not vim.wo.wrap
end, { desc = "Toggle line wrap" })

-- Insert Mode macOS-Style Navigation
map("i", "<M-BS>", "<C-w>", { silent = true, desc = "Delete previous word" })
map("i", "<M-Left>", "<C-o>b", { silent = true, desc = "Move word backward" })
map("i", "<M-Right>", "<C-o>w", { silent = true, desc = "Move word forward" })
map("i", "<D-Left>", "<C-o>0", { silent = true, desc = "Move to line start" })
map("i", "<D-Right>", "<C-o>$", { silent = true, desc = "Move to line end" })
map("i", "<D-Up>", "<C-o>gg<C-o>0", { silent = true, desc = "Move to file start" })
map("i", "<D-Down>", "<C-o>G<C-o>$", { silent = true, desc = "Move to file end" })

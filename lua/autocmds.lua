local autocmd = vim.api.nvim_create_autocmd

local function augroup(name)
    return vim.api.nvim_create_augroup("User" .. name, { clear = true })
end

-- Highlight yanked text briefly (pairs with cursor-preserving visual yank)
autocmd("TextYankPost", {
    group = augroup("HighlightYank"),
    callback = function()
        vim.hl.on_yank({ timeout = 150 })
    end,
})

-- Restore last cursor position when reopening a file
autocmd("BufReadPost", {
    group = augroup("LastLoc"),
    callback = function(event)
        local exclude = { "gitcommit", "gitrebase" }
        local buf = event.buf
        if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].last_loc_restored then
            return
        end
        vim.b[buf].last_loc_restored = true
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Close utility / read-only windows with `q` and keep them out of bufferline
autocmd("FileType", {
    group = augroup("CloseWithQ"),
    pattern = {
        "checkhealth",
        "dap-float",
        "help",
        "lspinfo",
        "man",
        "neotest-output",
        "neotest-output-panel",
        "neotest-summary",
        "notify",
        "qf",
        "query",
        "startuptime",
        "tsplayground",
    },
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(event.buf) then
                return
            end
            vim.keymap.set("n", "q", "<cmd>silent! close<cr>", {
                buffer = event.buf,
                silent = true,
                desc = "Close window",
            })
        end)
    end,
})

-- Reload files changed outside Neovim
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    group = augroup("Checktime"),
    callback = function()
        if vim.bo.buftype ~= "nofile" and vim.fn.getcmdwintype() == "" then
            vim.cmd("checktime")
        end
    end,
})

-- Auto-create missing parent directories when saving a file
autocmd("BufWritePre", {
    group = augroup("AutoCreateDir"),
    callback = function(event)
        if event.match:match("^%w%w+:[\\/][\\/]") then
            return
        end
        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
})

-- Equalize split sizes when the terminal window is resized
autocmd("VimResized", {
    group = augroup("ResizeSplits"),
    callback = function()
        local current_tab = vim.fn.tabpagenr()
        vim.cmd("tabdo wincmd =")
        vim.cmd("tabnext " .. current_tab)
    end,
})

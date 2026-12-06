local config = function()
    local capabilities = require("blink.cmp").get_lsp_capabilities()

    -- Python (basedpyright for types/hover + ruff for fast linting/imports)
    vim.lsp.config("basedpyright", {
        capabilities = capabilities,
        settings = {
            basedpyright = {
                disableOrganizeImports = true, -- Handled by ruff
                analysis = {
                    typeCheckingMode = "standard", -- Avoids "recommended" spam (100+ pedantic warnings)
                    inlayHints = {
                        callArgumentNames = false, -- Hides noisy `key=`, `value=` inline labels
                        genericTypes = false,
                    },
                    diagnosticSeverityOverrides = {
                        -- Handled by ruff (avoids duplicate diagnostics)
                        reportUnusedImport = "none",
                        reportUnusedVariable = "none",
                        reportDuplicateImport = "none",
                        -- Suppress overly pedantic warnings
                        reportUnusedCallResult = "none",
                        reportUnannotatedClassAttribute = "none",
                    },
                },
            },
        },
    })
    vim.lsp.enable("basedpyright")

    vim.lsp.config("ruff", {
        capabilities = capabilities,
    })
    vim.lsp.enable("ruff")

    -- JSON (with SchemaStore schemas)
    local json_schemas = {}
    local ok_schema, schemastore = pcall(require, "schemastore")
    if ok_schema then
        json_schemas = schemastore.json.schemas()
    end
    vim.lsp.config("jsonls", {
        capabilities = capabilities,
        settings = {
            json = {
                schemas = json_schemas,
                validate = { enable = true },
            },
        },
    })
    vim.lsp.enable("jsonls")

    -- Java is handled by mfussenegger/nvim-jdtls in ftplugin/java.lua

    -- C/C++ (enhanced for clangd_extensions.nvim)
    local clangd_capabilities = vim.tbl_deep_extend("force", {}, capabilities, {
        offsetEncoding = { "utf-16" },
    })
    vim.lsp.config("clangd", {
        capabilities = clangd_capabilities,
        cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
        },
        filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
        init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
        },
    })
    vim.lsp.enable("clangd")

    -- SystemVerilog (svls for LSP; verible formatter is configured in conform.lua)
    -- Uncomment the verible block below if you want to use verible-verilog-ls alongside/instead of svls.
    vim.lsp.config("svls", {
        capabilities = capabilities,
        filetypes = { "verilog", "systemverilog" },
    })
    vim.lsp.enable("svls")

    -- vim.lsp.config("verible", {
    --     capabilities = capabilities,
    --     filetypes = { "verilog", "systemverilog" },
    -- })
    -- vim.lsp.enable("verible")

    -- Lua (Neovim runtime/plugin types are provided by folke/lazydev.nvim)
    vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
            Lua = {
                runtime = {
                    version = "LuaJIT",
                },
                hint = {
                    enable = true,
                },
                workspace = {
                    checkThirdParty = false,
                },
                telemetry = {
                    enable = false,
                },
            },
        },
    })
    vim.lsp.enable("lua_ls")

    local hl_group = vim.api.nvim_create_augroup("UserLspHighlight", { clear = true })

    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = function(ev)
            vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"
            local client = vim.lsp.get_client_by_id(ev.data.client_id)

            -- Let basedpyright handle hover so ruff doesn't shadow type docs
            if client and client.name == "ruff" then
                client.server_capabilities.hoverProvider = false
            end

            -- Highlight all references of symbol under cursor on CursorHold
            if client and client:supports_method("textDocument/documentHighlight") then
                vim.api.nvim_clear_autocmds({ group = hl_group, buffer = ev.buf })
                vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                    group = hl_group,
                    buffer = ev.buf,
                    callback = vim.lsp.buf.document_highlight,
                })
                vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                    group = hl_group,
                    buffer = ev.buf,
                    callback = vim.lsp.buf.clear_references,
                })
            end

            local function map(mode, lhs, rhs, desc, extra)
                local opts = vim.tbl_extend("force", { buffer = ev.buf, desc = desc }, extra or {})
                vim.keymap.set(mode, lhs, rhs, opts)
            end

            local function telescope_or(picker, fallback)
                return function()
                    local ok, builtin = pcall(require, "telescope.builtin")
                    if ok and builtin[picker] then
                        builtin[picker]()
                    else
                        fallback()
                    end
                end
            end

            -- Go-To Navigation (g* and K)
            map("n", "gd", telescope_or("lsp_definitions", vim.lsp.buf.definition), "Go to definition")
            map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
            map("n", "gr", telescope_or("lsp_references", vim.lsp.buf.references), "Go to references")
            map("n", "gi", telescope_or("lsp_implementations", vim.lsp.buf.implementation), "Go to implementation")
            map("n", "gy", telescope_or("lsp_type_definitions", vim.lsp.buf.type_definition), "Go to type definition")
            map("n", "K", vim.lsp.buf.hover, "Hover documentation")
            map("n", "gK", vim.lsp.buf.signature_help, "Signature help")

            -- Code / LSP Actions (<leader>c)
            map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
            map("n", "<leader>cr", function()
                if pcall(require, "inc_rename") then
                    return ":IncRename " .. vim.fn.expand("<cword>")
                end
                vim.schedule(vim.lsp.buf.rename)
                return ""
            end, "Rename symbol (live)", { expr = true })
            map("n", "<leader>cs", telescope_or("lsp_document_symbols", vim.lsp.buf.document_symbol), "Document symbols")
            map("n", "<leader>cS", telescope_or("lsp_dynamic_workspace_symbols", vim.lsp.buf.workspace_symbol), "Workspace symbols")
            map("n", "<leader>ci", vim.lsp.buf.incoming_calls, "Incoming calls")
            map("n", "<leader>co", vim.lsp.buf.outgoing_calls, "Outgoing calls")

            -- Workspace Folders (<leader>w)
            map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
            map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
            map("n", "<leader>wl", function()
                print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
            end, "List workspace folders")

            -- C/C++ clangd-specific actions
            if client and client.name == "clangd" then
                map("n", "<leader>ch", "<cmd>ClangdSwitchSourceHeader<CR>", "Switch source / header")
                map("n", "<leader>cA", "<cmd>ClangdAST<CR>", "View Clangd AST")
                map("n", "<leader>ct", "<cmd>ClangdTypeHierarchy<CR>", "Clangd type hierarchy")
            end
        end,
    })

    vim.api.nvim_create_autocmd("LspDetach", {
        group = vim.api.nvim_create_augroup("UserLspDetach", { clear = true }),
        callback = function(ev)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds({ group = hl_group, buffer = ev.buf })
        end,
    })
end

return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "Saghen/blink.cmp",
            "b0o/schemastore.nvim",
        },
        config = config,
    },
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        },
    },
    {
        "smjonas/inc-rename.nvim",
        cmd = "IncRename",
        opts = {},
    },
    {
        "p00f/clangd_extensions.nvim",
        ft = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
        opts = {
            inlay_hints = {
                inline = false, -- Use Neovim's native inlay hints
            },
        },
    },
    {
        "b0o/schemastore.nvim",
        lazy = true,
    },
}

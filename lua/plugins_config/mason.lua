return {
    {
        "williamboman/mason.nvim",
        build = ":MasonUpdate",
        opts = {},
    },
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim" },
        opts = {
            ensure_installed = {
                "basedpyright",
                "ruff",
                "jsonls",
                "jdtls",
                "clangd",
                "svls",
                "lua_ls",
            },
            automatic_enable = {
                exclude = { "jdtls" }, -- Managed by mfussenegger/nvim-jdtls in ftplugin/java.lua
            },
        },
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
        },
        opts = {
            ensure_installed = {
                -- Formatters
                "stylua",
                "clang-format",
                "prettier",
                "verible",
                "shfmt",
                -- Debug adapters & test runners
                "debugpy",
                "codelldb",
                "java-debug-adapter",
                "java-test",
            },
            run_on_start = true,
            start_delay = 3000,
        },
    },
}

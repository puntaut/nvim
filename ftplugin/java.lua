local ok_jdtls, jdtls = pcall(require, "jdtls")
if not ok_jdtls then
    return
end

local mason_packages = vim.fn.stdpath("data") .. "/mason/packages"
local jdtls_path = mason_packages .. "/jdtls"
local launcher_jar = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")

if launcher_jar == "" then
    vim.notify("jdtls is not installed via Mason yet. Run :MasonInstall jdtls", vim.log.levels.WARN)
    return
end

-- Pick OS-specific jdtls config directory
local config_dir = jdtls_path .. "/config_linux"
if vim.fn.has("mac") == 1 then
    if vim.uv.fs_stat(jdtls_path .. "/config_mac_arm") then
        config_dir = jdtls_path .. "/config_mac_arm"
    else
        config_dir = jdtls_path .. "/config_mac"
    end
elseif vim.fn.has("win32") == 1 then
    config_dir = jdtls_path .. "/config_win"
end

local root_markers = { "gradlew", "mvnw", "pom.xml", "build.gradle", "build.gradle.kts", ".git" }
local root_dir = require("jdtls.setup").find_root(root_markers) or vim.fn.getcwd()
local project_name = vim.fn.fnamemodify(root_dir, ":p:h:t")
local workspace_dir = vim.fn.stdpath("cache") .. "/jdtls-workspace/" .. project_name

-- Build command
local cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ALL",
    "-Xmx2g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
}

local lombok_jar = jdtls_path .. "/lombok.jar"
if vim.uv.fs_stat(lombok_jar) then
    table.insert(cmd, "-javaagent:" .. lombok_jar)
end

vim.list_extend(cmd, {
    "-jar", launcher_jar,
    "-configuration", config_dir,
    "-data", workspace_dir,
})

-- Collect java-debug-adapter and java-test bundles if installed via Mason
local bundles = {}
local debug_jars = vim.fn.glob(
    mason_packages .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
    true,
    true
)
vim.list_extend(bundles, debug_jars)

local test_jars = vim.fn.glob(mason_packages .. "/java-test/extension/server/*.jar", true, true)
for _, jar in ipairs(test_jars) do
    if not jar:match("jacocoagent%.jar$") and not jar:match("runner%-jar%-with%-dependencies%.jar$") then
        table.insert(bundles, jar)
    end
end

local capabilities = nil
local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink then
    capabilities = blink.get_lsp_capabilities()
end

local config = {
    cmd = cmd,
    root_dir = root_dir,
    capabilities = capabilities,
    handlers = {
        ["language/status"] = function() end,
        ["$/progress"] = function() end,
    },
    settings = {
        java = {
            signatureHelp = { enabled = true },
            inlayHints = {
                parameterNames = { enabled = "all" },
            },
            sources = {
                organizeImports = {
                    starThreshold = 9999,
                    staticStarThreshold = 9999,
                },
            },
            codeGeneration = {
                useBlocks = true,
            },
        },
    },
    init_options = {
        bundles = bundles,
    },
    on_attach = function(_, bufnr)
        if #bundles > 0 then
            pcall(require, "dap")
            pcall(jdtls.setup_dap, { hotcodereplace = "auto" })
            local ok_jdtls_dap, jdtls_dap = pcall(require, "jdtls.dap")
            if ok_jdtls_dap then
                pcall(jdtls_dap.setup_dap_main_class_configs)
            end
        end

        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        -- Java refactorings (<leader>c)
        map("n", "<leader>cO", jdtls.organize_imports, "Organize imports (Java)")
        map("n", "<leader>cv", jdtls.extract_variable, "Extract variable (Java)")
        map("v", "<leader>cv", function()
            jdtls.extract_variable(true)
        end, "Extract variable (Java)")
        map("n", "<leader>cC", jdtls.extract_constant, "Extract constant (Java)")
        map("v", "<leader>cC", function()
            jdtls.extract_constant(true)
        end, "Extract constant (Java)")
        map("v", "<leader>cm", function()
            jdtls.extract_method(true)
        end, "Extract method (Java)")

        -- Java test / debug (<leader>t)
        if #bundles > 0 then
            map("n", "<leader>td", jdtls.test_nearest_method, "Debug nearest Java test")
            map("n", "<leader>tD", jdtls.test_class, "Debug Java test class")
        end
    end,
}

jdtls.start_or_attach(config)

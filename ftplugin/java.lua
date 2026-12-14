local mason = vim.env.MASON or (vim.fn.stdpath 'data' .. '/mason')
local jdtls_path = mason .. '/packages/jdtls'
local java_debug_path = mason .. '/packages/java-debug-adapter'
local java_test_path = mason .. '/packages/java-test'

local equinox_launcher_path = vim.fs.find(function(name)
    return name:match '^org%.eclipse%.equinox%.launcher_.*%.jar$'
end, {
    path = jdtls_path .. '/plugins',
    type = 'file',
    follow = true,
})[1] or ''

local sysname = vim.uv.os_uname().sysname
local platform = 'linux'
if sysname == 'Windows_NT' then
    platform = 'win'
elseif sysname == 'Darwin' then
    platform = 'mac'
end
local config_path = vim.fs.find('config_' .. platform, {
    path = jdtls_path,
    type = 'directory',
    follow = true,
})[1] or ''

local cache_dir = vim.fn.stdpath 'cache'
    .. '/jdtls/'
    .. vim.fs.basename(vim.uv.cwd() or '')

local lombok_path = jdtls_path .. '/lombok.jar'

local jdtls = require 'jdtls'

local lspconfiguser = require 'gmr.configs.lsp'
lspconfiguser.setup_diagnostic_config()

local config = {
    cmd = {
        -- vim.fn.expand '~/.sdkman/candidates/java/21.*-tem/bin/java', -- or '/path/to/java17_or_newer/bin/java'
        'java', -- or '/path/to/java17_or_newer/bin/java'

        '-Declipse.application=org.eclipse.jdt.ls.core.id1',
        '-Dosgi.bundles.defaultStartLevel=4',
        '-Declipse.product=org.eclipse.jdt.ls.core.product',
        '-Dlog.protocol=true',
        '-Dlog.level=ALL',
        '-Xmx1g',
        '--add-modules=ALL-SYSTEM',
        '--add-opens',
        'java.base/java.util=ALL-UNNAMED',
        '--add-opens',
        'java.base/java.lang=ALL-UNNAMED',

        '-javaagent:' .. lombok_path,

        '-jar',
        equinox_launcher_path,

        '-configuration',
        config_path,

        '-data',
        cache_dir,
    },

    root_dir = vim.fs.root(0, { 'mvnw', 'gradlew' }),

    on_attach = lspconfiguser.on_attach,

    -- Here you can configure eclipse.jdt.ls specific settings
    -- See https://github.com/eclipse/eclipse.jdt.ls/wiki/Running-the-JAVA-LS-server-from-the-command-line#initialize-request
    -- for a list of options
    settings = {
        java = {
            server = { launchMode = 'Hybrid' },
            eclipse = {
                downloadSources = true,
            },
            maven = {
                downloadSources = true,
            },
            -- configuration = {
            --     runtimes = {
            --         {
            --             name = 'JavaSE-1.8',
            --             path = vim.fn.expand '~/.sdkman/candidates/java/8.*-tem',
            --         },
            --         {
            --             name = 'JavaSE-11',
            --             path = vim.fn.expand '~/.sdkman/candidates/java/11.*-tem',
            --         },
            --         {
            --             name = 'JavaSE-17',
            --             path = vim.fn.expand '~/.sdkman/candidates/java/17.*-tem',
            --         },
            --         {
            --             name = 'JavaSE-21',
            --             path = vim.fn.expand '~/.sdkman/candidates/java/21.*-tem',
            --         },
            --     },
            -- },
            references = {
                includeDecompiledSources = true,
            },
            implementationsCodeLens = {
                enabled = false,
            },
            referenceCodeLens = {
                enabled = false,
            },
            inlayHints = {
                parameterNames = {
                    enabled = 'none',
                },
            },
            signatureHelp = {
                enabled = true,
                description = {
                    enabled = true,
                },
            },
            sources = {
                organizeImports = {
                    starThreshold = 9999,
                    staticStarThreshold = 9999,
                },
            },
        },
        redhat = { telemetry = { enabled = false } },
    },
}

local bundles = vim.fs.find(function(name)
    return name:match '^com%.microsoft%.java%.debug%.plugin%-.*%.jar$'
end, {
    path = java_debug_path .. '/extension/server',
    type = 'file',
    follow = true,
    limit = math.huge,
})

vim.list_extend(bundles, (vim.fs.find(function(name)
    return name:match '%.jar$'
end, {
    path = java_test_path .. '/extension/server',
    type = 'file',
    follow = true,
    limit = math.huge,
})))

config['init_options'] = {
    bundles = bundles,
}

jdtls.start_or_attach(config)

vim.keymap.set('v', '<leader>l', function()
    local esc = vim.api.nvim_replace_termcodes('<Esc>', true, true, true)
    local keys = 'yoSystem.out.println("'
        .. esc
        .. 'pA: " + '
        .. esc
        .. 'pA);'
        .. esc
    vim.api.nvim_feedkeys(keys, 'n', false)
end, {
    desc = 'System.out.println() for text selected in visual mode',
    buf = 0,
    noremap = true,
})

local tsserver_path = (vim.env.MASON or (vim.fn.stdpath 'data' .. '/mason'))
    .. '/packages/typescript-language-server'

local config = {
    init_options = {
        typescript = {
            tsdk = tsserver_path .. '/node_modules/typescript/lib',
        },
    },
}

return config

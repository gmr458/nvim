return {
    'lewis6991/gitsigns.nvim',
    event = 'BufReadPost',
    config = function()
        require('gitsigns').setup {
            on_attach = function(bufnr)
                local gitsigns = require 'gitsigns'

                local function map(mode, l, r, opts)
                    opts = opts or {}
                    opts.buf = bufnr
                    vim.keymap.set(mode, l, r, opts)
                end

                -- Navigation
                map('n', ']c', function()
                    if vim.wo.diff then
                        vim.cmd.normal { ']c', bang = true }
                    else
                        gitsigns.nav_hunk 'next'
                    end
                end)

                map('n', '[c', function()
                    if vim.wo.diff then
                        vim.cmd.normal { '[c', bang = true }
                    else
                        gitsigns.nav_hunk 'prev'
                    end
                end)

                -- Actions
                map('n', '<leader>sh', gitsigns.stage_hunk)
                map('n', '<leader>rh', gitsigns.reset_hunk)
                map('v', '<leader>sh', function()
                    gitsigns.stage_hunk {
                        vim.api.nvim_win_get_cursor(0)[1],
                        vim.fn.line 'v',
                    }
                end)
                map('v', '<leader>rh', function()
                    gitsigns.reset_hunk {
                        vim.api.nvim_win_get_cursor(0)[1],
                        vim.fn.line 'v',
                    }
                end)
                map('n', '<leader>ush', gitsigns.undo_stage_hunk)
                map('n', '<leader>ph', gitsigns.preview_hunk)
                map('n', '<leader>td', gitsigns.preview_hunk_inline)
            end,
        }
    end,
}

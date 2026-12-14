vim.keymap.set('v', '<leader>l', function()
    local esc = vim.api.nvim_replace_termcodes('<Esc>', true, true, true)
    local keys = 'yoConsole.WriteLine("'
        .. esc
        .. 'pA: " + '
        .. esc
        .. 'pA);'
        .. esc
    vim.api.nvim_feedkeys(keys, 'n', false)
end, {
    desc = 'Console.WriteLine() for text selected in visual mode',
    buf = 0,
    noremap = true,
})

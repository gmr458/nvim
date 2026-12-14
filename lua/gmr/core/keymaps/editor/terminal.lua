vim.keymap.set(
    'n',
    '<leader>vt',
    [[<cmd>vsplit | term<cr>A]],
    { desc = 'Open terminal in vertical split' }
)
vim.keymap.set(
    'n',
    '<leader>ht',
    [[<cmd>split | term<cr>A]],
    { desc = 'Open terminal in horizontal split' }
)
vim.keymap.set(
    't',
    'jk',
    '<C-\\><C-n>',
    { desc = 'Use jk to enter in terminal normal mode' }
)

--- @type integer | nil
local terminal_buf = nil
--- @type integer | nil
local terminal_win_id = nil

--- Opens the terminal in a horizontal split, or brings it back
--- into view if it already exists but is hidden.
local function open_terminal()
    if terminal_buf == nil or not vim.api.nvim_buf_is_valid(terminal_buf) then
        vim.cmd 'split | term'
        terminal_win_id = vim.api.nvim_get_current_win()
        terminal_buf = vim.api.nvim_get_current_buf()
    elseif
        terminal_win_id == nil or not vim.api.nvim_win_is_valid(terminal_win_id)
    then
        vim.cmd('sb ' .. terminal_buf)
        terminal_win_id = vim.api.nvim_get_current_win()
    else
        vim.api.nvim_set_current_win(terminal_win_id)
    end

    vim.cmd 'startinsert'
end

--- Hides the terminal window if it is currently visible.
local function hide_terminal()
    if
        terminal_win_id ~= nil and vim.api.nvim_win_is_valid(terminal_win_id)
    then
        vim.api.nvim_set_current_win(terminal_win_id)
        vim.cmd 'hide'
    end
end

--- Toggles the terminal window visibility.
local function toggle_terminal()
    if
        terminal_win_id ~= nil and vim.api.nvim_win_is_valid(terminal_win_id)
    then
        hide_terminal()
    else
        open_terminal()
    end
end

vim.keymap.set({ 'n', 't' }, '<A-d>', toggle_terminal, {
    desc = 'toggle terminal',
})

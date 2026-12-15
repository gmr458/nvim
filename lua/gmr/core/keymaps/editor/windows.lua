--- @type boolean true when running inside a Rex terminal.
local running_rex = vim.env.REX_BLOCK ~= nil

--- @type boolean true when running inside Kitty terminal.
local running_kitty = vim.env.TERM == 'xterm-kitty'

--- @type { nav: fun(hjkl: 'h'|'j'|'k'|'l') }|nil
local backend = nil
if running_rex then
    backend = require 'gmr.configs.terminal.rex'
elseif running_kitty then
    backend = require 'gmr.configs.terminal.kitty'
end

--- @param hjkl 'h'|'j'|'k'|'l'
local function nav_rhs(hjkl)
    if backend then
        return function()
            backend.nav(hjkl)
        end
    end
    return '<C-w>' .. hjkl
end

vim.keymap.set(
    'n',
    '<C-h>',
    nav_rhs 'h',
    { desc = 'Move the cursor to the window on the left' }
)
vim.keymap.set(
    'n',
    '<C-j>',
    nav_rhs 'j',
    { desc = 'Move the cursor to the window below' }
)
vim.keymap.set(
    'n',
    '<C-k>',
    nav_rhs 'k',
    { desc = 'Move the cursor to the window above' }
)
vim.keymap.set(
    'n',
    '<C-l>',
    nav_rhs 'l',
    { desc = 'Move the cursor to the window right' }
)

vim.keymap.set(
    'n',
    '<C-Up>',
    ':resize -2<cr>',
    { silent = true, desc = 'Resize window vertically' }
)
vim.keymap.set(
    'n',
    '<C-Down>',
    ':resize +2<cr>',
    { silent = true, desc = 'Resize window vertically' }
)
vim.keymap.set(
    'n',
    '<C-Left>',
    ':vertical resize -2<cr>',
    { silent = true, desc = 'Resize window horizontally' }
)
vim.keymap.set(
    'n',
    '<C-Right>',
    ':vertical resize +2<cr>',
    { silent = true, desc = 'Resize window horizontally' }
)

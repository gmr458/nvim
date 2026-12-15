local M = {}

local DIRECTIONS = { h = 'left', j = 'bottom', k = 'top', l = 'right' }

--- @param hjkl 'h'|'j'|'k'|'l'
function M.nav(hjkl)
    if vim.fn.winnr() ~= vim.fn.winnr('1' .. hjkl) then
        vim.schedule(function()
            vim.api.nvim_command('wincmd ' .. hjkl)
        end)
        return
    end

    vim.system({
        'kitty',
        '@',
        'kitten',
        'navigate_kitty.py',
        DIRECTIONS[hjkl],
    }):wait()
end

return M

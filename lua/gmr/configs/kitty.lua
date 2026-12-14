local M = {}

local direction = {
    ['h'] = 'left',
    ['j'] = 'bottom',
    ['k'] = 'top',
    ['l'] = 'right',
}

--- @param hjkl 'h'|'j'|'k'|'l'
function M.nav(hjkl)
    local target_winnr = vim.fn.winnr('1' .. hjkl)
    if vim.fn.winnr() ~= target_winnr then
        vim.schedule(function()
            vim.api.nvim_command('wincmd ' .. hjkl)
        end)
    else
        vim.system({
            'kitty',
            '@',
            'kitten',
            'navigate_kitty.py',
            direction[hjkl],
        }):wait()
    end
end

return M

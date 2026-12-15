local M = {}

--- @alias gmr.configs.terminal.Hjkl 'h'|'j'|'k'|'l'

--- Create a window navigation backend for a terminal multiplexer.
---
--- Neovim windows are navigated with `wincmd`, and once there is no window
--- left in that direction the terminal itself takes over.
--- @param directions table<gmr.configs.terminal.Hjkl, string> terminal direction for each key
--- @param command fun(direction: string): string[] command focusing a terminal pane
--- @return { nav: fun(hjkl: gmr.configs.terminal.Hjkl) }
function M.create(directions, command)
    return {
        --- @param hjkl gmr.configs.terminal.Hjkl
        nav = function(hjkl)
            local target_winnr = vim.fn.winnr('1' .. hjkl)
            if vim.fn.winnr() ~= target_winnr then
                vim.schedule(function()
                    vim.api.nvim_command('wincmd ' .. hjkl)
                end)
            else
                vim.system(command(directions[hjkl])):wait()
            end
        end,
    }
end

return M

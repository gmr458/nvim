local terminal = require 'gmr.configs.terminal'

return terminal.create(
    { h = 'left', j = 'bottom', k = 'top', l = 'right' },
    function(direction)
        return { 'kitty', '@', 'kitten', 'navigate_kitty.py', direction }
    end
)

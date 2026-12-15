local terminal = require 'gmr.configs.terminal'

return terminal.create(
    { h = 'left', j = 'down', k = 'up', l = 'right' },
    function(direction)
        return { 'rex', 'focus', direction }
    end
)

local M = {}

local DIRECTIONS = { h = 'left', j = 'down', k = 'up', l = 'right' }

local REPLY_TIMEOUT = 250

local script = [[
local valid = { left = true, right = true, up = true, down = true }

local function handoff(direction)
    if not valid[direction] then
        error('bad direction', 0)
    end
    local view, err = rex.session.view {}
    if not view or err then
        error(err or 'no view', 0)
    end
    for _, w in ipairs(view.windows or {}) do
        if
            w.window_id == view.active_window_id
            and w.focused_block_id == rex.block_id
        then
            local res, ferr = rex.session.focus_direction {
                direction = direction,
                wrap = false,
            }
            if not res or ferr then
                error(ferr or 'no result', 0)
            end
            return
        end
    end
end

for line in io.lines() do
    local ok, err = pcall(handoff, line)
    io.write(
        ok and 'ok\n'
            or ('err ' .. (tostring(err):gsub('[\r\n]+', ' ')) .. '\n')
    )
    io.flush()
end
]]

--- @class gmr.rex.Helper
--- @field proc vim.SystemObj
--- @field buf string
--- @field replies string[]
--- @field exited? boolean

--- @type gmr.rex.Helper|nil
local helper

local function stop()
    local h = helper
    helper = nil
    if h and not h.exited then
        pcall(h.proc.kill, h.proc, 15)
    end
end

--- @param block string
--- @return gmr.rex.Helper|nil
local function start(block)
    local state = { buf = '', replies = {} }
    local ok, proc = pcall(vim.system, {
        'rex',
        '--autostart=false',
        '--timeout',
        '2s',
        'do',
        '-b',
        block,
        '-e',
        script,
    }, {
        stdin = true,
        text = true,
        stdout = function(_, data)
            if not data then
                return
            end
            state.buf = state.buf .. data
            for line in state.buf:gmatch '([^\n]*)\n' do
                state.replies[#state.replies + 1] = line
            end
            state.buf = state.buf:match '[^\n]*$'
        end,
    }, function()
        state.exited = true
    end)

    if not ok or not proc then
        return nil
    end

    state.proc = proc
    return state
end

--- @param direction string
--- @return boolean|nil
local function handoff(direction)
    local block = vim.env.REX_BLOCK
    if not block or block == '' then
        return nil
    end

    if helper and helper.exited then
        helper = nil
    end
    if not helper then
        helper = start(block)
        if not helper then
            return nil
        end
    end

    local h = helper
    if not pcall(h.proc.write, h.proc, direction .. '\n') then
        stop()
        return nil
    end

    vim.wait(REPLY_TIMEOUT, function()
        return #h.replies > 0 or h.exited == true
    end, 1)

    local reply = table.remove(h.replies, 1)
    if not reply then
        local exited = h.exited
        stop()
        if exited then
            return nil
        end

        vim.notify('rex: no answer to the handoff in time', vim.log.levels.WARN)
        return false
    end
    if reply == 'ok' then
        return true
    end

    vim.notify('rex: ' .. (reply:gsub('^err ', '')), vim.log.levels.WARN)
    return false
end

local function warm()
    local block = vim.env.REX_BLOCK
    if block and block ~= '' and not helper then
        helper = start(block)
    end
end

local group = vim.api.nvim_create_augroup('gmr-rex-helper', { clear = true })
vim.api.nvim_create_autocmd('VimLeavePre', { group = group, callback = stop })
if vim.v.vim_did_enter == 1 then
    vim.schedule(warm)
else
    vim.api.nvim_create_autocmd('UIEnter', {
        group = group,
        once = true,
        callback = function()
            vim.defer_fn(warm, 50)
        end,
    })
end

--- @param hjkl 'h'|'j'|'k'|'l'
function M.nav(hjkl)
    if vim.fn.winnr() ~= vim.fn.winnr('1' .. hjkl) then
        vim.schedule(function()
            vim.api.nvim_command('wincmd ' .. hjkl)
        end)
        return
    end

    local direction = DIRECTIONS[hjkl]
    if handoff(direction) == nil then
        vim.system({ 'rex', 'focus', direction }):wait()
    end
end

return M
